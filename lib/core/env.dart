/// Configuración por entorno vía --dart-define (sin IPs hardcodeadas).
///
/// Desarrollo local (valores por defecto = stack `supabase start` de este repo;
/// la clave publishable local NO es un secreto):
///   flutter run -d chrome
/// Producción:
///   flutter build web \
///     --dart-define=SUPABASE_URL=https://xyz.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=`anon-key-del-proyecto`
abstract final class Env {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'http://127.0.0.1:64321',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH',
  );
}
