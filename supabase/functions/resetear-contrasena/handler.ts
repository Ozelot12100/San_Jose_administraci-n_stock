// =====================================================================
// resetear-contrasena — Un administrador restablece la contraseña de un
// usuario de SU MISMO tenant. El usuario queda obligado a cambiarla en
// su siguiente inicio de sesión (debe_cambiar_contrasena = true) y sus
// sesiones activas se revocan: si alguien tenía la cuenta abierta (o
// robada), el reset lo expulsa de verdad.
//
// Adaptador HTTP fino sobre _shared/ (auth, http, deps, validacion).
// =====================================================================
import type { Deps } from '../_shared/deps.ts';
import { exigirAdmin } from '../_shared/auth.ts';
import { jsonResponse, origenPermitido, respuestaPreflight } from '../_shared/http.ts';
import { passwordValida } from '../_shared/validacion.ts';

export async function handler(req: Request, deps: Deps): Promise<Response> {
  const origen = origenPermitido(
    req.headers.get('Origin'), deps.origenesPermitidos);

  if (req.method === 'OPTIONS') {
    return respuestaPreflight(origen);
  }
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'metodo_no_permitido' }, 405, origen);
  }

  const authHeader = req.headers.get('Authorization') ?? '';
  const admision = await exigirAdmin(req, deps.comoLlamante(authHeader), origen);
  if (!admision.ok) return admision.res;
  const llamante = admision.perfil;

  let body: { id_usuario?: string; password?: string };
  try {
    body = await req.json();
  } catch {
    return jsonResponse({ error: 'json_invalido' }, 400, origen);
  }
  const idUsuario = body.id_usuario ?? '';
  const password = body.password ?? '';
  if (!idUsuario) return jsonResponse({ error: 'id_usuario_requerido' }, 400, origen);
  if (!passwordValida(password)) {
    return jsonResponse({ error: 'password_corta: mínimo 8 caracteres' }, 400, origen);
  }

  const admin = deps.admin();

  // El objetivo debe pertenecer al MISMO tenant del administrador.
  const { data: objetivo } = await admin
    .from('perfiles')
    .select('id, id_tenant')
    .eq('id', idUsuario)
    .maybeSingle();
  if (!objetivo || objetivo.id_tenant !== llamante.id_tenant) {
    return jsonResponse({ error: 'usuario_inexistente' }, 404, origen);
  }

  const { error: updError } = await admin.auth.admin.updateUserById(
    idUsuario,
    { password },
  );
  if (updError) {
    return jsonResponse({ error: `auth: ${updError.message}` }, 400, origen);
  }

  await admin
    .from('perfiles')
    .update({ debe_cambiar_contrasena: true })
    .eq('id', idUsuario);

  // Sin esto, "resetear" no expulsa a nadie: los tokens vivos del usuario
  // (o de un atacante) seguirían funcionando hasta expirar.
  const revocadas = await deps.revocarSesiones(idUsuario);
  if (!revocadas) {
    console.error(JSON.stringify({
      evento: 'sesiones_no_revocadas',
      id_usuario: idUsuario,
    }));
    return jsonResponse({
      error: 'sesiones_no_revocadas: la contraseña se cambió pero las ' +
          'sesiones activas no se pudieron cerrar; reintente el reset',
    }, 500, origen);
  }

  return jsonResponse({ ok: true }, 200, origen);
}
