import 'package:dart_form_guard/dart_form_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('String validators', () {
    test('required handles null, strings, iterables, and maps', () {
      final strReq = Guard.required();
      expect(strReq.validate(null)?.code, 'required');
      expect(strReq.validate('   ')?.code, 'required');
      expect(strReq.validate('ok'), isNull);

      final noTrim = Guard.required(trim: false);
      expect(noTrim.validate('   '), isNull);

      final listReq = Guard.requiredValue<List<int>>();
      expect(listReq.validate(const [])?.code, 'required');
      expect(listReq.validate(const [1]), isNull);

      final mapReq = Guard.requiredValue<Map<String, int>>();
      expect(mapReq.validate(const {})?.code, 'required');
      expect(mapReq.validate(const {'a': 1}), isNull);
    });

    test('minLength and maxLength', () {
      final min3 = Guard.minLength(3);
      expect(min3.validate(null)?.code, 'min_length');
      expect(min3.validate('ab')?.code, 'min_length');
      expect(min3.validate('abc'), isNull);

      final max4 = Guard.maxLength(4);
      expect(max4.validate(null), isNull);
      expect(max4.validate('abcd'), isNull);
      expect(max4.validate('abcde')?.code, 'max_length');
    });

    test('email, url, pattern, alphaNumeric, matchesField', () {
      final email = Guard.email();
      expect(email.validate('alice@example.com'), isNull);
      expect(email.validate('invalid@'), isNotNull);
      expect(email.validate(null), isNotNull);

      final url = Guard.url();
      expect(url.validate('https://pub.dev/packages/dart_form_guard'), isNull);
      expect(url.validate('ftp://example.com'), isNotNull);
      expect(url.validate(''), isNotNull);

      final pat = Guard.pattern(RegExp(r'^[A-Z]{2}\d{2}$'));
      expect(pat.validate('AB12'), isNull);
      expect(pat.validate('ab12'), isNotNull);

      final alpha = Guard.alphaNumeric();
      expect(alpha.validate('User123'), isNull);
      expect(alpha.validate('User_123'), isNotNull);

      var target = 'Secret1!';
      final matches = Guard.matchesField(() => target, label: 'Password');
      expect(matches.validate('Secret1!'), isNull);
      expect(matches.validate('other')?.message, 'Must match Password.');
      target = 'Changed1!';
      expect(matches.validate('Secret1!'), isNotNull);
    });
  });

  group('Number validators', () {
    test('min, max, range (inclusive and exclusive)', () {
      expect(Guard.min(10).validate(10), isNull);
      expect(Guard.min(10).validate(9)?.code, 'min');
      expect(Guard.min(10, inclusive: false).validate(10)?.code, 'min');
      expect(Guard.min(10).validate(null)?.code, 'min');

      expect(Guard.max(10).validate(10), isNull);
      expect(Guard.max(10).validate(11)?.code, 'max');
      expect(Guard.max(10, inclusive: false).validate(10)?.code, 'max');
      expect(Guard.max(10).validate(null)?.code, 'max');

      expect(Guard.range(1, 5).validate(1), isNull);
      expect(Guard.range(1, 5).validate(5), isNull);
      expect(Guard.range(1, 5).validate(6)?.code, 'range');
      expect(Guard.range(1, 5, inclusive: false).validate(1)?.code, 'range');
      expect(Guard.range(1, 5).validate(null)?.code, 'range');
    });

    test('integer, positive, decimalPlaces', () {
      final intV = Guard.integer();
      expect(intV.validate(42), isNull);
      expect(intV.validate(42.0), isNull);
      expect(intV.validate(42.5)?.code, 'integer');
      expect(intV.validate(double.infinity)?.code, 'integer');

      final pos = Guard.positive();
      expect(pos.validate(1), isNull);
      expect(pos.validate(0)?.code, 'positive');
      expect(pos.validate(null)?.code, 'positive');
      expect(Guard.positive(allowZero: true).validate(0), isNull);

      final dec = Guard.decimalPlaces(2);
      expect(dec.validate(12.34), isNull);
      expect(dec.validate(12), isNull);
      expect(dec.validate(12.345)?.code, 'decimal_places');
      expect(dec.validate(null)?.code, 'decimal_places');
    });
  });

  group('Date validators', () {
    test('before, after, dateRange, minAge', () {
      final d1 = DateTime(2025, 1, 1);
      final d2 = DateTime(2025, 6, 1);
      final d3 = DateTime(2025, 12, 31);

      expect(Guard.before(d2).validate(d1), isNull);
      expect(Guard.before(d2).validate(d2)?.code, 'before');
      expect(Guard.before(d2, inclusive: true).validate(d2), isNull);
      expect(Guard.before(d2).validate(null)?.code, 'before');

      expect(Guard.after(d2).validate(d3), isNull);
      expect(Guard.after(d2).validate(d2)?.code, 'after');
      expect(Guard.after(d2, inclusive: true).validate(d2), isNull);
      expect(Guard.after(d2).validate(null)?.code, 'after');

      expect(Guard.dateRange(d1, d3).validate(d2), isNull);
      expect(Guard.dateRange(d1, d3).validate(d1), isNull);
      expect(
        Guard.dateRange(d1, d3, inclusive: false).validate(d1)?.code,
        'date_range',
      );
      expect(Guard.dateRange(d1, d3).validate(null)?.code, 'date_range');

      final refNow = DateTime(2026, 6, 15);
      final age18 = Guard.minAge(18, now: refNow);
      expect(age18.validate(DateTime(2008, 6, 15)), isNull);
      expect(age18.validate(DateTime(2008, 6, 16))?.code, 'min_age');
      expect(age18.validate(null)?.code, 'min_age');
    });
  });

  group('Password validators', () {
    test('strongPassword reports specific missing requirements', () {
      final pw = Guard.strongPassword();
      final err = pw.validate('abc');
      expect(err?.code, 'weak_password');
      expect(err?.message, contains('at least 8 characters'));
      expect(err?.message, contains('an uppercase letter'));
      expect(err?.message, contains('a number'));
      expect(err?.message, contains('a special character'));

      expect(pw.validate('Abcdef1!'), isNull);

      final custom = Guard.strongPassword(message: 'Weak!');
      expect(custom.validate('abc')?.message, 'Weak!');
    });

    test('passwordStrengthScore returns 0 to 4', () {
      expect(Guard.passwordStrength(null), 0);
      expect(Guard.passwordStrength('abc'), 0);
      expect(Guard.passwordStrength('abcdef'), 0);
      expect(Guard.passwordStrength('Abcdef'), 1);
      expect(Guard.passwordStrength('abcdefgh'), 1);
      expect(Guard.passwordStrength('Abcdefgh'), 2);
      expect(Guard.passwordStrength('Abcdef12'), 3);
      expect(Guard.passwordStrength('Abcdefghij12'), 4);
      expect(Guard.passwordStrength('Abcdef1!'), 4);
    });
  });
}
