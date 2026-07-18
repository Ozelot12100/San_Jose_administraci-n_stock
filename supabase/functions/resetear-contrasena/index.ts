// Punto de entrada: valida el entorno al arrancar y conecta el handler
// testeable con el runtime. Toda la lógica vive en handler.ts.
import { depsReales } from '../_shared/deps.ts';
import { handler } from './handler.ts';

const deps = depsReales();
Deno.serve((req) => handler(req, deps));
