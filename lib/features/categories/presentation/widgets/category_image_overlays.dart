import 'package:flutter/material.dart';

/// Gradient overlays on category images so white titles stay readable.
abstract final class CategoryImageOverlays {
  static const _colors = [
    Color(0x6B000000), // black ~42%
    Color(0x2E000000), // black ~18%
    Color(0x00000000),
  ];

  static const _stops = [0.0, 0.55, 1.0];

  static Widget top({double height = 72}) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _colors,
            stops: _stops,
          ),
        ),
        child: SizedBox(height: height),
      ),
    );
  }

  static Widget bottom({double height = 56}) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: _colors,
            stops: _stops,
          ),
        ),
        child: SizedBox(height: height),
      ),
    );
  }
}
