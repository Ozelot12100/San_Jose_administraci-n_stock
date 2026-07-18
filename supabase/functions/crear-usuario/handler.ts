// =====================================================================
// crear-usuario — Alta de usuarios (solo administradores del tenant).
// Requiere service_role (crear cuentas en Auth), por eso vive en una
// Edge Function y nunca en el cliente. El llamante se valida con su JWT
// y su perfil (rol administrador, activo); el usuario nuevo nace en el
// MISMO tenant del administrador: imposible crear usuarios cross-tenant.
//
// Adaptador HTTP fino: la autorización compartida vive en _shared/auth,
// las respuestas/CORS en _shared/http y los clientes en _shared/deps.
// =====================================================================
import type { Deps } from '../_shared/deps.ts';
import { exigirAdmin } from '../_shared/auth.ts';
import { jsonResponse, origenPermitido, respuestaPreflight } from '../_shared/http.ts';
import { emailValido, passwordValida } from '../_shared/validacion.ts';

interface CrearUsuarioBody {
  email: string;
  password: string;
  nombre_completo: string;
  rol: 'administrador' | 'empleado';
  id_area: string | null;
}

export async function handler(req: Request, deps: Deps): Promise<Response> {
  const origen = origenPermitido(
    req.headers.get('Origin'), deps.origenesPermitidos);

  if (req.method === 'OPTIONS') {
    return respuestaPreflight(origen);
  }
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'metodo_no_permitido' }, 405, origen);
  }

  // 1. Solo un administrador activo da de alta usuarios.
  const authHeader = req.headers.get('Authorization') ?? '';
  const admision = await exigirAdmin(req, deps.comoLlamante(authHeader), origen);
  if (!admision.ok) return admision.res;
  const llamante = admision.perfil;

  // 2. Validar payload.
  let body: CrearUsuarioBody;
  try {
    body = await req.json();
  } catch {
    return jsonResponse({ error: 'json_invalido' }, 400, origen);
  }
  const email = (body.email ?? '').trim().toLowerCase();
  const password = body.password ?? '';
  const nombre = (body.nombre_completo ?? '').trim();
  const rol = body.rol;
  const idArea = body.id_area ?? null;

  if (!emailValido(email)) {
    return jsonResponse({ error: 'email_invalido' }, 400, origen);
  }
  if (!passwordValida(password)) {
    return jsonResponse({ error: 'password_corta: mínimo 8 caracteres' }, 400, origen);
  }
  if (nombre.length === 0) {
    return jsonResponse({ error: 'nombre_requerido' }, 400, origen);
  }
  if (rol !== 'administrador' && rol !== 'empleado') {
    return jsonResponse({ error: 'rol_invalido' }, 400, origen);
  }
  if (rol === 'empleado' && !idArea) {
    return jsonResponse({ error: 'area_requerida_para_empleado' }, 400, origen);
  }

  // 3. Crear cuenta Auth + perfil con service_role (transaccional a mano:
  //    si el perfil falla, se elimina la cuenta Auth para no dejar huérfanos).
  const admin = deps.admin();

  if (idArea) {
    const { data: area } = await admin
      .from('areas')
      .select('id')
      .eq('id', idArea)
      .eq('id_tenant', llamante.id_tenant)
      .eq('activo', true)
      .maybeSingle();
    if (!area) return jsonResponse({ error: 'area_invalida' }, 400, origen);
  }

  const { data: creado, error: createError } =
    await admin.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { nombre_completo: nombre },
    });
  if (createError || !creado.user) {
    return jsonResponse(
      { error: `auth: ${createError?.message ?? 'desconocido'}` },
      400,
      origen,
    );
  }

  const { data: perfilNuevo, error: perfilError } = await admin
    .from('perfiles')
    .insert({
      id: creado.user.id,
      id_tenant: llamante.id_tenant,
      email,
      nombre_completo: nombre,
      rol,
      id_area: idArea,
      activo: true,
      debe_cambiar_contrasena: true,
    })
    .select()
    .single();

  if (perfilError) {
    // Compensación: sin perfil la cuenta Auth es un fantasma. Si el
    // rollback también falla, se reporta con código propio y el id queda
    // en el log estructurado para intervención manual.
    const { error: rollbackError } =
      await admin.auth.admin.deleteUser(creado.user.id);
    if (rollbackError) {
      console.error(JSON.stringify({
        evento: 'cuenta_huerfana',
        id_usuario: creado.user.id,
        email,
        error_perfil: perfilError.message,
        error_rollback: rollbackError.message,
      }));
      return jsonResponse({
        error: 'cuenta_huerfana: el perfil falló y la cuenta Auth no se pudo ' +
            'revertir; reporte este error al soporte',
        id_usuario: creado.user.id,
      }, 500, origen);
    }
    return jsonResponse({ error: `perfil: ${perfilError.message}` }, 400, origen);
  }

  return jsonResponse({ perfil: perfilNuevo }, 201, origen);
}
