import '../variant.dart';

String? validatePatientName(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Enter the patient name';
  }
  return null;
}

String? validatePhone(String? v) {
  if (v == null || v.isEmpty) {
    return 'Enter a phone number';
  }
  if (!RegExp('^$phonePrefix[0-9]{8}\$').hasMatch(v)) {
    return 'Phone must be 11 digits starting with $phonePrefix';
  }
  return null;
}

String? validateDate(String? v) {
  if (v == null || v.isEmpty) {
    return 'Choose a date';
  }
  return null;
}

String? validateTime(String? v) {
  if (v == null || v.isEmpty) {
    return 'Choose a time';
  }
  return null;
}