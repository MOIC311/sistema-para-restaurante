import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../models/restaurant_models.dart';
import 'dashboard_screen.dart';
import 'home/home_bottom_navigation.dart';
import 'home/home_navigation_rail.dart';
import 'home/home_section.dart';
import 'home/restaurant_home_app_bar.dart';
import 'inventory_screen.dart';
import 'menu_management_screen.dart';
import 'order_tracking_screen.dart';
import 'order_screen.dart';
import 'preparation_screen.dart';
import 'product_stock_screen.dart';
import 'sales_report_screen.dart';
import 'tables_screen.dart';

/// Dirige cada perfil a sus pantallas y mantiene la navegación principal.
class RestaurantHomeScreen extends StatefulWidget {
  const RestaurantHomeScreen({
    super.key,
    required this.controller,
    required this.role,
    required this.onSignOut,
  });

  final RestaurantController controller;
  final UserRole role;
  final VoidCallback onSignOut;

  @override
  State<RestaurantHomeScreen> createState() => _RestaurantHomeScreenState();
}

class _RestaurantHomeScreenState extends State<RestaurantHomeScreen> {
  late HomeSection _section = sectionsForRole(widget.role).first;

  List<HomeSection> get _sections => sectionsForRole(widget.role);

  Future<void> _openOrder(RestaurantTable table) async {
    widget.controller.openAccount(table.id);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            OrderScreen(restaurantController: widget.controller, table: table),
      ),
    );
  }

  Widget _page() => switch (_section) {
    HomeSection.dashboard => DashboardScreen(
      controller: widget.controller,
      onOpenProducts: () => setState(() => _section = HomeSection.products),
      onOpenReports: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SalesReportScreen(controller: widget.controller),
          ),
        );
      },
    ),
    HomeSection.tables => TablesScreen(
      controller: widget.controller,
      canEditOrders: widget.controller.canEditOrders,
      onSelectTable: _openOrder,
    ),
    HomeSection.orders => OrderTrackingScreen(controller: widget.controller),
    HomeSection.preparation => PreparationScreen(
      controller: widget.controller,
      area: widget.role == UserRole.chef
          ? PreparationArea.kitchen
          : PreparationArea.bar,
    ),
    HomeSection.inventory => InventoryScreen(controller: widget.controller),
    HomeSection.products => ProductStockScreen(controller: widget.controller),
    HomeSection.menu => MenuManagementScreen(controller: widget.controller),
  };

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      appBar: RestaurantHomeAppBar(
        role: widget.role,
        onSignOut: widget.onSignOut,
      ),
      body: Row(
        children: [
          if (wide)
            HomeNavigationRail(
              sections: _sections,
              selectedSection: _section,
              onSelected: (section) => setState(() => _section = section),
            ),
          if (wide) const VerticalDivider(width: 1),
          Expanded(
            child: AnimatedBuilder(
              animation: widget.controller,
              builder: (context, _) => _page(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide || _sections.length < 2
          ? null
          : HomeBottomNavigation(
              sections: _sections,
              selectedSection: _section,
              onSelected: (section) => setState(() => _section = section),
            ),
    );
  }
}
