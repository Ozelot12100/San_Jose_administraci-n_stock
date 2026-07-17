// =====================================================================
// crear-usuario — Alta de usuarios (solo administradores del tenant).
// Requiere service_role (crear cuentas en Auth), por eso vive en una
// Edge Function y nunca en el cliente. El llamante se valida con su JWT
// y su perfil (rol administrador, activo); el usuario nuevo nace en el
// MISMO tenant del administrador: imposible crear usuarios cross-tenant.
//
// La lógica vive aquí (handler + deps inyectables) para poder testearla
// con clientes falsos; index.ts solo la conecta a Deno.serve.
// =====================================================================
import { createClient, type SupabaseClient } from 'jsr:@supabase/supabase-js@2';
import { corsHeaders, jsonResponse } from '../_shared/cors.ts';

interface CrearUsuarioBody {
  email: string;
  password: string;
  nombre_completo: string;
  rol: 'administrador' | 'empleado';
  id_area: string | null;
}

export interface Deps {
  /** Cliente anon con el JWT del llamante: respeta RLS. */
  comoLlamante(authHeader: string): SupabaseClient;
  /** Cliente service_role: salta RLS, solo para las operaciones admin. */
  admin(): SupabaseClient;
}

export function depsReales(): Deps {
  const url = Deno.env.get('SUPABASE_URL')!;
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  return {
    comoLlamante: (authHeader) =>
      createClient(url, anonKey, {
        global: { headers: { Authorization: authHeader } },
      }),
    admin: () => createClient(url, serviceKey),
  };
}

export async function handler(req: Request, deps: Deps): Promise<Response> {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'metodo_no_permitido' }, 405);
  }

  // 1. Identificar al llamante con SU token (respeta RLS).
  const authHeader = req.headers.get('Authorization') ?? '';
  const comoLlamante = deps.comoLlamante(authHeader);
  const { data: userData, error: userError } =
    await comoLlamante.auth.getUser();
  if (userError || !userData.user) {
    return jsonResponse({ error: 'no_autenticado' }, 401);
  }

  const { data: perfil } = await comoLlamante
    .from('perfiles')
    .select('tenant_id, rol, activo')
    .eq('id', userData.user.id)
    .maybeSingle();
  if (!perfil || perfil.rol !== 'administrador' || !perfil.activo) {
    return jsonResponse({ error: 'no_autorizado' }, 403);
  }

  // 2. Validar payload.
  let body: CrearUsuarioBody;
  try {
    body = await req.json();
  } catch {
    return jsonResponse({ error: 'json_invalido' }, 400);
  }
  const email = (body.email ?? '').trim().toLowerCase();
  const password = body.password ?? '';
  const nombre = (body.nombre_completo ?? '').trim();
  const rol = body.rol;
  const idArea = body.id_area ?? null;

  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) {
    return jsonResponse({ error: 'email_invalido' }, 400);
  }
  if (password.length < 8) {
    return jsonResponse({ error: 'password_corta: mínimo 8 caracteres' }, 400);
  }
  if (nombre.length === 0) {
    return jsonResponse({ error: 'nombre_requerido' }, 400);
  }
  if (rol !== 'administrador' && rol !== 'empleado') {
    return jsonResponse({ error: 'rol_invalido' }, 400);
  }
  if (rol === 'empleado' && !idArea) {
    return jsonResponse({ error: 'area_requerida_para_empleado' }, 400);
  }

  // 3. Crear cuenta Auth + perfil con service_role (transaccional a mano:
  //    si el perfil falla, se elimina la cuenta Auth para no dejar huérfanos).
  const admin = deps.admin();

  if (idArea) {
    const { data: area } = await admin
      .from('areas')
      .select('id')
      .eq('id', idArea)
      .eq('tenant_id', perfil.tenant_id)
      .eq('activo', true)
      .maybeSingle();
    if (!area) return jsonResponse({ error: 'area_invalida' }, 400);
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
    );
  }

  const { data: perfilNuevo, error: perfilError } = await admin
    .from('perfiles')
    .insert({
      id: creado.user.id,
      tenant_id: perfil.tenant_id,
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
    await admin.auth.admin.deleteUser(creado.user.id);
    return jsonResponse({ error: `perfil: ${perfilError.message}` }, 400);
  }

  return jsonResponse({ perfil: perfilNuevo }, 201);
}
