class SupabaseConfig {
  SupabaseConfig._();

  static const String projectUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://bpixqlqpnnnonkszwqps.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_j_ptA5noyCDytNE-k3Pv2Q_Z5IT2TyK',
  );

  static const String authUrl = '$projectUrl/auth/v1/';
  static const String restUrl = '$projectUrl/rest/v1/';
}
