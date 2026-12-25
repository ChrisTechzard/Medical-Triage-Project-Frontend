import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Original, simple healthcare illustrations (no third-party assets).
/// Designed to match My OD's calm teal/white clinical style.
class OnboardingIllustration extends StatelessWidget {
  final int index;
  const OnboardingIllustration({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.1,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC), // light blue-grey
          borderRadius: BorderRadius.circular(28),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: CustomPaint(
            painter: _ScenePainter(index),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  final int index;
  _ScenePainter(this.index);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bgCircle = Paint()..color = AppColors.primary.withValues(alpha: 0.05);
    canvas.drawCircle(Offset(w * 0.82, h * 0.2), w * 0.18, bgCircle);
    canvas.drawCircle(Offset(w * 0.16, h * 0.82), w * 0.16, bgCircle);

    switch (index) {
      case 0:
        _drawTelemedicine(canvas, size);
        break;
      case 1:
        _drawSymptomChecker(canvas, size);
        break;
      default:
        _drawPrescriptions(canvas, size);
    }
  }

  void _drawTelemedicine(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Phone outline (dark teal)
    final phone = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.52), width: w * 0.44, height: h * 0.68),
      const Radius.circular(28),
    );
    canvas.drawRRect(phone, Paint()..color = Colors.white);
    canvas.drawRRect(phone, Paint()..color = AppColors.primary..style = PaintingStyle.stroke..strokeWidth = 3);
    // screen area
    final screen = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.52), width: w * 0.36, height: h * 0.56),
      const Radius.circular(18),
    );
    canvas.drawRRect(screen, Paint()..color = const Color(0xFFF1FAFA));
    // healthcare professional (head + white coat)
    // head
    canvas.drawCircle(Offset(w * 0.5, h * 0.40), w * 0.07, Paint()..color = const Color(0xFFE8C7AE));
    // hair
    final hair = Path()
      ..moveTo(w * 0.43, h * 0.40)
      ..quadraticBezierTo(w * 0.43, h * 0.32, w * 0.5, h * 0.31)
      ..quadraticBezierTo(w * 0.57, h * 0.32, w * 0.57, h * 0.40)
      ..quadraticBezierTo(w * 0.55, h * 0.36, w * 0.5, h * 0.35)
      ..quadraticBezierTo(w * 0.45, h * 0.36, w * 0.43, h * 0.40);
    canvas.drawPath(hair, Paint()..color = const Color(0xFF3F3A3A));
    // white coat/body
    final coat = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.58), width: w * 0.24, height: h * 0.22),
      const Radius.circular(14),
    );
    canvas.drawRRect(coat, Paint()..color = Colors.white);
    canvas.drawRRect(coat, Paint()..color = const Color(0xFFD8E7E8)..style = PaintingStyle.stroke..strokeWidth = 1.5);
    // coat collar/teal accents
    canvas.drawLine(Offset(w * 0.5, h * 0.48), Offset(w * 0.5, h * 0.62), Paint()..color = const Color(0xFFD8E7E8)..strokeWidth = 1.5);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.5, h * 0.55), width: w * 0.06, height: h * 0.015), const Radius.circular(3)), Paint()..color = AppColors.primary.withValues(alpha: 0.7));
    // stethoscope hint
    final steth = Path()..moveTo(w*0.45,h*0.48)..quadraticBezierTo(w*0.45,h*0.57,w*0.5,h*0.59)..quadraticBezierTo(w*0.55,h*0.57,w*0.55,h*0.48);
    canvas.drawPath(steth, Paint()..color = AppColors.secondary..style=PaintingStyle.stroke..strokeWidth=2..strokeCap=StrokeCap.round);
    // small video/chat icons around
    _miniCircleIcon(canvas, Offset(w * 0.22, h * 0.30), w * 0.055, Icons.videocam_rounded, AppColors.primary);
    _miniCircleIcon(canvas, Offset(w * 0.78, h * 0.72), w * 0.055, Icons.chat_bubble_rounded, AppColors.secondary);
    // decorative cross
    _cross(canvas, Offset(w * 0.78, h * 0.28), w * 0.035, AppColors.primary.withValues(alpha: 0.25));
  }

  void _drawSymptomChecker(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // woman figure
    canvas.drawCircle(Offset(w * 0.40, h * 0.34), w * 0.085, Paint()..color = const Color(0xFFE3C3A8)); // head
    // dark hair
    final hair = Path()
      ..moveTo(w * 0.315, h * 0.35)
      ..quadraticBezierTo(w * 0.30, h * 0.25, w * 0.40, h * 0.23)
      ..quadraticBezierTo(w * 0.50, h * 0.25, w * 0.485, h * 0.36)
      ..quadraticBezierTo(w * 0.47, h * 0.30, w * 0.40, h * 0.29)
      ..quadraticBezierTo(w * 0.33, h * 0.30, w * 0.315, h * 0.35);
    canvas.drawPath(hair, Paint()..color = const Color(0xFF2F2A2A));
    // body/outfit (muted green/teal)
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.40, h * 0.56), width: w * 0.22, height: h * 0.28),
      const Radius.circular(18),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFF6FA8A1));
    // phone in hand
    final phone = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.62, h * 0.52), width: w * 0.20, height: h * 0.34),
      const Radius.circular(14),
    );
    canvas.drawRRect(phone, Paint()..color = Colors.white);
    canvas.drawRRect(phone, Paint()..color = AppColors.primary..style = PaintingStyle.stroke..strokeWidth = 2.2);
    // heartbeat/ECG on device
    final ecg = Path()
      ..moveTo(w * 0.55, h * 0.52)
      ..lineTo(w * 0.58, h * 0.52)
      ..lineTo(w * 0.60, h * 0.46)
      ..lineTo(w * 0.63, h * 0.58)
      ..lineTo(w * 0.65, h * 0.52)
      ..lineTo(w * 0.69, h * 0.52);
    canvas.drawPath(ecg, Paint()..color = AppColors.primary..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    // small checklist card
    final card = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.68, h * 0.24, w * 0.18, h * 0.18), const Radius.circular(10));
    canvas.drawRRect(card, Paint()..color = Colors.white);
    canvas.drawRRect(card, Paint()..color = AppColors.border..style = PaintingStyle.stroke..strokeWidth = 1.2);
    for (var i = 0; i < 2; i++) {
      final y = h * 0.285 + i * h * 0.05;
      canvas.drawCircle(Offset(w * 0.715, y), w * 0.012, Paint()..color = AppColors.success);
      canvas.drawLine(Offset(w * 0.735, y), Offset(w * 0.825, y), Paint()..color = AppColors.border..strokeWidth = 2..strokeCap = StrokeCap.round);
    }
    // decorative teal shapes
    canvas.drawCircle(Offset(w * 0.22, h * 0.72), w * 0.03, Paint()..color = AppColors.primary.withValues(alpha: 0.15));
    canvas.drawCircle(Offset(w * 0.80, h * 0.78), w * 0.045, Paint()..color = const Color(0xFF6FA8A1).withValues(alpha: 0.18));
    _cross(canvas, Offset(w * 0.20, h * 0.24), w * 0.03, AppColors.primary.withValues(alpha: 0.2));
  }

  void _drawPrescriptions(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // blister pack
    final pack = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.48), width: w * 0.58, height: h * 0.38),
      const Radius.circular(22),
    );
    canvas.drawRRect(pack, Paint()..color = const Color(0xFFEAF2F4));
    canvas.drawRRect(pack, Paint()..color = AppColors.border..style = PaintingStyle.stroke..strokeWidth = 1.5);
    // pills (white circular tablets)
    final rows = 2;
    final cols = 4;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cx = w * 0.31 + c * w * 0.126;
        final cy = h * 0.39 + r * h * 0.18;
        canvas.drawCircle(Offset(cx, cy), w * 0.042, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(cx, cy), w * 0.042, Paint()..color = const Color(0xFFD7E5E7)..style = PaintingStyle.stroke..strokeWidth = 1.2);
        canvas.drawCircle(Offset(cx - w * 0.012, cy - w * 0.012), w * 0.01, Paint()..color = Colors.white.withValues(alpha: 0.9));
      }
    }
    // teal medical cross
    _crossBadge(canvas, Offset(w * 0.76, h * 0.24), w * 0.075);
    // delivery/box hint
    final box = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.28, h * 0.76), width: w * 0.22, height: h * 0.12), const Radius.circular(10));
    canvas.drawRRect(box, Paint()..color = Colors.white);
    canvas.drawRRect(box, Paint()..color = AppColors.border..style = PaintingStyle.stroke..strokeWidth = 1.5);
    canvas.drawLine(Offset(w * 0.28, h * 0.70), Offset(w * 0.28, h * 0.82), Paint()..color = AppColors.border..strokeWidth = 1);
    // subtle medical accents
    _cross(canvas, Offset(w * 0.18, h * 0.24), w * 0.028, AppColors.primary.withValues(alpha: 0.18));
    canvas.drawCircle(Offset(w * 0.82, h * 0.78), w * 0.05, Paint()..color = AppColors.primary.withValues(alpha: 0.06));
  }

  void _miniCircleIcon(Canvas canvas, Offset c, double r, IconData icon, Color color) {
    canvas.drawCircle(c, r, Paint()..color = Colors.white);
    canvas.drawCircle(c, r, Paint()..color = color.withValues(alpha: 0.12));
    final tp = TextPainter(
      text: TextSpan(text: String.fromCharCode(icon.codePoint), style: TextStyle(fontSize: r * 1.1, fontFamily: icon.fontFamily, package: icon.fontPackage, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
  }

  void _cross(Canvas canvas, Offset c, double s, Color color) {
    final p = Paint()..color = color..strokeWidth = s * 0.55..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(c.dx - s, c.dy), Offset(c.dx + s, c.dy), p);
    canvas.drawLine(Offset(c.dx, c.dy - s), Offset(c.dx, c.dy + s), p);
  }

  void _crossBadge(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(c, r, Paint()..color = Colors.white);
    canvas.drawCircle(c, r, Paint()..color = AppColors.primary.withValues(alpha: 0.10));
    final p = Paint()..color = AppColors.primary..strokeWidth = r * 0.35..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(c.dx - r * 0.45, c.dy), Offset(c.dx + r * 0.45, c.dy), p);
    canvas.drawLine(Offset(c.dx, c.dy - r * 0.45), Offset(c.dx, c.dy + r * 0.45), p);
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) => oldDelegate.index != index;
}
