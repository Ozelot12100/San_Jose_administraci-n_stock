// =====================================================================
// resetear-contrasena — Un administrador restablece la contraseña de un
// usuario de SU MISMO tenant. El usuario queda obligado a cambiarla en
// su siguiente inicio de sesión (debe_cambiar_contrasena = true).
//
// La lógica vive aquí (handler + deps inyectables) para poder testearla
// con clientes falsos; index.ts solo la conecta a Deno.serve.
// =====================================================================
import { createClient, type SupabaseClient } from 'jsr:@supabase/supabase-js@2';
import { corsHeaders, jsonResponse } from '../_shared/cors.ts';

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

  let body: { id_usuario?: string; password?: string };
  try {
    body = await req.json();
  } catch {
    return jsonResponse({ error: 'json_invalido' }, 400);
  }
  const idUsuario = body.id_usuario ?? '';
  const password = body.password ?? '';
  if (!idUsuario) return jsonResponse({ error: 'id_usuario_requerido' }, 400);
  if (password.length < 8) {
    return jsonResponse({ error: 'password_corta: mínimo 8 caracteres' }, 400);
  }

  const admin = deps.admin();

  // El objetivo debe pertenecer al MISMO tenant del administrador.
  const { data: objetivo } = await admin
    .from('perfiles')
    .select('id, tenant_id')
    .eq('id', idUsuario)
    .maybeSingle();
  if (!objetivo || objetivo.tenant_id !== perfil.tenant_id) {
    return jsonResponse({ error: 'usuario_inexistente' }, 404);
  }

  const { error: updError } = await admin.auth.admin.updateUserById(
    idUsuario,
    { password },
  );
  if (updError) {
    return jsonResponse({ error: `auth: ${updError.message}` }, 400);
  }

  await admin
    .from('perfiles')
    .update({ debe_cambiar_contrasena: true })
    .eq('id', idUsuario);

  return jsonResponse({ ok: true });
}
