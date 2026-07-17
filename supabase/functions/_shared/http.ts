// Respuestas HTTP y CORS de las Edge Functions.
//
// CORS restringido (antes era '*'): solo la PWA de producción, los
// orígenes extra de CORS_ORIGENES y localhost (desarrollo). El JWT sigue
// siendo la barrera real de autorización; esto reduce superficie.

const LOCALHOST = /^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;

export function origenPermitido(
  origen: string | null,
  permitidos: string[],
): string | null {
  if (!origen) return null;
  if (permitidos.includes(origen) || LOCALHOST.test(origen)) return origen;
  return null;
}

function cabecerasCors(origen: string | null): HeadersInit {
  if (!origen) return { Vary: 'Origin' };
  return {
    'Access-Control-Allow-Origin': origen,
    'Access-Control-Allow-Headers':
      'authorization, x-client-info, apikey, content-type',
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    Vary: 'Origin',
  };
}

/** Respuesta al preflight OPTIONS. */
export function respuestaPreflight(origen: string | null): Response {
  return new Response('ok', { headers: cabecerasCors(origen) });
}

/** Respuesta JSON con las cabeceras CORS del origen (si está permitido). */
export function jsonResponse(
  body: unknown,
  status = 200,
  origen: string | null = null,
): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cabecerasCors(origen), 'Content-Type': 'application/json' },
  });
}
