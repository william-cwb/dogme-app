import 'package:flutter/services.dart';

/// Regex oficial E.164 usada também na API (`^\+[1-9]\d{7,14}$`).
final RegExp e164PhoneRegex = RegExp(r'^\+[1-9]\d{7,14}$');

/// Remove máscara visual e devolve o telefone no formato E.164 (`+5511999998888`)
/// ou string vazia quando não houver dígitos.
String normalizePhoneToE164(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return '';
  final capped = digits.length > 15 ? digits.substring(0, 15) : digits;
  return '+$capped';
}

/// Formata um número (E.164 ou dígitos crus) com máscara legível por DDI.
///
/// Exemplos:
/// - `+5511999998888` -> `+55 (11) 99999-8888`
/// - `+551133334444`  -> `+55 (11) 3333-4444`
/// - `+525512345678`  -> `+52 (55) 1234-5678`
/// - `+15551234567`   -> `+1 (555) 123-4567`
/// - Outros DDIs      -> `+34 612 345 678`
String formatPhoneForDisplay(String? input) {
  if (input == null || input.trim().isEmpty) return '';
  final digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return '';
  final d = digits.length > 15 ? digits.substring(0, 15) : digits;

  // Brasil (+55)
  if (d.startsWith('55') && d.length > 2) {
    final rest = d.substring(2);
    if (rest.length <= 2) {
      return '+55 ($rest';
    }
    final ddd = rest.substring(0, 2);
    final local = rest.substring(2);
    if (local.length <= 4) {
      return '+55 ($ddd) $local';
    }
    if (local.length <= 8) {
      return '+55 ($ddd) ${local.substring(0, 4)}-${local.substring(4)}';
    }
    final split = local.length == 9 ? 5 : 5;
    final prefix = local.substring(0, split);
    final suffix = local.substring(split);
    return '+55 ($ddd) $prefix-$suffix';
  }

  // México (+52)
  if (d.startsWith('52') && d.length > 2) {
    final rest = d.substring(2);
    if (rest.length <= 2) {
      return '+52 ($rest';
    }
    final area = rest.substring(0, 2);
    final local = rest.substring(2);
    if (local.length <= 4) {
      return '+52 ($area) $local';
    }
    return '+52 ($area) ${local.substring(0, 4)}-${local.substring(4)}';
  }

  // EUA / Canadá (+1)
  if (d.startsWith('1') && d.length > 1) {
    final rest = d.substring(1);
    if (rest.length <= 3) {
      return '+1 ($rest';
    }
    final area = rest.substring(0, 3);
    final local = rest.substring(3);
    if (local.length <= 3) {
      return '+1 ($area) $local';
    }
    return '+1 ($area) ${local.substring(0, 3)}-${local.substring(3)}';
  }

  // Demais DDIs: +XX XXX XXX XXXX
  if (d.length <= 2) {
    return '+$d';
  }
  final cc = d.substring(0, 2);
  final rest = d.substring(2);
  final buffer = StringBuffer('+$cc');
  for (var i = 0; i < rest.length; i += 3) {
    final end = (i + 3).clamp(0, rest.length);
    buffer.write(' ${rest.substring(i, end)}');
  }
  return buffer.toString();
}

/// Formatter de entrada para telefone internacional E.164 com máscara automática.
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = formatPhoneForDisplay(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
