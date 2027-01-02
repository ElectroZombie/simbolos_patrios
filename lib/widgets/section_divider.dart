import 'package:flutter/material.dart';

/// Quiet divider between chapter sections: a line, the lone star, a line.
Widget sectionDivider(ColorScheme colors) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      Expanded(
          child: Divider(color: colors.primaryFixed, thickness: 1, indent: 10)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Icon(Icons.star_rounded, size: 12, color: colors.primaryFixed),
      ),
      Expanded(
          child:
              Divider(color: colors.primaryFixed, thickness: 1, endIndent: 10)),
    ]),
  );
}
