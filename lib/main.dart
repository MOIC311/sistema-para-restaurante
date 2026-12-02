import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

import 'app.dart';
import 'shared/app_log.dart';

void main() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    logFailure(
      'Error en el framework de Flutter.',
      details.exception,
      details.stack ?? StackTrace.current,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logFailure('Error asíncrono no controlado.', error, stackTrace);
    return false;
  };
  runZonedGuarded(
    () => runApp(const RestaurantApp()),
    (error, stackTrace) => logFailure(
      'Error no controlado en la zona principal.',
      error,
      stackTrace,
    ),
  );
}
