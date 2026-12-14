/// A country for the login mobile number: flag, name, dialling code and
/// how many digits a mobile number has there (without the code).
class CountryCode {
  final String isoCode;
  final String name;
  final String flag;

  /// Digits only, e.g. "91".
  final String dialCode;
  final int minLength;
  final int maxLength;

  const CountryCode({
    required this.isoCode,
    required this.name,
    required this.flag,
    required this.dialCode,
    required this.minLength,
    required this.maxLength,
  });

  /// "+91".
  String get displayCode => '+$dialCode';

  /// Search by name, ISO code or dialling code ("ind", "AE", "+971", "971").
  bool matches(String query) {
    final q = query.trim().toLowerCase().replaceFirst('+', '');
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) || isoCode.toLowerCase() == q || dialCode.startsWith(q);
  }
}

/// Countries offered on the login page. India is the default.
abstract final class CountryCodes {
  static const CountryCode india = CountryCode(
    isoCode: 'IN',
    name: 'India',
    flag: '🇮🇳',
    dialCode: '91',
    minLength: 10,
    maxLength: 10,
  );

  static const List<CountryCode> all = [
    india,
    CountryCode(
      isoCode: 'AE',
      name: 'United Arab Emirates',
      flag: '🇦🇪',
      dialCode: '971',
      minLength: 9,
      maxLength: 9,
    ),
    CountryCode(
      isoCode: 'SA',
      name: 'Saudi Arabia',
      flag: '🇸🇦',
      dialCode: '966',
      minLength: 9,
      maxLength: 9,
    ),
    CountryCode(
      isoCode: 'QA',
      name: 'Qatar',
      flag: '🇶🇦',
      dialCode: '974',
      minLength: 8,
      maxLength: 8,
    ),
    CountryCode(
      isoCode: 'OM',
      name: 'Oman',
      flag: '🇴🇲',
      dialCode: '968',
      minLength: 8,
      maxLength: 8,
    ),
    CountryCode(
      isoCode: 'KW',
      name: 'Kuwait',
      flag: '🇰🇼',
      dialCode: '965',
      minLength: 8,
      maxLength: 8,
    ),
    CountryCode(
      isoCode: 'BH',
      name: 'Bahrain',
      flag: '🇧🇭',
      dialCode: '973',
      minLength: 8,
      maxLength: 8,
    ),
    CountryCode(
      isoCode: 'US',
      name: 'United States',
      flag: '🇺🇸',
      dialCode: '1',
      minLength: 10,
      maxLength: 10,
    ),
    CountryCode(
      isoCode: 'CA',
      name: 'Canada',
      flag: '🇨🇦',
      dialCode: '1',
      minLength: 10,
      maxLength: 10,
    ),
    CountryCode(
      isoCode: 'GB',
      name: 'United Kingdom',
      flag: '🇬🇧',
      dialCode: '44',
      minLength: 10,
      maxLength: 10,
    ),
    CountryCode(
      isoCode: 'AU',
      name: 'Australia',
      flag: '🇦🇺',
      dialCode: '61',
      minLength: 9,
      maxLength: 9,
    ),
    CountryCode(
      isoCode: 'SG',
      name: 'Singapore',
      flag: '🇸🇬',
      dialCode: '65',
      minLength: 8,
      maxLength: 8,
    ),
    CountryCode(
      isoCode: 'MY',
      name: 'Malaysia',
      flag: '🇲🇾',
      dialCode: '60',
      minLength: 9,
      maxLength: 10,
    ),
    CountryCode(
      isoCode: 'LK',
      name: 'Sri Lanka',
      flag: '🇱🇰',
      dialCode: '94',
      minLength: 9,
      maxLength: 9,
    ),
    CountryCode(
      isoCode: 'NP',
      name: 'Nepal',
      flag: '🇳🇵',
      dialCode: '977',
      minLength: 10,
      maxLength: 10,
    ),
    CountryCode(
      isoCode: 'BD',
      name: 'Bangladesh',
      flag: '🇧🇩',
      dialCode: '880',
      minLength: 10,
      maxLength: 10,
    ),
  ];

  /// The country for a saved dialling code (+ ISO code, since +1 is shared);
  /// India when unknown.
  static CountryCode find({String? dialCode, String? isoCode}) {
    for (final c in all) {
      if (isoCode != null && c.isoCode == isoCode) return c;
    }
    for (final c in all) {
      if (c.dialCode == dialCode) return c;
    }
    return india;
  }
}
