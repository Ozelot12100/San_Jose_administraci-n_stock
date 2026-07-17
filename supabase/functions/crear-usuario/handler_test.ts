// Tests del handler de crear-usuario con clientes falsos.
// Reglas cubiertas: solo admin activo da de alta; validación de payload;
// el área debe ser del tenant; el usuario nace con cambio de contraseña
// forzado; si el perfil falla se elimina la cuenta Auth (sin huérfanos).
import { assertEquals } from 'jsr:@std/assert@1';
import { handler } from './handler.ts';
import { fakeCliente, fakeDeps, postJson } from '../_shared/fakes_test.ts';

const URL_FN = 'http://localhost/functions/v1/crear-usuario';

const PERFIL_ADMIN = { id_tenant: 'tenant-1', rol: 'administrador', activo: true };

const BODY_VALIDO = {
  email: 'nuevo@clinica.local',
  password: 'Password123!',
  nombre_completo: 'Nuevo Empleado',
  rol: 'empleado',
  id_area: 'area-1',
};

function depsConAdmin(perfilLlamante: unknown, adminOpts = {}) {
  const llamante = fakeCliente({
    usuario: { id: 'admin-id' },
    tablas: { perfiles: [{ data: perfilLlamante }] },
  });
  const admin = fakeCliente(adminOpts);
  return fakeDeps(llamante, admin);
}

Deno.test('OPTIONS responde ok (preflight CORS)', async () => {
  const res = await handler(
    new Request(URL_FN, { method: 'OPTIONS' }),
    fakeDeps(fakeCliente({}), fakeCliente({})),
  );
  assertEquals(res.status, 200);
  await res.body?.cancel();
});

Deno.test('CORS: origen permitido recibe Allow-Origin; desconocido no', async () => {
  const deps = fakeDeps(fakeCliente({}), fakeCliente({}));

  const propio = await handler(
    new Request(URL_FN, {
      method: 'OPTIONS',
      headers: { Origin: 'https://san-jose-inventario.vercel.app' },
    }), deps);
  assertEquals(propio.headers.get('Access-Control-Allow-Origin'),
    'https://san-jose-inventario.vercel.app');
  await propio.body?.cancel();

  const local = await handler(
    new Request(URL_FN, {
      method: 'OPTIONS',
      headers: { Origin: 'http://localhost:5173' },
    }), deps);
  assertEquals(local.headers.get('Access-Control-Allow-Origin'),
    'http://localhost:5173');
  await local.body?.cancel();

  const ajeno = await handler(
    new Request(URL_FN, {
      method: 'OPTIONS',
      headers: { Origin: 'https://malicioso.example.com' },
    }), deps);
  assertEquals(ajeno.headers.get('Access-Control-Allow-Origin'), null);
  await ajeno.body?.cancel();
});

Deno.test('métodos distintos de POST → 405', async () => {
  const res = await handler(
    new Request(URL_FN, { method: 'GET' }),
    fakeDeps(fakeCliente({}), fakeCliente({})),
  );
  assertEquals(res.status, 405);
  await res.body?.cancel();
});

Deno.test('sin sesión válida → 401 no_autenticado', async () => {
  const deps = fakeDeps(fakeCliente({ usuario: null }), fakeCliente({}));
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 401);
  assertEquals((await res.json()).error, 'no_autenticado');
});

Deno.test('llamante empleado → 403 no_autorizado', async () => {
  const deps = depsConAdmin({ id_tenant: 'tenant-1', rol: 'empleado', activo: true });
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 403);
  assertEquals((await res.json()).error, 'no_autorizado');
});

Deno.test('llamante admin inactivo → 403 no_autorizado', async () => {
  const deps = depsConAdmin({ id_tenant: 'tenant-1', rol: 'administrador', activo: false });
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 403);
  await res.body?.cancel();
});

Deno.test('JSON inválido → 400 json_invalido', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN);
  const req = new Request(URL_FN, {
    method: 'POST',
    headers: { Authorization: 'Bearer x' },
    body: 'esto no es json',
  });
  const res = await handler(req, deps);
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error, 'json_invalido');
});

Deno.test('email inválido → 400', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN);
  const res = await handler(
    postJson(URL_FN, { ...BODY_VALIDO, email: 'no-es-email' }), deps);
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error, 'email_invalido');
});

Deno.test('contraseña < 8 → 400', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN);
  const res = await handler(
    postJson(URL_FN, { ...BODY_VALIDO, password: 'corta' }), deps);
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error.startsWith('password_corta'), true);
});

Deno.test('nombre vacío → 400', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN);
  const res = await handler(
    postJson(URL_FN, { ...BODY_VALIDO, nombre_completo: '   ' }), deps);
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error, 'nombre_requerido');
});

Deno.test('rol desconocido → 400', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN);
  const res = await handler(
    postJson(URL_FN, { ...BODY_VALIDO, rol: 'superusuario' }), deps);
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error, 'rol_invalido');
});

Deno.test('empleado sin área → 400 area_requerida_para_empleado', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN);
  const res = await handler(
    postJson(URL_FN, { ...BODY_VALIDO, id_area: null }), deps);
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error, 'area_requerida_para_empleado');
});

Deno.test('área inexistente o de otro tenant → 400 area_invalida', async () => {
  // El admin busca el área en su tenant y no la encuentra (data: null).
  const deps = depsConAdmin(PERFIL_ADMIN, { tablas: { areas: [{ data: null }] } });
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error, 'area_invalida');
});

Deno.test('camino feliz → 201, hereda tenant y fuerza cambio de contraseña', async () => {
  const llamadas: { creados?: unknown[] } = {};
  const perfilCreado = {
    id: 'usuario-nuevo-id', id_tenant: 'tenant-1',
    email: 'nuevo@clinica.local', rol: 'empleado',
    debe_cambiar_contrasena: true,
  };
  const deps = depsConAdmin(PERFIL_ADMIN, {
    tablas: {
      areas: [{ data: { id: 'area-1' } }],
      perfiles: [{ data: perfilCreado }],
    },
    llamadas,
  });
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 201);
  const cuerpo = await res.json();
  assertEquals(cuerpo.perfil.id_tenant, 'tenant-1');
  assertEquals(cuerpo.perfil.debe_cambiar_contrasena, true);
  // La cuenta Auth se creó confirmada (sin correo de verificación).
  const attrs = llamadas.creados![0] as Record<string, unknown>;
  assertEquals(attrs.email_confirm, true);
});

Deno.test('si el perfil falla, elimina la cuenta Auth (sin huérfanos)', async () => {
  const llamadas: { borrados?: string[] } = {};
  const deps = depsConAdmin(PERFIL_ADMIN, {
    tablas: {
      areas: [{ data: { id: 'area-1' } }],
      perfiles: [{ data: null, error: { message: 'FK violada' } }],
    },
    llamadas,
  });
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 400);
  assertEquals(llamadas.borrados, ['usuario-nuevo-id']);
});

Deno.test('si el rollback también falla → 500 cuenta_huerfana con el id', async () => {
  const deps = depsConAdmin(PERFIL_ADMIN, {
    tablas: {
      areas: [{ data: { id: 'area-1' } }],
      perfiles: [{ data: null, error: { message: 'FK violada' } }],
    },
    borrarUsuario: { error: { message: 'gotrue caído' } },
  });
  const res = await handler(postJson(URL_FN, BODY_VALIDO), deps);
  assertEquals(res.status, 500);
  const cuerpo = await res.json();
  assertEquals(cuerpo.error.startsWith('cuenta_huerfana'), true);
  assertEquals(cuerpo.id_usuario, 'usuario-nuevo-id');
});
