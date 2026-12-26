/// Utilidades de formato de fechas y montos en español (sin dependencias de red).
library;

const List<String> _months = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// «25 de diciembre de 2026».
String formatLongDate(DateTime date) {
  final local = date.toLocal();
  return '${local.day} de ${_months[local.month - 1]} de ${local.year}';
}

/// «25/12/2026».
String formatShortDate(DateTime date) {
  final local = date.toLocal();
  return '${_two(local.day)}/${_two(local.month)}/${local.year}';
}

/// Fecha ISO corta `yyyy-MM-dd` para guardar en SQLite.
String formatIsoDate(DateTime date) {
  final local = date.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-${_two(local.month)}-${_two(local.day)}';
}

/// Convierte `yyyy-MM-dd` o ISO-8601 a [DateTime]; devuelve `null` si falla.
DateTime? parseDate(String? value) {
  if (value == null || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

String _two(int value) => value.toString().padLeft(2, '0');

/// Símbolo de moneda: córdobas o dólares.
String currencySymbol(String code) => code == 'USD' ? r'US$' : r'C$';

/// Formatea un monto con separador de miles y dos decimales: `1,234.50`.
String formatAmount(double value) {
  final fixed = value.toStringAsFixed(2);
  final parts = fixed.split('.');
  final integer = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < integer.length; i++) {
    final remaining = integer.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write(',');
    buffer.write(integer[i]);
  }
  return '${buffer.toString()}.${parts[1]}';
}

/// `C$ 1,234.50` o `US$ 1,234.50`.
String formatMoney(double value, String currencyCode) {
  return '${currencySymbol(currencyCode)} ${formatAmount(value)}';
}
