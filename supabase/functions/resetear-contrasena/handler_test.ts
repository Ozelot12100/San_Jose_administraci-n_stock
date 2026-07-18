// Tests del handler de resetear-contrasena con clientes falsos.
// Reglas cubiertas: solo admin activo resetea; el objetivo debe ser de
// SU tenant; el usuario reseteado queda con cambio de contraseña forzado.
import { assertEquals } from 'jsr:@std/assert@1';
import { handler } from './handler.ts';
import { fakeCliente, fakeDeps, postJson } from '../_shared/fakes_test.ts';

const URL_FN = 'http://localhost/functions/v1/resetear-contrasena';

const PERFIL_ADMIN = { id_tenant: 'tenant-1', rol: 'administrador', activo: true };
const BODY_VALIDO = { id_usuario: 'empleado-1', password: 'NuevaPass123!' };

function depsConAdmin(perfilLlamante: unknown, adminOpts = {}) {
  const llamante = fakeCliente({
    usuario: { id: 'admin-id' },
    tablas: { perfiles: [{ data: perfilLlamante }] },
  });
  return fakeDeps(llamante, fakeCliente(adminOpts));
}

Deno.test('OPTIONS responde ok (preflight CORS)', async () => {
  const res = await handler(
    new Request(URL_FN, { method: 'OPTIONS' }),
    fakeDeps(fakeCliente({}), fakeCliente({})),
  );
  assertEquals(res.status, 200);
  await res.body?.cancel();
});

Deno.test('métodos distintos de POST → 405', async () => {
  const res = await handler(
    new Request(URL_FN, { method: 'DELETE' }),
    fakeDeps(fakeCliente({}), fakeCliente({})),
  );
  assertEquals(res.status, 405);
  await res.body?.cancel();
});

Deno.test('sin sesión válida → 401', async () => {
  const deps = fakeDeps(fakeCliente({ usuario: null }), fakeCliente({}));
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 401);
  await res.body?.cancel();
});

Deno.test('llamante no admin → 403', async () => {
  const deps = depsConAdmin({ id_tenant: 'tenant-1', rol: 'empleado', activo: true });
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 403);
  await res.body?.cancel();
});

Deno.test('sin id_usuario → 400', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN);
  const res = await handler(
    postJson(URL_FN, { password: 'NuevaPass123!' }), deps);
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error, 'id_usuario_requerido');
});

Deno.test('contraseña < 8 → 400', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN);
  const res = await handler(
    postJson(URL_FN, { ...BODY_VALIDO, password: 'corta' }), deps);
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error.startsWith('password_corta'), true);
});

Deno.test('objetivo inexistente → 404', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN, { tablas: { perfiles: [{ data: null }] } });
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 404);
  assertEquals((await res.json()).error, 'usuario_inexistente');
});

Deno.test('objetivo de OTRO tenant → 404 (aislamiento)', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN, {
    tablas: { perfiles: [{ data: { id: 'empleado-1', id_tenant: 'tenant-ajeno' } }] },
  });
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 404);
  await res.body?.cancel();
});

Deno.test('camino feliz → 200: resetea, fuerza cambio y revoca sesiones', async () => {
  const llamadas: {
    actualizados?: { id: string; attrs: unknown }[];
    updatesTabla?: { tabla: string; valores: unknown }[];
  } = {};
  const revocados: string[] = [];
  const llamante = fakeCliente({
    usuario: { id: 'admin-id' },
    tablas: { perfiles: [{ data: PERFIL_ADMIN }] },
  });
  const admin = fakeCliente({
    tablas: {
      perfiles: [
        { data: { id: 'empleado-1', id_tenant: 'tenant-1' } }, // lookup objetivo
        { data: null },                                         // update debe_cambiar
      ],
    },
    llamadas,
  });
  const deps = fakeDeps(llamante, admin, { revocados });

  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 200);
  assertEquals((await res.json()).ok, true);
  // Se cambió la contraseña del usuario correcto...
  assertEquals(llamadas.actualizados![0].id, 'empleado-1');
  // ...quedó forzado a cambiarla en su siguiente login...
  assertEquals(llamadas.updatesTabla![0], {
    tabla: 'perfiles',
    valores: { debe_cambiar_contrasena: true },
  });
  // ...y sus sesiones vivas quedaron revocadas (expulsa a un atacante).
  assertEquals(revocados, ['empleado-1']);
});

Deno.test('si la revocación falla → 500 sesiones_no_revocadas', async () => {
  const llamante = fakeCliente({
    usuario: { id: 'admin-id' },
    tablas: { perfiles: [{ data: PERFIL_ADMIN }] },
  });
  const admin = fakeCliente({
    tablas: {
      perfiles: [
        { data: { id: 'empleado-1', id_tenant: 'tenant-1' } },
        { data: null },
      ],
    },
  });
  const deps = fakeDeps(llamante, admin, { revocacionExitosa: false });

  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 500);
  assertEquals(
    (await res.json()).error.startsWith('sesiones_no_revocadas'), true);
});
