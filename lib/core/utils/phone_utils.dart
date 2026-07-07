class PhoneUtils {
  /// Max digits for Pakistani mobile input (e.g. 923001234567).
  static const int maxPakistaniDigits = 12;

  /// Local format with leading zero (e.g. 03001234567).
  static const int localPakistaniDigits = 11;

  /// Without leading zero (e.g. 3001234567).
  static const int mobilePakistaniDigits = 10;

  static String digitsOnly(String phone) => phone.replaceAll(RegExp(r'[^0-9]'), '');

  /// Formats a Pakistani phone number to start with +92 (country code), removing leading 0
  static String formatPakistaniNumber(String phone) {
    final digitsOnlyValue = digitsOnly(phone);

    if (digitsOnlyValue.isEmpty) {
      return '';
    }

    if (digitsOnlyValue.startsWith('92')) {
      return '+$digitsOnlyValue';
    }

    if (digitsOnlyValue.startsWith('0')) {
      return '+92${digitsOnlyValue.substring(1)}';
    }

    return '+92$digitsOnlyValue';
  }

  /// Returns an error message if invalid, otherwise null.
  static String? validatePakistaniPhone(String? value, {String? requiredMessage}) {
    if (value == null || value.trim().isEmpty) {
      return requiredMessage ?? 'Phone number required hai';
    }

    final digits = digitsOnly(value);
    if (digits.length < mobilePakistaniDigits) {
      return 'Kam se kam $mobilePakistaniDigits number likhein';
    }
    if (digits.length > maxPakistaniDigits) {
      return 'Zyada se zyada $maxPakistaniDigits number ho sakte hain';
    }

    if (digits.length == localPakistaniDigits) {
      if (!digits.startsWith('03')) {
        return 'Mobile number 03 se start hona chahiye';
      }
      return null;
    }

    if (digits.length == mobilePakistaniDigits) {
      if (!digits.startsWith('3')) {
        return 'Mobile number 3 se start hona chahiye';
      }
      return null;
    }

    if (digits.length == maxPakistaniDigits) {
      if (!digits.startsWith('923')) {
        return 'Country code ke sath 923 se start hona chahiye';
      }
      return null;
    }

    return 'Sahi Pakistani mobile number likhein (03XX ya 923XX)';
  }
}
