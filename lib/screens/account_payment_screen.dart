import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../models/restaurant_models.dart';
import '../shared/app_colors.dart';
import '../shared/app_sizer.dart';
import '../shared/app_text_styles.dart';
import 'account_payment/account_order_breakdown.dart';
import 'account_payment/mixed_payment_fields.dart';
import 'account_payment/payment_method_selector.dart';
import 'account_payment/payment_success_panel.dart';

/// Consolida todas las comandas de la mesa y registra cómo se recibió el pago.
class AccountPaymentScreen extends StatefulWidget {
  const AccountPaymentScreen({
    super.key,
    required this.controller,
    required this.table,
  });

  final RestaurantController controller;
  final RestaurantTable table;

  @override
  State<AccountPaymentScreen> createState() => _AccountPaymentScreenState();
}

class _AccountPaymentScreenState extends State<AccountPaymentScreen> {
  static const _splitMethods = [
    PaymentMethod.cash,
    PaymentMethod.card,
    PaymentMethod.transfer,
  ];

  PaymentMethod _selectedMethod = PaymentMethod.cash;
  final Map<PaymentMethod, String> _mixedAmounts = {
    PaymentMethod.cash: '',
    PaymentMethod.card: '',
    PaymentMethod.transfer: '',
  };
  bool _paymentComplete = false;
  bool _closedWithoutCharge = false;
  double _confirmedTotal = 0;
  List<PaymentAllocation> _confirmedAllocations = const [];

  double get _totalDue => widget.controller.amountDueForTable(widget.table.id);

  List<PaymentAllocation> get _mixedAllocations => _splitMethods
      .map(
        (method) => PaymentAllocation(
          method: method,
          amount: double.tryParse(_mixedAmounts[method] ?? '') ?? 0,
        ),
      )
      .where((allocation) => allocation.amount > 0)
      .toList();

  bool get _canConfirm {
    if (_totalDue <= 0) return true;
    if (_selectedMethod != PaymentMethod.mixed) return true;
    final allocations = _mixedAllocations;
    final paid = allocations.fold<double>(
      0,
      (sum, allocation) => sum + allocation.amount,
    );
    return allocations.length >= 2 && (paid - _totalDue).abs() < 0.01;
  }

  void _confirmPayment() {
    final totalDue = _totalDue;
    if (totalDue <= 0) {
      widget.controller.closeAccount(widget.table.id);
      setState(() {
        _closedWithoutCharge = true;
        _paymentComplete = true;
        _confirmedTotal = 0;
      });
      return;
    }

    final allocations = _selectedMethod == PaymentMethod.mixed
        ? _mixedAllocations
        : [PaymentAllocation(method: _selectedMethod, amount: totalDue)];
    widget.controller.registerPaymentAndCloseAccount(
      tableId: widget.table.id,
      allocations: allocations,
    );
    setState(() {
      _paymentComplete = true;
      _confirmedTotal = totalDue;
      _confirmedAllocations = allocations;
    });
  }

  void _returnToTables() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final tickets = widget.controller.ticketsForTable(widget.table.id);
    final totalDue = _totalDue;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Cobro · Mesa ${widget.table.id.toString().padLeft(2, '0')}',
        ),
      ),
      body: _paymentComplete
          ? PaymentSuccessPanel(
              table: widget.table,
              total: _confirmedTotal,
              allocations: _confirmedAllocations,
              closedWithoutCharge: _closedWithoutCharge,
              onReturnToTables: _returnToTables,
            )
          : ListView(
              padding: EdgeInsets.all(AppSizer.w(20).clamp(20, 32).toDouble()),
              children: [
                AccountOrderBreakdown(tickets: tickets, total: totalDue),
                SizedBox(height: AppSizer.h(20)),
                if (_totalDue <= 0)
                  Padding(
                    padding: EdgeInsets.only(top: AppSizer.h(12)),
                    child: Text(
                      'No hay saldo pendiente. Puedes liberar la mesa sin cobro.',
                      style: AppTextStyles.txtStyle14w401.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  )
                else ...[
                  Text('Método de pago', style: AppTextStyles.txtStyle20w600),
                  SizedBox(height: AppSizer.h(10)),
                  PaymentMethodSelector(
                    selectedMethod: _selectedMethod,
                    onSelected: (method) =>
                        setState(() => _selectedMethod = method),
                  ),
                ],
                if (_totalDue > 0 &&
                    _selectedMethod == PaymentMethod.mixed) ...[
                  SizedBox(height: AppSizer.h(12)),
                  MixedPaymentFields(
                    total: totalDue,
                    amounts: _mixedAmounts,
                    onChanged: (method, value) {
                      setState(() => _mixedAmounts[method] = value);
                    },
                  ),
                ],
              ],
            ),
      bottomNavigationBar: _paymentComplete
          ? null
          : SafeArea(
              minimum: EdgeInsets.all(AppSizer.w(16).clamp(16, 24).toDouble()),
              child: FilledButton.icon(
                key: const ValueKey('confirm-payment'),
                onPressed: _canConfirm ? _confirmPayment : null,
                icon: Icon(
                  _totalDue <= 0
                      ? Icons.table_restaurant_outlined
                      : Icons.verified_outlined,
                ),
                label: Text(
                  _totalDue <= 0
                      ? 'Liberar mesa sin cobro'
                      : 'Confirmar pago recibido',
                ),
              ),
            ),
    );
  }
}
