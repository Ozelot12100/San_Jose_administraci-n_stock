// Autenticación/autorización compartida: el bloque que antes estaba
// duplicado íntegro en crear-usuario y resetear-contrasena.
import type { SupabaseClient } from 'jsr:@supabase/supabase-js@2';
import { jsonResponse } from './http.ts';

export interface PerfilAdmin {
  id: string;
  id_tenant: string;
}

export type ResultadoAdmin =
  | { ok: true; perfil: PerfilAdmin }
  | { ok: false; res: Response };

/** Identifica al llamante con SU token (respeta RLS) y exige que sea un
 * administrador activo. Devuelve su perfil o la Response de error. */
export async function exigirAdmin(
  req: Request,
  comoLlamante: SupabaseClient,
  origen: string | null,
): Promise<ResultadoAdmin> {
  const { data: userData, error: userError } =
    await comoLlamante.auth.getUser();
  if (userError || !userData.user) {
    return { ok: false, res: jsonResponse({ error: 'no_autenticado' }, 401, origen) };
  }

  const { data: perfil } = await comoLlamante
    .from('perfiles')
    .select('id_tenant, rol, activo')
    .eq('id', userData.user.id)
    .maybeSingle();
  if (!perfil || perfil.rol !== 'administrador' || !perfil.activo) {
    return { ok: false, res: jsonResponse({ error: 'no_autorizado' }, 403, origen) };
  }

  return {
    ok: true,
    perfil: { id: userData.user.id, id_tenant: perfil.id_tenant },
  };
}
