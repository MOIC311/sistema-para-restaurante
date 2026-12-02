String formatCurrency(num amount) => '\$${amount.toStringAsFixed(2)}';

String formatElapsed(DateTime dateTime) {
  final elapsed = DateTime.now().difference(dateTime);
  if (elapsed.inMinutes < 1) return 'Ahora';
  if (elapsed.inHours < 1) return 'Hace ${elapsed.inMinutes} min';
  return 'Hace ${elapsed.inHours} h ${elapsed.inMinutes % 60} min';
}
