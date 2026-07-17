// Punto de entrada de la Edge Function: conecta el handler testeable
// (handler.ts) con el runtime. Toda la lógica vive en handler.ts.
import { depsReales, handler } from './handler.ts';

Deno.serve((req) => handler(req, depsReales()));
