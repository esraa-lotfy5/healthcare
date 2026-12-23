import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Provides the app-wide [SupabaseClient].
///
/// Requires `SupabaseInitializer.initialize` to have completed before it is
/// first read. Tests override it with a mock:
/// `ProviderContainer(overrides: [supabaseClientProvider.overrideWithValue(mock)])`.
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);
