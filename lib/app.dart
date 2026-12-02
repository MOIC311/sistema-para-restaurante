import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'controllers/restaurant_controller.dart';
import 'data/mock/restaurant_repository.dart';
import 'screens/restaurant_router.dart';
import 'screens/startup_error_screen.dart';
import 'shared/app_colors.dart';
import 'shared/app_fonts.dart';
import 'shared/app_log.dart';
import 'shared/app_sizer.dart';
import 'shared/app_text_styles.dart';

/// Configura el tema global y carga los datos de demostración iniciales.
class RestaurantApp extends StatefulWidget {
  const RestaurantApp({super.key});

  @override
  State<RestaurantApp> createState() => _RestaurantAppState();
}

class _RestaurantAppState extends State<RestaurantApp> {
  late final Future<RestaurantController> _controllerFuture = _loadController();
  RestaurantController? _controller;

  Future<RestaurantController> _loadController() async {
    try {
      final data = await RestaurantRepository().load();
      logInfo('Mocks locales cargados correctamente.');
      return RestaurantController(data);
    } catch (error, stackTrace) {
      logFailure('Falló la carga de los mocks iniciales.', error, stackTrace);
      rethrow;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) => MaterialApp(
        title: 'La Llave',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: AppFonts.raleway,
          textTheme: AppTextStyles.apply(ThemeData.light().textTheme),
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.orange,
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: AppColors.background,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.ink,
            elevation: 0,
            centerTitle: false,
          ),
          cardTheme: CardThemeData(
            color: AppColors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                AppSizer.w(18).clamp(12, 24).toDouble(),
              ),
              side: const BorderSide(color: AppColors.border),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                AppSizer.w(12).clamp(10, 16).toDouble(),
              ),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                AppSizer.w(12).clamp(10, 16).toDouble(),
              ),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        home: FutureBuilder<RestaurantController>(
          future: _controllerFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return StartupErrorScreen(message: snapshot.error.toString());
            }
            if (!snapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            _controller = snapshot.data;
            return RestaurantRouter(controller: snapshot.data!);
          },
        ),
      ),
    );
  }
}
