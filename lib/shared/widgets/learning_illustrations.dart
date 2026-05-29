import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class NotebookHero extends StatelessWidget {
  final double width;
  final double height;
  final bool compact;

  const NotebookHero({
    super.key,
    this.width = 260,
    this.height = 210,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _NotebookHeroPainter(compact: compact),
      ),
    );
  }
}

class DeckCoverArt extends StatelessWidget {
  final Color color;
  final String icon;
  final double progress;

  const DeckCoverArt({
    super.key,
    required this.color,
    required this.icon,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DeckCoverPainter(
        color: color,
        icon: icon,
        progress: progress.clamp(0, 1),
      ),
      child: const SizedBox.expand(),
    );
  }
}

class PracticeModeArt extends StatelessWidget {
  final String icon;
  final Color color;

  const PracticeModeArt({
    super.key,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 92,
      child: CustomPaint(
        painter: _PracticeModePainter(color: color),
        child: Center(
          child: Text(icon, style: const TextStyle(fontSize: 34)),
        ),
      ),
    );
  }
}

class EmptyNotebookArt extends StatelessWidget {
  const EmptyNotebookArt({super.key});

  @override
  Widget build(BuildContext context) {
    return const NotebookHero(width: 240, height: 180, compact: true);
  }
}

class _NotebookHeroPainter extends CustomPainter {
  final bool compact;
  const _NotebookHeroPainter({required this.compact});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    final center = Offset(size.width / 2, size.height / 2);

    paint.color = AppColors.primary.withOpacity(0.08);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(0, compact ? 8 : -4),
        width: size.width * 0.82,
        height: size.height * 0.68,
      ),
      paint,
    );

    _drawSpark(canvas, Offset(size.width * 0.14, size.height * 0.16),
        AppColors.primary.withOpacity(0.55), compact ? 5 : 7);
    _drawSpark(canvas, Offset(size.width * 0.78, size.height * 0.18),
        AppColors.warning.withOpacity(0.55), compact ? 4 : 6);
    if (!compact) {
      _drawSpark(canvas, Offset(size.width * 0.23, size.height * 0.33),
          AppColors.success.withOpacity(0.5), 5);
    }

    final bookRect = Rect.fromLTWH(
      size.width * 0.16,
      size.height * 0.25,
      size.width * 0.68,
      size.height * 0.52,
    );

    canvas.save();
    canvas.translate(bookRect.center.dx, bookRect.center.dy);
    canvas.rotate(-0.035);
    canvas.translate(-bookRect.center.dx, -bookRect.center.dy);

    paint.color = Colors.black.withOpacity(0.12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          bookRect.translate(0, 8), const Radius.circular(18)),
      paint,
    );

    paint.color = const Color(0xFFFFF8E8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bookRect, const Radius.circular(18)),
      paint,
    );
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFFE7D9BD);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bookRect, const Radius.circular(18)),
      paint,
    );
    paint.style = PaintingStyle.fill;

    final splitX = bookRect.center.dx;
    paint.color = const Color(0xFFD9C9AA);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(splitX, bookRect.center.dy),
          width: 4,
          height: bookRect.height * 0.94,
        ),
        const Radius.circular(2),
      ),
      paint,
    );

    for (var side = 0; side < 2; side++) {
      final left = side == 0 ? bookRect.left + 16 : splitX + 16;
      final right = side == 0 ? splitX - 16 : bookRect.right - 16;
      for (var i = 0; i < 6; i++) {
        final y = bookRect.top + 22 + i * (bookRect.height - 48) / 5;
        paint.color = const Color(0xFFD9C9AA).withOpacity(0.65);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, y, right - left, 1.2),
            const Radius.circular(1),
          ),
          paint,
        );
      }
    }

    if (!compact) {
      _drawHandText(canvas, bookRect, 'Hallo', 0);
      _drawHandText(canvas, bookRect, 'Danke', 1);
    }

    canvas.restore();

    final pencil = Rect.fromLTWH(
      size.width * 0.36,
      size.height * 0.78,
      size.width * 0.34,
      compact ? 7 : 9,
    );
    canvas.save();
    canvas.translate(pencil.center.dx, pencil.center.dy);
    canvas.rotate(-0.2);
    canvas.translate(-pencil.center.dx, -pencil.center.dy);
    paint.color = const Color(0xFF1F2937);
    canvas.drawRRect(
      RRect.fromRectAndRadius(pencil, const Radius.circular(999)),
      paint,
    );
    paint.color = AppColors.warning;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
            pencil.left, pencil.top, pencil.width * 0.18, pencil.height),
        const Radius.circular(999),
      ),
      paint,
    );
    canvas.restore();
  }

  void _drawSpark(Canvas canvas, Offset center, Color color, double radius) {
    final paint = Paint()
      ..isAntiAlias = true
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawLine(
        center.translate(-radius, 0), center.translate(radius, 0), paint);
    canvas.drawLine(
        center.translate(0, -radius), center.translate(0, radius), paint);
  }

  void _drawHandText(Canvas canvas, Rect bookRect, String text, int side) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontSize: 21,
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final x = side == 0 ? bookRect.left + 28 : bookRect.center.dx + 26;
    final y = bookRect.top + (side == 0 ? 40 : 50);
    painter.paint(canvas, Offset(x, y));
  }

  @override
  bool shouldRepaint(covariant _NotebookHeroPainter oldDelegate) {
    return oldDelegate.compact != compact;
  }
}

class _DeckCoverPainter extends CustomPainter {
  final Color color;
  final String icon;
  final double progress;

  const _DeckCoverPainter({
    required this.color,
    required this.icon,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    final rect = Offset.zero & size;

    paint.color = Colors.black.withOpacity(0.14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          rect.deflate(3).translate(0, 5), const Radius.circular(18)),
      paint,
    );

    final coverRect = rect.deflate(4);
    final gradient = LinearGradient(
      colors: [color.withOpacity(0.78), color],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    paint.shader = gradient.createShader(coverRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(coverRect, const Radius.circular(18)),
      paint,
    );
    paint.shader = null;

    paint.color = Colors.white.withOpacity(0.13);
    canvas.drawCircle(
        Offset(size.width * 0.78, size.height * 0.2), size.width * 0.34, paint);

    paint.color = const Color(0xFF1F2937).withOpacity(0.28);
    for (var i = 0; i < 8; i++) {
      final y = 16.0 + i * (size.height - 32) / 7;
      canvas.drawCircle(Offset(7, y), 2.3, paint);
    }

    final labelRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.48),
      width: size.width * 0.68,
      height: size.height * 0.28,
    );
    paint.color = Colors.white.withOpacity(0.94);
    canvas.drawRRect(
      RRect.fromRectAndRadius(labelRect, const Radius.circular(12)),
      paint,
    );

    final iconPainter = TextPainter(
      text: TextSpan(text: icon, style: const TextStyle(fontSize: 28)),
      textDirection: TextDirection.ltr,
    )..layout();
    iconPainter.paint(
      canvas,
      Offset(size.width - iconPainter.width - 16, 14),
    );

    final track = Rect.fromLTWH(
      size.width * 0.18,
      size.height * 0.78,
      size.width * 0.58,
      7,
    );
    paint.color = Colors.white.withOpacity(0.6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(track, const Radius.circular(999)),
      paint,
    );
    paint.color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
            track.left, track.top, track.width * progress, track.height),
        const Radius.circular(999),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _DeckCoverPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.icon != icon ||
        oldDelegate.progress != progress;
  }
}

class _PracticeModePainter extends CustomPainter {
  final Color color;
  const _PracticeModePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    final center = Offset(size.width / 2, size.height / 2);

    paint.color = color.withOpacity(0.1);
    canvas.drawCircle(center, size.width * 0.46, paint);

    paint.color = color.withOpacity(0.16);
    canvas.drawCircle(center.translate(size.width * 0.16, -size.height * 0.14),
        size.width * 0.24, paint);

    paint.color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: center,
            width: size.width * 0.7,
            height: size.height * 0.62),
        const Radius.circular(18),
      ),
      paint,
    );

    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = color.withOpacity(0.22);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: center,
            width: size.width * 0.7,
            height: size.height * 0.62),
        const Radius.circular(18),
      ),
      paint,
    );
    paint.style = PaintingStyle.fill;

    for (var i = 0; i < 3; i++) {
      final angle = -math.pi / 5 + i * math.pi / 5;
      final p1 = center.translate(math.cos(angle) * 42, math.sin(angle) * 42);
      _drawSpark(canvas, p1, color.withOpacity(0.44), 4);
    }
  }

  void _drawSpark(Canvas canvas, Offset center, Color color, double radius) {
    final paint = Paint()
      ..isAntiAlias = true
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawLine(
        center.translate(-radius, 0), center.translate(radius, 0), paint);
    canvas.drawLine(
        center.translate(0, -radius), center.translate(0, radius), paint);
  }

  @override
  bool shouldRepaint(covariant _PracticeModePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
