// =====================================================================
// fakes_test.ts — Cliente Supabase falso para los tests de las Edge
// Functions. Simula lo mínimo que usan los handlers: auth.getUser,
// auth.admin.{createUser,deleteUser,updateUserById} y los builders
// encadenables de PostgREST (from().select().eq()...maybeSingle()).
// Solo se importa desde *.test.ts: nunca entra al bundle desplegado.
// =====================================================================
import type { SupabaseClient } from 'jsr:@supabase/supabase-js@2';
import type { Deps } from './deps.ts';

export interface Resultado {
  data?: unknown;
  error?: { message: string } | null;
}

/** Builder encadenable: cualquier método devuelve this; los terminales
 * (maybeSingle/single) y el await directo resuelven el resultado fijado. */
class FakeBuilder implements PromiseLike<Resultado> {
  constructor(private readonly resultado: Resultado) {}
  select(_columnas?: string) { return this; }
  insert(_valores?: unknown) { return this; }
  update(_valores?: unknown) { return this; }
  eq(_columna: string, _valor: unknown) { return this; }
  maybeSingle(): Promise<{ data: unknown; error: unknown }> {
    return Promise.resolve({
      data: this.resultado.data ?? null,
      error: this.resultado.error ?? null,
    });
  }
  single() { return this.maybeSingle(); }
  // deno-lint-ignore no-explicit-any
  then<T>(onfulfilled?: (value: any) => T | PromiseLike<T>): PromiseLike<T> {
    return this.maybeSingle().then(onfulfilled);
  }
}

export interface OpcionesFake {
  /** Usuario que devuelve auth.getUser(); null = no autenticado. */
  usuario?: { id: string } | null;
  /** Resultados por tabla, consumidos en orden por cada from(tabla). */
  tablas?: Record<string, Resultado[]>;
  /** Resultado de auth.admin.createUser. */
  crearUsuario?: { data: { user: { id: string } | null }; error: { message: string } | null };
  /** Resultado de auth.admin.deleteUser (el rollback). */
  borrarUsuario?: { error: { message: string } | null };
  /** Resultado de auth.admin.updateUserById. */
  actualizarUsuario?: { error: { message: string } | null };
  /** Registro de llamadas, para asserts. */
  llamadas?: {
    creados?: unknown[];
    borrados?: string[];
    actualizados?: { id: string; attrs: unknown }[];
    updatesTabla?: { tabla: string; valores: unknown }[];
  };
}

export function fakeCliente(opciones: OpcionesFake): SupabaseClient {
  const colas = new Map<string, Resultado[]>(
    Object.entries(opciones.tablas ?? {}).map(([t, rs]) => [t, [...rs]]),
  );
  const llamadas = opciones.llamadas ?? {};

  const cliente = {
    auth: {
      getUser: () =>
        Promise.resolve(
          opciones.usuario
            ? { data: { user: opciones.usuario }, error: null }
            : { data: { user: null }, error: { message: 'no autenticado' } },
        ),
      admin: {
        createUser: (attrs: unknown) => {
          (llamadas.creados ??= []).push(attrs);
          return Promise.resolve(
            opciones.crearUsuario ??
              { data: { user: { id: 'usuario-nuevo-id' } }, error: null },
          );
        },
        deleteUser: (id: string) => {
          (llamadas.borrados ??= []).push(id);
          return Promise.resolve(
            opciones.borrarUsuario ?? { data: null, error: null },
          );
        },
        updateUserById: (id: string, attrs: unknown) => {
          (llamadas.actualizados ??= []).push({ id, attrs });
          return Promise.resolve(opciones.actualizarUsuario ?? { error: null });
        },
      },
    },
    from: (tabla: string) => {
      const cola = colas.get(tabla);
      const resultado = cola?.length ? cola.shift()! : {};
      const builder = new FakeBuilder(resultado);
      const update = builder.update.bind(builder);
      builder.update = (valores?: unknown) => {
        (llamadas.updatesTabla ??= []).push({ tabla, valores });
        return update(valores);
      };
      return builder;
    },
  };
  return cliente as unknown as SupabaseClient;
}

export interface OpcionesDeps {
  /** Resultado de revocarSesiones (default true) + registro de llamadas. */
  revocacionExitosa?: boolean;
  revocados?: string[];
  origenesPermitidos?: string[];
}

/** Deps de handler con ambos clientes falsos. */
export function fakeDeps(
  llamante: SupabaseClient,
  admin: SupabaseClient,
  opciones: OpcionesDeps = {},
): Deps {
  return {
    comoLlamante: (_h: string) => llamante,
    admin: () => admin,
    revocarSesiones: (id: string) => {
      opciones.revocados?.push(id);
      return Promise.resolve(opciones.revocacionExitosa ?? true);
    },
    origenesPermitidos: opciones.origenesPermitidos ??
      ['https://san-jose-inventario.vercel.app'],
  };
}

/** Request POST con JSON y Authorization de prueba. */
export function postJson(url: string, body: unknown): Request {
  return new Request(url, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: 'Bearer token-de-prueba',
    },
    body: JSON.stringify(body),
  });
}
