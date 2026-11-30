import 'package:material_ui/material_ui.dart';

const _primary = Color(0xFF7C3AED);
const _pressed = Color(0xFF6D28D9);
const _container = Color(0xFFEDE9FE);
const _onContainer = Color(0xFF4C1D95);
const _background = Color(0xFFFAF8FC);
const _foreground = Color(0xFF211932);
const _muted = Color(0xFFF1EBF7);
const _mutedForeground = Color(0xFF62596D);
const _border = Color(0xFFE6DFEB);
const _inkViolet = Color(0xFF38206A);

final _scheme = ColorScheme.fromSeed(seedColor: _primary).copyWith(
  primary: _primary,
  onPrimary: Colors.white,
  primaryContainer: _container,
  onPrimaryContainer: _onContainer,
  secondaryContainer: _container,
  onSecondaryContainer: _onContainer,
  surface: Colors.white,
  onSurface: _foreground,
  surfaceContainerHighest: _muted,
  onSurfaceVariant: _mutedForeground,
  outline: _mutedForeground,
  outlineVariant: _border,
  error: const Color(0xFFDC2626),
  onError: Colors.white,
);

const _radius = BorderRadius.all(Radius.circular(12));
const _shape = RoundedRectangleBorder(borderRadius: _radius);
const _fieldBorder = OutlineInputBorder(borderRadius: _radius);

final appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: _scheme,
  scaffoldBackgroundColor: _background,
  textTheme: const TextTheme(
    headlineSmall: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -.55),
    titleLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -.3),
    titleMedium: TextStyle(fontWeight: FontWeight.w600),
    labelLarge: TextStyle(fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontSize: 13),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: _background,
    foregroundColor: _foreground,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: _foreground,
      fontWeight: FontWeight.w700,
      fontSize: 21,
      letterSpacing: -.45,
    ),
  ),
  navigationBarTheme: const NavigationBarThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    indicatorColor: _container,
    elevation: 0,
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(elevation: 0),
  filledButtonTheme: FilledButtonThemeData(
    style: ButtonStyle(
      shape: const WidgetStatePropertyAll(_shape),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? null
            : states.contains(WidgetState.pressed)
            ? _pressed
            : _inkViolet,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(shape: _shape),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(shape: _shape, minimumSize: const Size(48, 48)),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: _fieldBorder,
    enabledBorder: OutlineInputBorder(
      borderRadius: _radius,
      borderSide: BorderSide(color: _mutedForeground),
    ),
  ),
  cardTheme: const CardThemeData(
    color: Colors.white,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: _radius,
      side: BorderSide(color: _border),
    ),
  ),
  listTileTheme: const ListTileThemeData(shape: _shape),
  chipTheme: const ChipThemeData(
    shape: _shape,
    side: BorderSide(color: _border),
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: Colors.white,
    shape: _shape,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
  ),
  snackBarTheme: const SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: _shape,
  ),
  dividerTheme: const DividerThemeData(color: _border),
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(foregroundColor: _foreground),
  ),
);
