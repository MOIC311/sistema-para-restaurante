import 'package:flutter/material.dart';

import '../controllers/order_controller.dart';
import '../controllers/restaurant_controller.dart';
import '../models/restaurant_models.dart';
import '../shared/app_sizer.dart';
import 'account_payment_screen.dart';
import 'order/close_account_dialog.dart';
import 'order/edit_note_dialog.dart';
import 'order/order_catalog_pane.dart';
import 'order/order_category_selector.dart';
import 'order/order_product_grid.dart';
import 'order/order_summary_panel.dart';
import 'order/request_bill_dialog.dart';
import 'order/ticket_confirmation_dialog.dart';

/// Mantiene el borrador del pedido y compone el catálogo y su resumen.
class OrderScreen extends StatefulWidget {
  const OrderScreen({
    super.key,
    required this.restaurantController,
    required this.table,
  });

  final RestaurantController restaurantController;
  final RestaurantTable table;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  late final OrderController _controller = OrderController(
    tableId: widget.table.id,
    products: widget.restaurantController.products,
    categories: widget.restaurantController.categories,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 850;
    final compact = width < 600;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pedido · Mesa ${widget.table.id.toString().padLeft(2, '0')}',
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (compact)
            IconButton(
              tooltip: 'Solicitar cuenta',
              onPressed: _requestBill,
              icon: const Icon(Icons.receipt_long_outlined),
            )
          else
            TextButton.icon(
              onPressed: _requestBill,
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Solicitar cuenta'),
            ),
          SizedBox(width: AppSizer.w(8)),
        ],
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final orderItems = _controller.items;
          final summaryPanel = OrderSummaryPanel(
            items: orderItems,
            existingTickets: widget.restaurantController.ticketsForTable(
              widget.table.id,
            ),
            total: _controller.total,
            showCloseAccount:
                orderItems.isEmpty &&
                widget.restaurantController.isAccountOpen(widget.table),
            onDecrease: (item) => _controller.changeQuantity(item.product, -1),
            onIncrease: (item) => _controller.changeQuantity(item.product, 1),
            onEditNote: _editNote,
            onSend: _sendOrder,
            onCloseAccount: _closeAccount,
          );
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSizer.w(16).clamp(16, 24).toDouble(),
              AppSizer.h(8),
              AppSizer.w(16).clamp(16, 24).toDouble(),
              AppSizer.h(16),
            ),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: OrderCatalogPane(
                          categories: _controller.categories,
                          selectedCategoryId: _controller.selectedCategoryId,
                          onCategorySelected: _controller.selectCategory,
                          products: _controller.visibleProducts,
                          quantityFor: _controller.quantityFor,
                          onAdd: (product) =>
                              _controller.changeQuantity(product, 1),
                        ),
                      ),
                      SizedBox(width: AppSizer.w(16)),
                      SizedBox(
                        width: AppSizer.w(360).clamp(320, 420).toDouble(),
                        child: summaryPanel,
                      ),
                    ],
                  )
                : Column(
                    children: [
                      SizedBox(
                        height: AppSizer.h(52),
                        child: OrderCategorySelector(
                          categories: _controller.categories,
                          selectedCategoryId: _controller.selectedCategoryId,
                          onSelected: _controller.selectCategory,
                        ),
                      ),
                      SizedBox(height: AppSizer.h(12)),
                      Expanded(
                        child: OrderProductGrid(
                          products: _controller.visibleProducts,
                          compact: true,
                          quantityFor: _controller.quantityFor,
                          onAdd: (product) =>
                              _controller.changeQuantity(product, 1),
                        ),
                      ),
                      SizedBox(height: AppSizer.h(12)),
                      SizedBox(height: AppSizer.h(280), child: summaryPanel),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Future<void> _editNote(OrderDraftItem line) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => EditNoteDialog(
        initialNote: line.note,
        productName: line.product.name,
      ),
    );
    if (note != null) _controller.setNote(line.product, note);
  }

  Future<void> _sendOrder() async {
    final ticket = widget.restaurantController.sendOrder(
      tableId: widget.table.id,
      draftItems: _controller.items,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => TicketConfirmationDialog(ticket: ticket),
    );
    if (!mounted) return;
    if (confirmed == true) Navigator.pop(context);
  }

  Future<void> _requestBill() async {
    widget.restaurantController.requestBill(widget.table.id);
    await showDialog<void>(
      context: context,
      builder: (_) => const RequestBillDialog(),
    );
  }

  Future<void> _closeAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const CloseAccountDialog(),
    );
    if (confirmed != true || !mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => AccountPaymentScreen(
          controller: widget.restaurantController,
          table: widget.table,
        ),
      ),
    );
  }
}
