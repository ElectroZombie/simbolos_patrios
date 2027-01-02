import 'package:flutter/material.dart';

buttonStyle(ColorScheme colors) {
  return ButtonStyle(
      fixedSize: const WidgetStatePropertyAll(Size(120, 45)),
      backgroundColor: WidgetStatePropertyAll(colors.secondary),
      shadowColor: WidgetStatePropertyAll(colors.tertiary),
      overlayColor: WidgetStatePropertyAll(colors.onPrimaryFixedVariant),
      foregroundColor: WidgetStatePropertyAll(colors.onSecondary),
      textStyle: WidgetStatePropertyAll(TextStyle(
          fontSize: 12,
          color: colors.onSecondary,
          fontWeight: FontWeight.bold)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(color: colors.tertiary, width: 1.75))));
}

iconButtonStyle(ColorScheme colors) {
  return ButtonStyle(
      fixedSize: const WidgetStatePropertyAll(Size(55, 55)),
      backgroundColor: WidgetStatePropertyAll(colors.secondary),
      shadowColor: WidgetStatePropertyAll(colors.tertiary),
      overlayColor: WidgetStatePropertyAll(colors.onPrimaryFixedVariant),
      foregroundColor: WidgetStatePropertyAll(colors.onSecondary),
      textStyle: WidgetStatePropertyAll(TextStyle(
          fontSize: 14,
          color: colors.onSecondary,
          fontWeight: FontWeight.bold)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: colors.tertiary, width: 1.75))));
}

iconButtonEnabledStyle(ColorScheme colors, int enabled) {
  return ButtonStyle(
      fixedSize: const WidgetStatePropertyAll(Size(60, 60)),
      backgroundColor: WidgetStatePropertyAll((enabled == 0)
          ? Colors.greenAccent
          : (enabled == 1)
              ? Colors.redAccent
              : colors.primary),
      shadowColor: WidgetStatePropertyAll(colors.tertiary),
      overlayColor: WidgetStatePropertyAll(colors.onPrimaryFixedVariant),
      foregroundColor: WidgetStatePropertyAll(colors.onPrimary),
      textStyle: WidgetStatePropertyAll(TextStyle(
          fontSize: 14,
          color: colors.onSecondary,
          fontWeight: FontWeight.bold)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(color: colors.tertiary, width: 1.75))));
}

dialogButtonStyle(ColorScheme colors) {
  return ButtonStyle(
      fixedSize: const WidgetStatePropertyAll(Size(100, 30)),
      backgroundColor: WidgetStatePropertyAll(colors.secondary),
      shadowColor: WidgetStatePropertyAll(colors.tertiary),
      overlayColor: WidgetStatePropertyAll(colors.onPrimaryFixedVariant),
      foregroundColor: WidgetStatePropertyAll(colors.onSecondary),
      textStyle: WidgetStatePropertyAll(TextStyle(
          fontSize: 8, color: colors.onSecondary, fontWeight: FontWeight.bold)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(color: colors.tertiary, width: 1.75))));
}

/// Quiz answer buttons. state: 0 = untouched, 1 = correct, 2 = wrong picked,
/// 3 = dimmed (after answering).
quizOptionStyle(ColorScheme colors, int state) {
  final Color fill;
  final Color side;
  switch (state) {
    case 1:
      fill = const Color.fromARGB(255, 27, 94, 32);
      side = Colors.greenAccent;
      break;
    case 2:
      fill = const Color.fromARGB(255, 103, 26, 26);
      side = Colors.redAccent;
      break;
    case 3:
      fill = colors.secondary.withValues(alpha: 0.35);
      side = colors.tertiary;
      break;
    default:
      fill = colors.secondary;
      side = colors.tertiary;
  }
  return ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(fill),
      foregroundColor: WidgetStatePropertyAll(colors.onSecondary),
      overlayColor: WidgetStatePropertyAll(colors.onPrimaryFixedVariant),
      textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 13, height: 1.2)),
      padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: side, width: state == 0 ? 1.75 : 2.5))));
}
