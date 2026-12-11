import 'package:flutter_test/flutter_test.dart';
import 'package:warmups/warmup3_form/validators.dart';

void main() {
  test('name rule', () {
    expect(validateName(null), 'Name is required');
    expect(validateName('   '), 'Name is required');
    expect(validateName('A'), 'Name is too short');
    expect(validateName(' Aru '), isNull);
  });

  test('email rule', () {
    expect(validateEmail(''), 'Email is required');
    expect(validateEmail('a@b'), 'Enter a valid email');
    expect(validateEmail('student@kbtu.kz'), isNull);
  });
}
