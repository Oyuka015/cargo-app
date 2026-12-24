import 'app_config.dart';

String? validateName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Нэрээ оруулна уу';
  return null;
}

String? validatePhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return 'Утсаа оруулна уу';
  
  if (!RegExp(r'^[6-9][0-9]{7}$').hasMatch(phone)) {
    return 'Утас 8 оронтой, 6–9-өөр эхэлнэ';
  }
  return null;
}

String? validatePassword(String? value) { 
  final password = value ?? '';
  if (password.isEmpty) return 'Нууц үгээ оруулна уу';
  if (password.length < 6) return 'Хамгийн багадаа 6 тэмдэгт';
  return null;
}

String? validateTrackingCode(String? value) {
  final code = value?.trim() ?? '';
  if (code.isEmpty) return 'Трак кодоо оруулна уу';
  if (!RegExp(r'^[A-Za-z0-9]{8,20}$').hasMatch(code)) {
    return 'Трак код 8–20 тэмдэгт, зөвхөн латин үсэг, тоо';
  }
  return null;
}

String? validateDescription(String? value) {
  final description = value?.trim() ?? '';
  if (description.isEmpty) return 'Барааны тайлбар оруулна уу';
  return null;
}

String? validateWeight(String? value) {
  final grams = parseWeightToGrams(value ?? '');
  if (grams == null) return 'Жинг тоогоор оруулна уу (жишээ: 2.5)';
  if (grams <= 0 || grams > AppConfig.maxWeightGrams) {
    return 'Жин 0-ээс их, 1000 кг хүртэл байна';
  }
  return null;
}

String normalizeTrackingCode(String value) => value.trim().toUpperCase();

int? parseWeightToGrams(String value) {
  final text = value.trim().replaceAll(',', '.');
  if (!RegExp(r'^[0-9]{1,4}(\.[0-9]{1,3})?$').hasMatch(text)) return null;
  final parts = text.split('.');
  final kilograms = int.parse(parts[0]); 
  final fraction = parts.length == 2 ? parts[1].padRight(3, '0') : '000';
  return kilograms * 1000 + int.parse(fraction);
}