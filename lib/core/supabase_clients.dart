import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Único punto de acceso al cliente Supabase para toda la app.
/// En tests se sobreescribe con un mock:
///   ProviderScope(overrides: [supabaseProvider.overrideWithValue(mock)])
final supabaseProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);
