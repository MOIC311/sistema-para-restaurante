import 'package:sizer/sizer.dart';

/// Helpers de dimensiones de Figma usados por los widgets de pantalla.
///
/// Cambia el valor enviado a [h], [w] o [sp] en cada widget para ajustar alto,
/// ancho o texto; cambia aquí las referencias para modificar el lienzo base.
class AppSizer {
  AppSizer._();

  // Cambia la referencia de altura para redistribuir espacios verticales.
  static double h(double figmaHeight, {double? figmaFullHeight}) {
    return ((figmaHeight * 100) / (figmaFullHeight ?? 844)).h;
  }

  // Cambia la referencia de ancho para redistribuir contenedores e iconos.
  static double w(double figmaWidth, {double? figmaFullWidth}) {
    return ((figmaWidth * 100) / (figmaFullWidth ?? 390)).w;
  }

  // Mantiene el tamaño indicado y limita el aumento responsivo en pantallas amplias.
  // Cambia el valor usado en cada widget para ajustar su tamaño de texto.
  static double sp(double figmaSize, {double? figmaFullSize}) {
    final size = (figmaSize * 32) / (figmaFullSize ?? 32);
    return size.sp.clamp(size, size * 1.15).toDouble();
  }
}
