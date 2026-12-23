/// Country dialing metadata and E.164 phone parsing/validation helpers.
class CountryPhone {
  const CountryPhone({
    required this.isoCode,
    required this.name,
    required this.flag,
    required this.dialCode,
    required this.minLength,
    required this.maxLength,
    this.exampleHint = '',
  });

  final String isoCode;
  final String name;
  final String flag;
  final String dialCode;
  final int minLength;
  final int maxLength;
  final String exampleHint;

  String toE164(String localDigits) {
    final digits = localDigits.replaceAll(RegExp(r'\D'), '');
    return '$dialCode$digits';
  }

  String? validateLocalNumber(String? rawValue) {
    final digits = (rawValue ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return 'Phone number is required';
    }
    if (digits.length < minLength || digits.length > maxLength) {
      if (minLength == maxLength) {
        return 'Enter a valid $minLength-digit mobile number for $name ($dialCode)';
      }
      return 'Enter $minLength–$maxLength digits for $name ($dialCode)';
    }
    if (isoCode == 'IN' && !RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      return 'India mobile number must start with 6, 7, 8, or 9';
    }
    return null;
  }
}

class CountryPhoneData {
  CountryPhoneData._();

  static const CountryPhone india = CountryPhone(
    isoCode: 'IN',
    name: 'India',
    flag: '🇮🇳',
    dialCode: '+91',
    minLength: 10,
    maxLength: 10,
    exampleHint: '9876543210',
  );

  static const List<CountryPhone> countries = <CountryPhone>[
    india,
    CountryPhone(
      isoCode: 'US',
      name: 'United States',
      flag: '🇺🇸',
      dialCode: '+1',
      minLength: 10,
      maxLength: 10,
      exampleHint: '4155552671',
    ),
    CountryPhone(
      isoCode: 'GB',
      name: 'United Kingdom',
      flag: '🇬🇧',
      dialCode: '+44',
      minLength: 10,
      maxLength: 10,
      exampleHint: '7911123456',
    ),
    CountryPhone(
      isoCode: 'AE',
      name: 'United Arab Emirates',
      flag: '🇦🇪',
      dialCode: '+971',
      minLength: 9,
      maxLength: 9,
      exampleHint: '501234567',
    ),
    CountryPhone(
      isoCode: 'SG',
      name: 'Singapore',
      flag: '🇸🇬',
      dialCode: '+65',
      minLength: 8,
      maxLength: 8,
      exampleHint: '81234567',
    ),
    CountryPhone(
      isoCode: 'AU',
      name: 'Australia',
      flag: '🇦🇺',
      dialCode: '+61',
      minLength: 9,
      maxLength: 9,
      exampleHint: '412345678',
    ),
    CountryPhone(
      isoCode: 'CA',
      name: 'Canada',
      flag: '🇨🇦',
      dialCode: '+1',
      minLength: 10,
      maxLength: 10,
      exampleHint: '4165550199',
    ),
    CountryPhone(
      isoCode: 'DE',
      name: 'Germany',
      flag: '🇩🇪',
      dialCode: '+49',
      minLength: 10,
      maxLength: 11,
      exampleHint: '15123456789',
    ),
    CountryPhone(
      isoCode: 'FR',
      name: 'France',
      flag: '🇫🇷',
      dialCode: '+33',
      minLength: 9,
      maxLength: 9,
      exampleHint: '612345678',
    ),
    CountryPhone(
      isoCode: 'SA',
      name: 'Saudi Arabia',
      flag: '🇸🇦',
      dialCode: '+966',
      minLength: 9,
      maxLength: 9,
      exampleHint: '501234567',
    ),
    CountryPhone(
      isoCode: 'QA',
      name: 'Qatar',
      flag: '🇶🇦',
      dialCode: '+974',
      minLength: 8,
      maxLength: 8,
      exampleHint: '33123456',
    ),
    CountryPhone(
      isoCode: 'MY',
      name: 'Malaysia',
      flag: '🇲🇾',
      dialCode: '+60',
      minLength: 9,
      maxLength: 10,
      exampleHint: '123456789',
    ),
    CountryPhone(
      isoCode: 'LK',
      name: 'Sri Lanka',
      flag: '🇱🇰',
      dialCode: '+94',
      minLength: 9,
      maxLength: 9,
      exampleHint: '712345678',
    ),
    CountryPhone(
      isoCode: 'BD',
      name: 'Bangladesh',
      flag: '🇧🇩',
      dialCode: '+880',
      minLength: 10,
      maxLength: 10,
      exampleHint: '1712345678',
    ),
    CountryPhone(
      isoCode: 'NP',
      name: 'Nepal',
      flag: '🇳🇵',
      dialCode: '+977',
      minLength: 10,
      maxLength: 10,
      exampleHint: '9841234567',
    ),
    CountryPhone(
      isoCode: 'JP',
      name: 'Japan',
      flag: '🇯🇵',
      dialCode: '+81',
      minLength: 10,
      maxLength: 10,
      exampleHint: '9012345678',
    ),
    CountryPhone(
      isoCode: 'KR',
      name: 'South Korea',
      flag: '🇰🇷',
      dialCode: '+82',
      minLength: 9,
      maxLength: 10,
      exampleHint: '1012345678',
    ),
    CountryPhone(
      isoCode: 'CN',
      name: 'China',
      flag: '🇨🇳',
      dialCode: '+86',
      minLength: 11,
      maxLength: 11,
      exampleHint: '13800138000',
    ),
    CountryPhone(
      isoCode: 'BR',
      name: 'Brazil',
      flag: '🇧🇷',
      dialCode: '+55',
      minLength: 10,
      maxLength: 11,
      exampleHint: '11987654321',
    ),
    CountryPhone(
      isoCode: 'ZA',
      name: 'South Africa',
      flag: '🇿🇦',
      dialCode: '+27',
      minLength: 9,
      maxLength: 9,
      exampleHint: '821234567',
    ),
    CountryPhone(
      isoCode: 'NL',
      name: 'Netherlands',
      flag: '🇳🇱',
      dialCode: '+31',
      minLength: 9,
      maxLength: 9,
      exampleHint: '612345678',
    ),
    CountryPhone(
      isoCode: 'IT',
      name: 'Italy',
      flag: '🇮🇹',
      dialCode: '+39',
      minLength: 9,
      maxLength: 10,
      exampleHint: '3123456789',
    ),
    CountryPhone(
      isoCode: 'ES',
      name: 'Spain',
      flag: '🇪🇸',
      dialCode: '+34',
      minLength: 9,
      maxLength: 9,
      exampleHint: '612345678',
    ),
    CountryPhone(
      isoCode: 'ID',
      name: 'Indonesia',
      flag: '🇮🇩',
      dialCode: '+62',
      minLength: 9,
      maxLength: 12,
      exampleHint: '81234567890',
    ),
  ];

  /// Parses an existing phone string (E.164 or local) into (CountryPhone, localDigits).
  static ({CountryPhone country, String localDigits}) parse(String? rawPhone) {
    final trimmed = (rawPhone ?? '').trim();
    if (trimmed.isEmpty) {
      return (country: india, localDigits: '');
    }

    final compact = trimmed.replaceAll(RegExp(r'[\s\-()]'), '');
    if (compact.startsWith('+')) {
      // Match longest dial code first so +971 doesn't match +9 or +1.
      final sorted = List<CountryPhone>.from(countries)
        ..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));
      for (final c in sorted) {
        if (compact.startsWith(c.dialCode)) {
          final rest = compact.substring(c.dialCode.length).replaceAll(
                RegExp(r'\D'),
                '',
              );
          return (country: c, localDigits: rest);
        }
      }
    }

    final digits = compact.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      return (country: india, localDigits: digits.substring(2));
    }
    return (country: india, localDigits: digits);
  }
}
