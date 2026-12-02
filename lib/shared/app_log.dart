import 'dart:developer' as developer;

const _logName = 'restaurant_app';

void logInfo(String message) {
  developer.log(message, name: _logName, level: 800);
}

void logWarning(String message) {
  developer.log(message, name: _logName, level: 900);
}

void logFailure(String message, Object error, StackTrace stackTrace) {
  developer.log(
    message,
    name: _logName,
    level: 1000,
    error: error,
    stackTrace: stackTrace,
  );
}
