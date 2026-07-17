// Dependencias inyectables de los handlers: los dos clientes Supabase y
// la revocación de sesiones. Los tests pasan fakes; index.ts pasa las
// reales. Una sola forma para todas las funciones.
import { createClient, type SupabaseClient } from 'jsr:@supabase/supabase-js@2';
import { type Entorno, leerEntorno } from './env.ts';

export interface Deps {
  /** Cliente anon con el JWT del llamante: respeta RLS. */
  comoLlamante(authHeader: string): SupabaseClient;
  /** Cliente service_role: salta RLS, solo para operaciones admin. */
  admin(): SupabaseClient;
  /** Cierra TODAS las sesiones activas de un usuario (GoTrue admin logout).
   * Devuelve false si GoTrue lo rechaza. */
  revocarSesiones(idUsuario: string): Promise<boolean>;
  /** Orígenes permitidos para CORS. */
  origenesPermitidos: string[];
}

export function depsReales(entorno: Entorno = leerEntorno()): Deps {
  const { url, anonKey, serviceKey, origenesPermitidos } = entorno;
  const admin = createClient(url, serviceKey);
  return {
    comoLlamante: (authHeader) =>
      createClient(url, anonKey, {
        global: { headers: { Authorization: authHeader } },
      }),
    admin: () => admin,
    // GoTrue no expone una ruta admin de logout-por-id estable entre
    // versiones: la revocación vive en SQL (interno_revocar_sesiones,
    // solo ejecutable por service_role).
    revocarSesiones: async (idUsuario) => {
      const { error } = await admin.rpc('interno_revocar_sesiones', {
        p_usuario: idUsuario,
      });
      return !error;
    },
    origenesPermitidos,
  };
}
