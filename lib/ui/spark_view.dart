import 'package:flutter/material.dart';

import '../logic/spark_engine.dart';
import '../theme/colors.dart';

class SparkView extends StatefulWidget {
  final SparkEngine engine;

  const SparkView({super.key, required this.engine});

  @override
  State<SparkView> createState() => _SparkViewState();
}

class _SparkViewState extends State<SparkView> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Initialize engine with screen size if needed
        if (widget.engine.screenSize == Size.zero) {
          widget.engine.init(Size(constraints.maxWidth, constraints.maxHeight));
        }

        return GestureDetector(
          onPanStart: (details) =>
              widget.engine.startAim(details.localPosition),
          onPanUpdate: (details) =>
              widget.engine.updateAim(details.localPosition),
          onPanEnd: (details) => widget.engine.endAim(details.localPosition),
          child: CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: _SparkPainter(engine: widget.engine),
          ),
        );
      },
    );
  }
}

class _SparkPainter extends CustomPainter {
  final SparkEngine engine;

  _SparkPainter({required this.engine}) : super(repaint: engine);

  @override
  void paint(Canvas canvas, Size size) {
    // Camera Follow Logic
    // Keep spark in middle-ish of screen vertically
    double cameraY = engine.sparkPos.dy - size.height * 0.6;

    canvas.save();
    canvas.translate(0, -cameraY);

    // 1. Draw Void
    Paint voidPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.0),
              LuminaColors.purple.withValues(alpha: 0.5),
              LuminaColors.purple,
            ],
            stops: const [0.0, 0.2, 1.0],
          ).createShader(
            Rect.fromLTWH(
              0,
              engine.voidHeight - 200,
              size.width,
              size.height + 400,
            ),
          );

    canvas.drawRect(
      Rect.fromLTWH(
        0,
        engine.voidHeight,
        size.width,
        size.height + 1000,
      ), // Draw way down
      voidPaint,
    );

    // Void Line
    canvas.drawLine(
      Offset(0, engine.voidHeight),
      Offset(size.width, engine.voidHeight),
      Paint()
        ..color = LuminaColors.purple
        ..strokeWidth = 2
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // 2. Draw Walls
    for (var wall in engine.walls) {
      // Optimization: Don't draw if off screen
      if (wall.rect.bottom < cameraY || wall.rect.top > cameraY + size.height) {
        continue;
      }

      Paint wallPaint = Paint()
        ..color = wall.color
        ..style = PaintingStyle.fill;

      // Glow
      canvas.drawRect(
        wall.rect,
        Paint()
          ..color = wall.color.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );

      canvas.drawRect(wall.rect, wallPaint);
      canvas.drawRect(
        wall.rect,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    // 3. Draw Hazards
    for (var hazard in engine.hazards) {
      if (hazard.rect.bottom < cameraY ||
          hazard.rect.top > cameraY + size.height) {
        continue;
      }

      // Red Glow
      canvas.drawRect(
        hazard.rect,
        Paint()
          ..color = Colors.red.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );

      // Fill
      canvas.drawRect(
        hazard.rect,
        Paint()
          ..color = Colors.red
          ..style = PaintingStyle.fill,
      );

      // Warning Stripes
      Paint stripePaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.3)
        ..strokeWidth = 2;
      for (double i = 0; i < hazard.rect.width + hazard.rect.height; i += 10) {
        canvas.drawLine(
          Offset(hazard.rect.left + i, hazard.rect.top),
          Offset(hazard.rect.left + i - 10, hazard.rect.bottom),
          stripePaint,
        );
      }
    }

    // 4. Draw Orbs
    for (var orb in engine.orbs) {
      if (orb.collected) continue;
      if (orb.position.dy > cameraY + size.height ||
          orb.position.dy < cameraY) {
        continue;
      }

      // Glow
      canvas.drawCircle(
        orb.position,
        orb.radius + 5,
        Paint()
          ..color = LuminaColors.cyan.withValues(alpha: 0.6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );

      // Core
      canvas.drawCircle(
        orb.position,
        orb.radius,
        Paint()..color = Colors.white,
      );

      // Ring
      canvas.drawCircle(
        orb.position,
        orb.radius + 2,
        Paint()
          ..color = LuminaColors.cyan
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // 5. Draw Spark
    Paint sparkPaint = Paint()
      ..color = Colors.white
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    canvas.drawCircle(engine.sparkPos, engine.sparkRadius + 2, sparkPaint);
    canvas.drawCircle(
      engine.sparkPos,
      engine.sparkRadius,
      Paint()..color = Colors.white,
    );

    // 4. Draw Trajectory (if aiming)
    if (engine.isAiming &&
        engine.aimStart != null &&
        engine.aimCurrent != null) {
      Offset delta = engine.aimStart! - engine.aimCurrent!;
      double dist = delta.distance;
      if (dist > 200) {
        delta = (delta / dist) * 200;
      }

      Offset launchVel = delta * SparkEngine.launchPower;

      // Simulate path
      Path path = Path();
      path.moveTo(engine.sparkPos.dx, engine.sparkPos.dy);

      Offset simPos = engine.sparkPos;
      Offset simVel = launchVel;
      double simDt = 0.016;

      for (int i = 0; i < 30; i++) {
        // Draw 30 frames ahead
        simVel += Offset(0, SparkEngine.gravity * simDt);
        simPos += simVel * simDt;
        path.lineTo(simPos.dx, simPos.dy);
      }

      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SparkPainter oldDelegate) {
    return true; // Always animate
  }
}
