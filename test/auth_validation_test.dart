
import 'package:flutter_test/flutter_test.dart';
import 'package:createhub/config/validators/text_field_validator.dart';
import 'package:createhub/core/errors/validation_error.dart';

void main() {
  group('Authentication validation tests', () {
    test('Accept valid email', () {
      expect(
        AppTextFieldValidator.validateEmail('user@example.com'),
        isNull,
      );
    });

    test('Reject invalid email', () {
      expect(
        AppTextFieldValidator.validateEmail('invalid-email'),
        ValidationError.invalidEmail,
      );
    });

    test('Reject empty email', () {
      expect(
        AppTextFieldValidator.validateEmail(''),
        ValidationError.emailRequired,
      );
    });

    test('Accept strong password', () {
      expect(
        AppTextFieldValidator.validatePassword('CreateHub@123'),
        isNull,
      );
    });

    test('Reject weak password', () {
      expect(
        AppTextFieldValidator.validatePassword('123'),
        ValidationError.invalidPassword,
      );
    });

    test('Accept matching passwords', () {
      expect(
        AppTextFieldValidator.validateConfirmPassword(
          'CreateHub@123',
          'CreateHub@123',
        ),
        isNull,
      );
    });

    test('Reject mismatched passwords', () {
      expect(
        AppTextFieldValidator.validateConfirmPassword(
          'Password@123',
          'CreateHub@123',
        ),
        ValidationError.passwordsDoNotMatch,
      );
    });

    test('Accept valid user name', () {
      expect(
        AppTextFieldValidator.validateName('Ahmed'),
        isNull,
      );
    });

    test('Reject name containing numbers', () {
      expect(
        AppTextFieldValidator.validateName('Ahmed123'),
        ValidationError.nameOnlyLetters,
      );
    });
  });
}
