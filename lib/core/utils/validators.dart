/// El costo es opcional. Acepta coma o punto como separador decimal.
/// La columna es `Decimal(10, 2)`: hasta 8 cifras enteras y 2 decimales.
String? validarCosto(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return null;
  if (texto.startsWith('-')) return 'El costo no puede ser negativo.';
  return RegExp(r'^\d{1,8}([.,]\d{1,2})?$').hasMatch(texto)
      ? null
      : 'Ingresa un número con máximo 2 decimales.';
}

/// "150,50" -> 150.5; vacío -> null. Úsalo después de [validarCosto].
double? leerCosto(String valor) {
  final texto = valor.trim().replaceAll(',', '.');
  return texto.isEmpty ? null : double.parse(texto);
}
