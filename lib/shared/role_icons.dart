import 'package:flutter/material.dart';

import '../models/restaurant_models.dart';

IconData roleIcon(UserRole role) => switch (role) {
  UserRole.waiter => Icons.room_service_outlined,
  UserRole.admin => Icons.settings_outlined,
  UserRole.inventory => Icons.inventory_2_outlined,
  UserRole.chef => Icons.soup_kitchen_outlined,
  UserRole.bartender => Icons.local_bar_outlined,
};
