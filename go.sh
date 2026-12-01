#!/data/data/com.termux/files/usr/bin/bash
set -e
cd ~/studentapp
SPLASH="/storage/emulated/0/Pictures/finefix_splash.png"
ICON="/storage/emulated/0/Pictures/file_000000007dd48211876ddaa0a9c47d4d.png"
[ -f "$SPLASH" ] || { echo "Splash image nahi mili: $SPLASH  (original image ka naam finefix_splash.png rakh ke Pictures me daalo)"; exit 1; }
mkdir -p assets lib
cp "$SPLASH" assets/splash.png
[ -f "$ICON" ] && cp "$ICON" assets/icon.png
[ -f lib/splash.dart ] && cp lib/splash.dart lib/splash_old.bak
pkg install -y git python curl >/dev/null 2>&1 || true
python - <<'PY'
import struct, re
b = open('assets/splash.png', 'rb').read(32)
assert b[:8] == b'\x89PNG\r\n\x1a\n', 'splash PNG hona chahiye'
iw, ih = struct.unpack('>II', b[16:24])
code = r"""import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'shell.dart';
import 'store.dart';
import 'theme.dart';

const double kImgW = IMGW;
const double kImgH = IMGH;
// loading bar ki jagah (image ke fraction me)
const double kBarL = 0.083, kBarR = 0.917, kBarT = 0.784, kBarB = 0.828;
// kitab/glow ka centre
const double kGlowX = 0.5, kGlowY = 0.66;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _loop;
  late final AnimationController _load;
  final List<_Spark> _sparks = List.generate(70, (i) => _Spark.random(i));
  bool _ready = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _loop = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _load = AnimationController(vsync: this, duration: const Duration(milliseconds: 5200))..forward();
    _load.addStatusListener((s) {
      if (s == AnimationStatus.completed) _finish();
    });
    _boot();
  }

  Future<void> _boot() async {
    try {
      await store.load();
    } catch (_) {}
    _ready = true;
    _finish();
  }

  void _finish() {
    if (_done || !_ready || !_load.isCompleted || !mounted) return;
    _done = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 700),
      pageBuilder: (_, __, ___) => const HomeShell(),
      transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/splash.png'), context);
  }

  @override
  void dispose() {
    _loop.dispose();
    _load.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(builder: (context, c) {
        final W = c.maxWidth;
        final H = c.maxHeight;
        final s = math.max(W / kImgW, H / kImgH);
        final dw = kImgW * s;
        final dh = kImgH * s;
        final ox = (W - dw) / 2;
        final oy = (H - dh) / 2;
        final bar = Rect.fromLTRB(ox + (kBarL - 0.012) * dw, oy + (kBarT - 0.006) * dh, ox + (kBarR + 0.012) * dw, oy + (kBarB + 0.006) * dh);
        final glow = Offset(ox + kGlowX * dw, oy + kGlowY * dh);
        return AnimatedBuilder(
          animation: Listenable.merge([_loop, _load]),
          builder: (context, _) {
            final t = _loop.value;
            final p = Curves.easeInOutSine.transform(_load.value);
            return Stack(children: [
              Positioned.fill(child: Image.asset('assets/splash.png', fit: BoxFit.cover, gaplessPlayback: true)),
              Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _FxPainter(t, _sparks, glow, dw)))),
              Positioned.fromRect(rect: bar, child: _LiveBar(height: bar.height, p: p, t: t)),
            ]);
          },
        );
      }),
    );
  }
}

class _LiveBar extends StatelessWidget {
  final double height, p, t;
  const _LiveBar({required this.height, required this.p, required this.t});

  @override
  Widget build(BuildContext context) {
    final r = height;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: fade(FF.orange, .95), width: 1.6),
        boxShadow: [BoxShadow(color: fade(FF.orange, .45), blurRadius: 14)],
      ),
      child: Stack(children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: p < 0.04 ? 0.04 : p,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment(-1 + t * 4, 0),
                    end: Alignment(1 + t * 4, 0),
                    tileMode: TileMode.repeated,
                    colors: const [FF.orangeDeep, FF.orangeLight, FF.orangeDeep]),
                borderRadius: BorderRadius.circular(r),
                boxShadow: [BoxShadow(color: fade(FF.orange, .6), blurRadius: 10)],
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.only(right: r * 0.55),
            child: Text('${(p * 100).round()}%',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: r * 0.38, shadows: const [Shadow(color: Colors.black, blurRadius: 6)])),
          ),
        ),
      ]),
    );
  }
}

class _Spark {
  final double x, y, speed, size, phase;
  _Spark(this.x, this.y, this.speed, this.size, this.phase);
  factory _Spark.random(int i) {
    final r = math.Random(i * 7919 + 13);
    return _Spark(r.nextDouble(), r.nextDouble(), r.nextDouble() * 3, 0.8 + r.nextDouble() * 2.0, r.nextDouble() * 6.28);
  }
}

class _FxPainter extends CustomPainter {
  final double t;
  final List<_Spark> sparks;
  final Offset glow;
  final double dw;
  _FxPainter(this.t, this.sparks, this.glow, this.dw);

  @override
  void paint(Canvas canvas, Size s) {
    // pulsing glow behind the book
    final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi * 2);
    final rect = Rect.fromCircle(center: glow, radius: dw * 0.45);
    canvas.drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(colors: [fade(FF.orange, 0.10 + 0.14 * pulse), Colors.transparent]).createShader(rect));
    // light rays from the book
    final ray = Paint()
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..blendMode = BlendMode.plus;
    for (int i = 0; i < 26; i++) {
      final a = math.pi + math.pi * (i + 0.5) / 26;
      final pl = 0.5 + 0.5 * math.sin(t * 2 * math.pi * 2 + i * 0.9);
      final len = dw * (0.35 + 0.25 * pl);
      ray.color = fade(FF.orangeLight, 0.03 + 0.10 * pl);
      canvas.drawLine(glow, Offset(glow.dx + math.cos(a) * len * 1.4, glow.dy + math.sin(a) * len), ray);
    }
    // rising sparks
    for (final sp in sparks) {
      final cycles = 1 + sp.speed.floor();
      final yy = (sp.y - t * cycles) % 1.0;
      final xx = sp.x + 0.02 * math.sin(t * 2 * math.pi * cycles + sp.phase);
      final a = 0.2 + 0.6 * math.sin(t * 2 * math.pi * cycles * 2 + sp.phase).abs();
      canvas.drawCircle(Offset(xx * s.width, yy * s.height), sp.size, Paint()..color = fade(FF.orangeLight, a));
    }
  }

  @override
  bool shouldRepaint(covariant _FxPainter old) => true;
}
"""
code = code.replace('IMGW', str(float(iw))).replace('IMGH', str(float(ih)))
open('lib/splash.dart', 'w', encoding='utf-8').write(code)
s = open('pubspec.yaml', encoding='utf-8').read()
if 'assets/splash.png' not in s:
    s = s.replace('  uses-material-design: true', '  uses-material-design: true\n  assets:\n    - assets/splash.png', 1)
    open('pubspec.yaml', 'w', encoding='utf-8').write(s)
print('splash ready', iw, ih)
PY
rm -f Rizwancodingfile.txt ff.py
git init -q 2>/dev/null || true
git branch -M main
read -p "GitHub username: " U
read -s -p "Token paste karo: " T; echo
RP=studentapp
git config user.name "$U"; git config user.email "$U@users.noreply.github.com"
curl -s -X POST -H "Authorization: token $T" -d "{\"name\":\"$RP\",\"private\":false}" https://api.github.com/user/repos >/dev/null || true
git add -A; git commit -qm "FineFix: splash image + live loading, widget redesign, R8 off" || true
git remote remove origin 2>/dev/null || true
git remote add origin "https://$U:$T@github.com/$U/$RP.git"
git push -u origin main --force
git remote set-url origin "https://github.com/$U/$RP.git"
echo "Push ho gaya. Build chalu: https://github.com/$U/$RP/actions"
