import 'package:flutter_test/flutter_test.dart';
import 'package:heal_care/core/config/supabase_config.dart';

void main() {
  test('Supabase configuration targets the restored project', () {
    expect(
      SupabaseConfig.projectUrl,
      'https://bpixqlqpnnnonkszwqps.supabase.co',
    );
    expect(
      SupabaseConfig.restUrl,
      'https://bpixqlqpnnnonkszwqps.supabase.co/rest/v1/',
    );
    expect(SupabaseConfig.publishableKey, startsWith('sb_publishable_'));
  });
}
