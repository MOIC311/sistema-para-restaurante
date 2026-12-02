import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_colors.dart';

Color tableStatusColor(TableStatus status) => switch (status) {
  TableStatus.free => AppColors.success,
  TableStatus.occupied => AppColors.ink.withValues(alpha: 0.6),
  TableStatus.preparing => AppColors.warning,
  TableStatus.ready => AppColors.purple,
  TableStatus.billRequested => AppColors.danger,
};

IconData tableStatusIcon(TableStatus status) => switch (status) {
  TableStatus.free => Icons.check_circle_outline,
  TableStatus.occupied => Icons.event_seat_outlined,
  TableStatus.preparing => Icons.schedule,
  TableStatus.ready => Icons.restaurant,
  TableStatus.billRequested => Icons.priority_high,
};
