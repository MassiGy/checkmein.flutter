import 'dart:math' as math; 
import 'package:flutter/material.dart';

/// Main overlay widget that displays the scanner frame.
/// Refactored to support Landscape mode and Desktop window resizing.
class ScannerOverlay extends StatelessWidget {
  const ScannerOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {

        final double shortestSide = math.min(constraints.maxWidth, constraints.maxHeight);
        
        final double size = math.min(shortestSide * 0.7, 300.0);

        final left = (constraints.maxWidth - size) / 2;
        final top = (constraints.maxHeight - size) / 2;

        return Stack(
          children: [
            /// Dark overlay with a transparent cut-out for scanning
            CustomPaint(
              size: Size(constraints.maxWidth, constraints.maxHeight),
              painter: _ScannerMaskPainter(
                holeRect: Rect.fromLTWH(left, top, size, size),
              ),
            ),

            /// Corner-only borders around the scan area
            Positioned(
              left: left,
              top: top,
              width: size,
              height: size,
              child: CustomPaint(
                painter: _CornerBorderPainter(),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Painter for the dark overlay with transparent center
class _ScannerMaskPainter extends CustomPainter {
  final Rect holeRect;

  _ScannerMaskPainter({required this.holeRect});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.6); // semi-transparent overlay

    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height)) // full screen
      ..addRRect(
        RRect.fromRectAndRadius(
          holeRect, // center cut-out
          const Radius.circular(16),
        ),
      )
      ..fillType = PathFillType.evenOdd; // cut-out effect

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Painter for corner borders (scanner style)
class _CornerBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double cornerLength = size.width * 0.1; 
    const double strokeWidth = 4.0;

    final paint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    // Top-left corner
    canvas.drawLine(const Offset(0, 0), Offset(cornerLength, 0), paint);
    canvas.drawLine(const Offset(0, 0), Offset(0, cornerLength), paint);

    // Top-right corner
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - cornerLength, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, cornerLength), paint);

    // Bottom-left corner
    canvas.drawLine(Offset(0, size.height), Offset(cornerLength, size.height), paint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - cornerLength), paint);

    // Bottom-right corner
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width - cornerLength, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width, size.height - cornerLength), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}