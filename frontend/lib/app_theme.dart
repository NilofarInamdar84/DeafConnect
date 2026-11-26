
import 'package:flutter/material.dart';

abstract final class AppPalette {
  // Primary DeafConnect colour palette
  static const deepPurple = Color(0xFF642D72);
  static const raspberry = Color(0xFF982E72);
  static const rosePink = Color(0xFFC64D79);

  // Background and surface colours
  static const background = Color(0xFFFFF8FB);
  static const surface = Color(0xFFFFFFFF);
  static const palePink = Color(0xFFF9E8F0);
  static const paleRose = Color(0xFFFCEFF4);

  // Text and borders
  static const ink = Color(0xFF34202E);
  static const muted = Color(0xFF806B79);
  static const outline = Color(0xFFEBD6E1);

  // Emergency colour
  static const emergency = Color(0xFFC64D79);
}

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Roboto',

        colorScheme: const ColorScheme.light(
          primary: AppPalette.raspberry,
          onPrimary: Colors.white,
          primaryContainer: AppPalette.palePink,
          onPrimaryContainer: AppPalette.deepPurple,
          secondary: AppPalette.rosePink,
          onSecondary: Colors.white,
          secondaryContainer: AppPalette.paleRose,
          onSecondaryContainer: AppPalette.raspberry,
          surface: AppPalette.surface,
          onSurface: AppPalette.ink,
          error: Color(0xFFB3261E),
          onError: Colors.white,
          outline: AppPalette.outline,
          brightness: Brightness.light,
        ),

        scaffoldBackgroundColor: AppPalette.background,

        // App bar
        appBarTheme: const AppBarTheme(
          backgroundColor: AppPalette.surface,
          foregroundColor: AppPalette.raspberry,
          toolbarHeight: 76,
          titleSpacing: 20,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: AppPalette.deepPurple,
            fontSize: 21,
            fontWeight: FontWeight.w700,
          ),
          iconTheme: IconThemeData(
            color: AppPalette.raspberry,
            size: 24,
          ),
        ),

        // Cards
        cardTheme: CardThemeData(
          color: AppPalette.surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(
              color: AppPalette.outline,
              width: 0.7,
            ),
          ),
        ),

        // Text styles
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            color: AppPalette.deepPurple,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
          headlineMedium: TextStyle(
            color: AppPalette.deepPurple,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
          titleLarge: TextStyle(
            color: AppPalette.deepPurple,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: TextStyle(
            color: AppPalette.raspberry,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            color: AppPalette.ink,
            fontSize: 16,
          ),
          bodyMedium: TextStyle(
            color: AppPalette.muted,
            fontSize: 14,
          ),
          bodySmall: TextStyle(
            color: AppPalette.muted,
            fontSize: 12,
          ),
        ),

        // Input fields
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppPalette.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          hintStyle: const TextStyle(
            color: AppPalette.muted,
            fontSize: 14,
          ),
          labelStyle: const TextStyle(
            color: AppPalette.muted,
          ),
          floatingLabelStyle: const TextStyle(
            color: AppPalette.raspberry,
            fontWeight: FontWeight.w600,
          ),
          prefixIconColor: AppPalette.raspberry,
          suffixIconColor: AppPalette.rosePink,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppPalette.outline,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppPalette.outline,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppPalette.raspberry,
              width: 1.6,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFB3261E),
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFB3261E),
              width: 1.5,
            ),
          ),
        ),

        // Elevated buttons
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppPalette.raspberry,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppPalette.outline,
            disabledForegroundColor: AppPalette.muted,
            elevation: 0,
            minimumSize: const Size(48, 50),
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 14,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Outlined buttons
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppPalette.raspberry,
            side: const BorderSide(
              color: AppPalette.raspberry,
            ),
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),

        // Text buttons
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppPalette.raspberry,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        // Floating action buttons
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppPalette.raspberry,
          foregroundColor: Colors.white,
          elevation: 3,
        ),

        // Navigation bar
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppPalette.surface,
          indicatorColor: AppPalette.palePink,
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return const IconThemeData(
                  color: AppPalette.raspberry,
                  size: 25,
                );
              }

              return const IconThemeData(
                color: AppPalette.muted,
                size: 23,
              );
            },
          ),
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(
                  color: AppPalette.raspberry,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                );
              }

              return const TextStyle(
                color: AppPalette.muted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              );
            },
          ),
        ),

        // Dividers
        dividerTheme: const DividerThemeData(
          color: AppPalette.outline,
          thickness: 0.8,
          space: 1,
        ),

        // Progress indicators
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppPalette.raspberry,
          linearTrackColor: AppPalette.palePink,
          circularTrackColor: AppPalette.palePink,
        ),

        // Checkboxes
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return AppPalette.raspberry;
              }

              return Colors.transparent;
            },
          ),
          checkColor: const WidgetStatePropertyAll(Colors.white),
          side: const BorderSide(
            color: AppPalette.rosePink,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
        ),

        // Switches
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }

              return AppPalette.muted;
            },
          ),
          trackColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return AppPalette.raspberry;
              }

              return AppPalette.outline;
            },
          ),
        ),

        // Snackbar
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppPalette.deepPurple,
          contentTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),

        // Dialogs
        dialogTheme: DialogThemeData(
          backgroundColor: AppPalette.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          titleTextStyle: const TextStyle(
            color: AppPalette.deepPurple,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),

        // Ripple and selection effects
        splashColor: AppPalette.rosePink.withValues(alpha: 0.08),
        highlightColor: AppPalette.rosePink.withValues(alpha: 0.05),
        visualDensity: VisualDensity.standard,
      );
}
