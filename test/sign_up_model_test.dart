import 'package:flutter_test/flutter_test.dart';
import 'package:heal_care/features/auth/data/models/sign_up_model.dart';

void main() {
  test('parses a signup response that contains an immediate session', () {
    final model = SignUpModel.fromJson({
      'access_token': 'access-token',
      'refresh_token': 'refresh-token',
      'user': {
        'id': 'patient-id',
        'email': 'patient@example.com',
      },
    });

    expect(model.accessToken, 'access-token');
    expect(model.refreshToken, 'refresh-token');
    expect(model.user?.id, 'patient-id');
  });

  test('parses a flat user response when email confirmation is required', () {
    final model = SignUpModel.fromJson({
      'id': 'doctor-id',
      'email': 'doctor@example.com',
      'confirmation_sent_at': '2026-12-13T13:04:11Z',
    });

    expect(model.accessToken, isNull);
    expect(model.user?.id, 'doctor-id');
    expect(model.user?.email, 'doctor@example.com');
  });
}
