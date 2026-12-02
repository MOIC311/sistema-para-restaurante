import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';

enum HomeSection {
  dashboard,
  tables,
  orders,
  preparation,
  inventory,
  products,
  menu,
}

extension HomeSectionPresentation on HomeSection {
  IconData get icon => switch (this) {
    HomeSection.dashboard => Icons.dashboard_outlined,
    HomeSection.tables => Icons.table_bar_outlined,
    HomeSection.orders => Icons.receipt_long_outlined,
    HomeSection.preparation => Icons.receipt_long_outlined,
    HomeSection.inventory => Icons.inventory_2_outlined,
    HomeSection.products => Icons.local_drink_outlined,
    HomeSection.menu => Icons.menu_book_outlined,
  };

  String get label => switch (this) {
    HomeSection.dashboard => 'Panel',
    HomeSection.tables => 'Mesas',
    HomeSection.orders => 'Pedidos',
    HomeSection.preparation => 'Comandas',
    HomeSection.inventory => 'Inventario',
    HomeSection.products => 'Productos',
    HomeSection.menu => 'Carta',
  };
}

List<HomeSection> sectionsForRole(UserRole role) => switch (role) {
  UserRole.waiter => [HomeSection.tables, HomeSection.orders],
  UserRole.admin => [
    HomeSection.dashboard,
    HomeSection.tables,
    HomeSection.products,
    HomeSection.inventory,
    HomeSection.menu,
  ],
  UserRole.inventory => [
    HomeSection.products,
    HomeSection.inventory,
    HomeSection.tables,
  ],
  UserRole.chef ||
  UserRole.bartender => [HomeSection.preparation, HomeSection.tables],
};
