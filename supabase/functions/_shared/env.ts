// Lectura validada del entorno: si falta algo, la función truena al
// ARRANCAR con un mensaje claro, no a mitad de un request.
export interface Entorno {
  url: string;
  anonKey: string;
  serviceKey: string;
  /** Orígenes permitidos para CORS (además de localhost en dev). */
  origenesPermitidos: string[];
}

const ORIGEN_PRODUCCION = 'https://san-jose-inventario.vercel.app';

export function leerEntorno(): Entorno {
  const url = Deno.env.get('SUPABASE_URL');
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY');
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  const faltan = [
    !url && 'SUPABASE_URL',
    !anonKey && 'SUPABASE_ANON_KEY',
    !serviceKey && 'SUPABASE_SERVICE_ROLE_KEY',
  ].filter(Boolean);
  if (faltan.length > 0) {
    throw new Error(`Variables de entorno faltantes: ${faltan.join(', ')}`);
  }
  // CORS_ORIGENES: lista separada por comas para añadir orígenes (p. ej.
  // previews de Vercel) sin tocar código: supabase secrets set CORS_ORIGENES=...
  const extra = (Deno.env.get('CORS_ORIGENES') ?? '')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
  return {
    url: url!,
    anonKey: anonKey!,
    serviceKey: serviceKey!,
    origenesPermitidos: [ORIGEN_PRODUCCION, ...extra],
  };
}
