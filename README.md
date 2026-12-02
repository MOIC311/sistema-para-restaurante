# La Llave

Prototipo Flutter de operación para el restaurante La Llave. La aplicación usa
datos JSON locales; no requiere backend, impresoras ni una base de datos.

## Ejecutar

```powershell
flutter pub get
flutter run
```

## Flujo disponible

- Seleccionar un perfil de operación: mesero, administrador, inventario, chef o
  bartender.
- Consultar las 16 mesas y sus estados.
- Abrir una cuenta, construir un pedido con cantidades y notas, y enviarlo como
  comanda.
- Separar automáticamente los productos entre cocina y barra.
- Actualizar el estado de cada producto en las pantallas de preparación.
- Consultar las ventas cobradas del día, sus métodos de pago y un comparativo de
  productos vendidos contra porciones restantes estimadas por receta.
- Consultar faltantes y ajustar existencias de bebidas por categoría. Cada
  bebida inventariada registra botellas de 750 o 950 ml y conserva el volumen
  de la botella abierta.
- Al cerrar una cuenta, revisar el desglose acumulado de todas las comandas de
  la mesa, elegir efectivo, tarjeta, transferencia o pago mixto, y liberar la
  mesa después de confirmar el pago recibido.
- Administrar la carta de La Llave como administrador: agregar, modificar,
  eliminar y cambiar precios. Al registrar ingredientes por porción en gramos
  o mililitros, las existencias se descuentan al enviar la comanda. Para
  bebidas, captura 29.57 ml por onza o 59.15 ml por dos onzas según el tamaño.
- Consultar los pedidos abiertos como mesero y marcar cada producto listo como
  entregado.
- Cerrar la cuenta para liberar una mesa.

Los pedidos, pagos, cambios de carta y ajustes de existencias viven en memoria
y se reinician al volver a iniciar la app. Los inventarios de prueba comienzan
vacíos porque la carta no especifica existencias ni mínimos; registra las
cantidades reales desde los módulos de inventario. El consumo configurado en
las recetas se descuenta al enviar una comanda. Los productos que aún no tienen
receta no generan una estimación de porciones restantes. El pago es una
confirmación manual de recepción; no se conecta a terminales ni a servicios
bancarios. Las ventas y los cambios de inventario se mantienen en memoria y se
reinician al volver a iniciar la app.
Los errores del framework, asíncronos y de inicio se registran con
`dart:developer` en la consola de Flutter, junto con su stack trace. Las
acciones principales (perfil, apertura de cuenta, envío y avance de comandas)
también generan registros bajo el nombre `restaurant_app`.

## Organización

- `lib/screens/`: presentación y eventos de interfaz.
- `lib/screens/<pantalla>/`: widgets de presentación separados por pantalla;
  cada widget reutilizable vive en su propio archivo y `*_screen.dart`
  compone la vista y conserva las acciones/estado del flujo.
- `lib/controllers/`: estado y reglas del flujo.
- `lib/models/`: modelos de roles, mesas, productos, pedidos y comandas.
- `lib/shared/app_sizer.dart`: medidas responsivas según el lienzo de Figma.
- `lib/shared/app_colors.dart`, `lib/shared/app_fonts.dart` y
  `lib/shared/app_text_styles.dart`: colores, familias tipográficas y estilos
  con tamaños compartidos. Los títulos usan Montserrat y el texto general
  Raleway.
- Los comentarios junto a `AppSizer.h`, `AppSizer.w` y `AppSizer.sp`, así como
  en los widgets visuales, indican dónde ajustar espacios, contenedores, iconos
  y tipografía. `AppSizer.sp(16)` parte de `16.sp` y limita el aumento
  responsivo a 115%; aumenta ese valor para hacer más grande un texto. Los
  tamaños generales se ajustan en `AppTextStyles`.
- `lib/data/mock/`: lectura de archivos JSON incluidos en `assets/mock/`.
- `assets/mock/`: roles, mesas, categorías, productos e inventario de ejemplo.
- `assets/mock/products.json` y `assets/mock/categories.json` contienen el
  catálogo inicial basado en la carta; `RestaurantRepository` los convierte
  en listas que mantiene `RestaurantController`.
- `MenuManagementScreen` agrupa esa lista por categoría. Al agregar o eliminar,
  actualiza la lista del controlador; `OrderController` filtra la misma lista
  para construir las tarjetas del catálogo de pedidos.
- `assets/images/` y `assets/fonts/`: imágenes y fuentes de la marca; registra
  los archivos en `pubspec.yaml` antes de utilizarlos.

Para validar el proyecto:

```powershell
flutter analyze
flutter test
```
