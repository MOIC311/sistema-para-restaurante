import 'package:flutter/material.dart';

class StockCountField extends StatefulWidget {
  const StockCountField({
    super.key,
    required this.itemId,
    required this.quantity,
    required this.unit,
    required this.allowDecimals,
    required this.onSave,
  });

  final String itemId;
  final double quantity;
  final String unit;
  final bool allowDecimals;
  final ValueChanged<double> onSave;

  @override
  State<StockCountField> createState() => _StockCountFieldState();
}

class _StockCountFieldState extends State<StockCountField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final quantity = double.tryParse(_controller.text.trim());
    if (quantity == null ||
        !quantity.isFinite ||
        quantity < 0 ||
        (!widget.allowDecimals && quantity.truncateToDouble() != quantity)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.allowDecimals
                ? 'Escribe una cantidad válida de ${widget.unit} (cero o más).'
                : 'Escribe un número entero de ${widget.unit} (cero o más).',
          ),
        ),
      );
      return;
    }

    if (quantity != widget.quantity) widget.onSave(quantity);
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: ValueKey('stock-count-input-${widget.itemId}'),
    controller: _controller,
    keyboardType: TextInputType.numberWithOptions(
      decimal: widget.allowDecimals,
    ),
    textInputAction: TextInputAction.done,
    textAlign: TextAlign.center,
    decoration: InputDecoration(
      labelText: 'Conteo (${widget.unit})',
      hintText: 'Nueva cantidad',
      isDense: true,
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        key: ValueKey('stock-count-save-${widget.itemId}'),
        tooltip: 'Guardar conteo',
        onPressed: _save,
        icon: const Icon(Icons.check),
      ),
    ),
    onSubmitted: (_) => _save(),
  );
}
