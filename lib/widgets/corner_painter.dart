import 'package:flutter/material.dart';

/// Draws four L-shaped corners (scan-frame guide) on a camera viewfinder.
///
/// Extracted to a shared file so it can be reused by both the standalone
/// [QrArScannerScreen] in [qr_ar_scanner_screen.dart] and the inline
/// [FullScreenScanner] in [main.dart] without duplication.
class CornerPainter extends CustomPainter {
  const CornerPainter({this.color = Colors.greenAccent, this.strokeWidth = 4});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    const double cl = 28; // corner line length

    // top-left
    canvas.drawLine(const Offset(0, 0), Offset(cl, 0), paint);
    canvas.drawLine(const Offset(0, 0), Offset(0, cl), paint);

    // top-right
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - cl, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, cl), paint);

    // bottom-left
    canvas.drawLine(Offset(0, size.height), Offset(cl, size.height), paint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - cl), paint);

    // bottom-right
    canvas.drawLine(Offset(size.width, size.height),
        Offset(size.width - cl, size.height), paint);
    canvas.drawLine(
        Offset(size.width, size.height),
        Offset(size.width, size.height - cl),
        paint);
  }

  @override
  bool shouldRepaint(covariant CornerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
