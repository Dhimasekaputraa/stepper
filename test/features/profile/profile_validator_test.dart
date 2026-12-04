import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/features/profile/domain/profile_validators.dart';

void main() {
  group('validateNickname (BR-01)', () {
    test('kosong ditolak', () => expect(validateNickname('   '), isNotNull));
    test('1 karakter diterima', () => expect(validateNickname('A'), isNull));
    test('30 karakter diterima',
        () => expect(validateNickname('a' * 30), isNull));
    test('31 karakter ditolak',
        () => expect(validateNickname('a' * 31), isNotNull));
  });

  group('validateAge (BR-01)', () {
    test('bukan angka ditolak', () => expect(validateAge('abc'), isNotNull));
    test('desimal ditolak', () => expect(validateAge('20.5'), isNotNull));
    test('9 ditolak', () => expect(validateAge('9'), isNotNull));
    test('10 diterima', () => expect(validateAge('10'), isNull));
    test('100 diterima', () => expect(validateAge('100'), isNull));
    test('101 ditolak', () => expect(validateAge('101'), isNotNull));
  });
}
