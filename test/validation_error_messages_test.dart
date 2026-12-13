import 'package:flutter_test/flutter_test.dart';
import 'package:heal_care/core/errors/messages/validation_error_messages.dart';

void main() {
  test('accepts valid email aliases used by the test accounts', () {
    expect(
      ValidationErrorTexts.emailValidation(
        'elshamy+healcare-patient-20261213@gmail.com',
      ),
      isNull,
    );
  });

  test('rejects malformed email addresses', () {
    expect(
      ValidationErrorTexts.emailValidation('test@test'),
      'Please enter a valid email',
    );
  });
}
