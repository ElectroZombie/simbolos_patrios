import 'package:flutter/material.dart';

/// Chapter illustration in a rounded card, pinch-zoomable.
Widget zoomableImage(String asset, ColorScheme colors) {
  return Card(
    margin: const EdgeInsets.symmetric(vertical: 8),
    elevation: 2,
    shadowColor: colors.tertiary,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    child: InteractiveViewer(
      maxScale: 4,
      child: Image.asset(asset,
          fit: BoxFit.fitWidth,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, error, stackTrace) => const SizedBox(
              height: 80, child: Center(child: Icon(Icons.broken_image)))),
    ),
  );
}
