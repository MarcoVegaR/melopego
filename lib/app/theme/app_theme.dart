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
const _error = Color(0xFFDC2626);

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
  error: _error,
  onError: Colors.white,
);

const _buttonRadius = BorderRadius.all(Radius.circular(14));
const _buttonShape = RoundedRectangleBorder(borderRadius: _buttonRadius);
const _fieldBorder = OutlineInputBorder(borderRadius: _buttonRadius);
const _cardShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(20)),
  side: BorderSide(color: _border),
);

final appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: _scheme,
  scaffoldBackgroundColor: _background,
  textTheme: const TextTheme(
    headlineMedium: TextStyle(
      color: _foreground,
      fontWeight: FontWeight.w700,
      fontSize: 28,
      letterSpacing: -0.7,
      height: 1.2,
    ),
    headlineSmall: TextStyle(
      color: _foreground,
      fontWeight: FontWeight.w700,
      fontSize: 23,
      letterSpacing: -0.5,
      height: 1.25,
    ),
    titleLarge: TextStyle(
      color: _foreground,
      fontWeight: FontWeight.w700,
      fontSize: 20,
      letterSpacing: -0.4,
    ),
    titleMedium: TextStyle(
      color: _foreground,
      fontWeight: FontWeight.w600,
      fontSize: 16,
      letterSpacing: -0.1,
    ),
    titleSmall: TextStyle(
      color: _foreground,
      fontWeight: FontWeight.w600,
      fontSize: 14,
    ),
    bodyLarge: TextStyle(color: _foreground, fontSize: 15.5, height: 1.45),
    bodyMedium: TextStyle(color: _foreground, fontSize: 14, height: 1.4),
    bodySmall: TextStyle(color: _foreground, fontSize: 12.5, height: 1.35),
    labelLarge: TextStyle(
      color: _foreground,
      fontWeight: FontWeight.w600,
      fontSize: 14.5,
      letterSpacing: 0,
    ),
    labelMedium: TextStyle(
      color: _foreground,
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
    ),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: _background,
    foregroundColor: _foreground,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    toolbarHeight: 64,
    titleSpacing: 16,
    titleTextStyle: TextStyle(
      color: _foreground,
      fontWeight: FontWeight.w700,
      fontSize: 21,
      letterSpacing: -0.45,
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    indicatorColor: _container,
    elevation: 0,
    height: 70,
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    indicatorShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        fontSize: 12,
        fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w700
            : FontWeight.w500,
        color: states.contains(WidgetState.selected)
            ? _inkViolet
            : _mutedForeground,
      ),
    ),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        size: 24,
        color: states.contains(WidgetState.selected)
            ? _inkViolet
            : _mutedForeground,
      ),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(elevation: 0),
  filledButtonTheme: FilledButtonThemeData(
    style: ButtonStyle(
      shape: const WidgetStatePropertyAll(_buttonShape),
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? null
            : states.contains(WidgetState.pressed)
            ? _pressed
            : _primary,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      shape: _buttonShape,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      foregroundColor: _inkViolet,
      backgroundColor: Colors.white,
      side: const BorderSide(color: _border),
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      shape: _buttonShape,
      minimumSize: const Size(48, 48),
      foregroundColor: _primary,
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    labelStyle: const TextStyle(color: _mutedForeground, fontSize: 15),
    floatingLabelStyle: const TextStyle(
      color: _primary,
      fontWeight: FontWeight.w600,
      fontSize: 13,
    ),
    hintStyle: TextStyle(
      color: _mutedForeground.withValues(alpha: 0.8),
      fontSize: 15,
    ),
    prefixIconColor: _mutedForeground,
    suffixIconColor: _mutedForeground,
    border: _fieldBorder.copyWith(borderSide: const BorderSide(color: _border)),
    enabledBorder: _fieldBorder.copyWith(
      borderSide: const BorderSide(color: _border),
    ),
    focusedBorder: _fieldBorder.copyWith(
      borderSide: const BorderSide(color: _primary, width: 1.6),
    ),
    errorBorder: _fieldBorder.copyWith(
      borderSide: const BorderSide(color: _error, width: 1.2),
    ),
    focusedErrorBorder: _fieldBorder.copyWith(
      borderSide: const BorderSide(color: _error, width: 1.6),
    ),
    disabledBorder: _fieldBorder.copyWith(
      borderSide: BorderSide(color: _border.withValues(alpha: 0.7)),
    ),
    helperStyle: const TextStyle(color: _mutedForeground, fontSize: 12.5),
    helperMaxLines: 3,
    errorMaxLines: 4,
  ),
  cardTheme: const CardThemeData(
    color: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    shape: _cardShape,
  ),
  listTileTheme: const ListTileThemeData(
    iconColor: _mutedForeground,
    textColor: _foreground,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: Colors.white,
    selectedColor: _container,
    disabledColor: _muted,
    side: const BorderSide(color: _border),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    labelStyle: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: _foreground,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 4),
    deleteIconColor: _mutedForeground,
    checkmarkColor: _primary,
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(24)),
    ),
    titleTextStyle: TextStyle(
      color: _foreground,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    contentTextStyle: TextStyle(
      color: _mutedForeground,
      fontSize: 15,
      height: 1.45,
    ),
    actionsPadding: EdgeInsets.fromLTRB(16, 0, 16, 12),
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: Colors.white,
    modalBackgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    modalElevation: 2,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    dragHandleColor: _mutedForeground.withValues(alpha: 0.35),
    dragHandleSize: const Size(40, 4),
  ),
  snackBarTheme: const SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: _foreground,
    contentTextStyle: TextStyle(color: Colors.white, fontSize: 14),
    shape: _buttonShape,
  ),
  dividerTheme: const DividerThemeData(color: _border, thickness: 1, space: 1),
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(
      foregroundColor: _foreground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  popupMenuTheme: const PopupMenuThemeData(
    color: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      side: BorderSide(color: _border),
    ),
    textStyle: TextStyle(color: _foreground, fontSize: 15),
  ),
  segmentedButtonTheme: SegmentedButtonThemeData(
    style: ButtonStyle(
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
      side: const WidgetStatePropertyAll(BorderSide(color: _border)),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? _container : Colors.white,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? _onContainer : _foreground,
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(color: _primary),
);
