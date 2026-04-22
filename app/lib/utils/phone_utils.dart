String normalizeToE164(String raw) {
  var s = raw.trim();
  if (s.isEmpty) throw Exception('Phone is empty');
  // Remove spaces, dashes, parentheses
  s = s.replaceAll(RegExp(r'[\s\-()]'), '');
  // If already starts with +, assume valid E.164
  if (s.startsWith('+')) return s;
  // If starts with 0 and length 11 (03XXXXXXXXX)
  if (s.startsWith('0') && s.length == 11) {
    return '+92' + s.substring(1);
  }
  // If starts with 3 and length 10 (3XXXXXXXXX), add +92
  if (s.startsWith('3') && s.length == 10) {
    return '+92' + s;
  }
  // If starts with 92 and length 12, add +
  if (s.startsWith('92') && s.length == 12) {
    return '+' + s;
  }
  throw Exception('Unable to normalize phone number. Please enter in format 03xxxxxxxxx or include country code.');
}

