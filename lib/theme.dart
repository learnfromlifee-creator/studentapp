import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Color fade(Color c, double o) {
  int a = (o * 255).round();
  if (a < 0) a = 0;
  if (a > 255) a = 255;
  return c.withAlpha(a);
}

class FF {
  static const bg = Color(0xFF0A0A0A);
  static const orange = Color(0xFFFF8A00);
  static const orangeLight = Color(0xFFFFB347);
  static const orangeDeep = Color(0xFFFF5E00);
  static const muted = Color(0xFF9A9AA5);
  static const green = Color(0xFF22C55E);
  static const blue = Color(0xFF3B82F6);
  static const purple = Color(0xFFA855F7);
  static const red = Color(0xFFEF4444);
  static const gradient = LinearGradient(
      colors: [orangeLight, orangeDeep],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight);
  static const palette = [
    0xFFFF8A00, 0xFF3B82F6, 0xFFA855F7, 0xFF22C55E,
    0xFFEF4444, 0xFF06B6D4, 0xFFEAB308, 0xFFEC4899
  ];

  static ThemeData theme() => ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme:
            const ColorScheme.dark(primary: orange, secondary: orangeLight),
      );
}

class FLogoPainter extends CustomPainter {
  final bool glow;
  const FLogoPainter({this.glow = true});

  static Path _poly(List<double> p, double s) {
    final path = Path()..moveTo(p[0] * s, p[1] * s);
    for (int i = 2; i < p.length; i += 2) {
      path.lineTo(p[i] * s, p[i + 1] * s);
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 100;
    final top = _poly([34, 18, 92, 18, 84, 34, 26, 34], s);
    final stem = _poly([26, 34, 44, 34, 26, 84, 8, 84], s);
    final mid = _poly([37, 48, 80, 48, 73, 62, 34, 62], s);
    final box = Offset.zero & size;
    if (glow) {
      final g = Paint()
        ..color = fade(FF.orange, .6)
        ..maskFilter =
            MaskFilter.blur(BlurStyle.normal, size.shortestSide * .07);
      canvas.drawPath(stem, g);
      canvas.drawPath(mid, g);
      canvas.drawPath(top, g);
    }
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 3.2
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.black;
    for (final p in [stem, mid, top]) {
      canvas.drawPath(p, edge);
    }
    final orange = const LinearGradient(
            colors: [FF.orangeLight, FF.orangeDeep],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter)
        .createShader(box);
    final white = const LinearGradient(
            colors: [Colors.white, Color(0xFFD0D0D0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter)
        .createShader(box);
    canvas.drawPath(stem, Paint()..shader = orange);
    canvas.drawPath(mid, Paint()..shader = orange);
    canvas.drawPath(top, Paint()..shader = white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class FLogo extends StatelessWidget {
  final double size;
  const FLogo({super.key, this.size = 48});
  @override
  Widget build(BuildContext context) => SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: const FLogoPainter()));
}

class GlowCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final bool glow;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  const GlowCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(14),
      this.radius = 20,
      this.glow = true,
      this.onTap,
      this.onLongPress});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
            colors: [Color(0xFF1C1C21), Color(0xFF101013)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        border: Border.all(color: fade(FF.orange, glow ? .55 : .18), width: 1.2),
        boxShadow: glow
            ? [BoxShadow(color: fade(FF.orange, .22), blurRadius: 18)]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class PillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool fit;
  const PillChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap,
      this.icon,
      this.fit = false});

  @override
  Widget build(BuildContext context) {
    final txt = Text(label,
        maxLines: 1,
        style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
            color: selected ? Colors.white : Colors.white70));
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(horizontal: fit ? 8 : 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: selected ? FF.gradient : null,
          color: selected ? null : const Color(0xFF17171B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: fade(FF.orange, selected ? .9 : .25)),
          boxShadow: selected
              ? [BoxShadow(color: fade(FF.orange, .4), blurRadius: 14)]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: selected ? Colors.white : FF.muted),
              const SizedBox(width: 6)
            ],
            if (fit)
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: txt))
            else
              txt,
          ],
        ),
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  const GradientButton(
      {super.key, required this.label, required this.onTap, this.icon});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            gradient: FF.gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: fade(FF.orange, .45), blurRadius: 16)]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8)
          ],
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16)),
        ]),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
      child: Row(children: [
        Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
                color: FF.orange,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: fade(FF.orange, .7), blurRadius: 8)])),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: fade(FF.orange, .5))),
              child: Row(children: [
                Text(action!,
                    style: const TextStyle(
                        color: FF.orangeLight, fontWeight: FontWeight.w700)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_rounded,
                    size: 16, color: FF.orangeLight),
              ]),
            ),
          ),
      ]),
    );
  }
}

class AddCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const AddCard(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GlowCard(
      onTap: onTap,
      child: Row(children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: const Color(0xFF241A0E),
              border: Border.all(color: fade(FF.orange, .6))),
          child: Icon(icon, color: FF.orange, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          Text(subtitle,
              style: const TextStyle(color: FF.muted, fontSize: 13)),
        ])),
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              gradient: FF.gradient,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: fade(FF.orange, .5), blurRadius: 12)]),
          child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
        ),
      ]),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyState(this.icon, this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 26),
        child: Column(children: [
          Icon(icon, size: 40, color: fade(FF.orange, .5)),
          const SizedBox(height: 8),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: FF.muted)),
        ]),
      );
}

class RingPainter extends CustomPainter {
  final double value;
  final double stroke;
  RingPainter(this.value, {this.stroke = 11});
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = Colors.white12);
    canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * value,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = stroke
          ..shader = SweepGradient(
                  colors: const [FF.orange, FF.green, FF.orange],
                  transform: const GradientRotation(-math.pi / 2))
              .createShader(rect));
  }

  @override
  bool shouldRepaint(covariant RingPainter old) => old.value != value;
}

class FFHeader extends StatelessWidget {
  final String subtitle;
  const FFHeader({super.key, required this.subtitle});
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Row(children: [
      const FLogo(size: 50),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          RichText(
              text: const TextSpan(children: [
            TextSpan(
                text: 'Fine',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic)),
            TextSpan(
                text: 'Fix',
                style: TextStyle(
                    color: FF.orange,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic)),
          ])),
          Text(subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
        ]),
      ),
      Container(
        padding: const EdgeInsets.fromLTRB(10, 4, 0, 4),
        decoration: BoxDecoration(
            border: Border(left: BorderSide(color: fade(FF.orange, .5)))),
        child: Row(children: [
          Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(DateFormat('EEE, d MMM').format(now),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                Text('${now.year}',
                    style: const TextStyle(color: Colors.white60, fontSize: 13)),
              ]),
          const SizedBox(width: 8),
          const Icon(Icons.calendar_month_rounded, color: FF.orange, size: 30),
        ]),
      ),
    ]);
  }
}

