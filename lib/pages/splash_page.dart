import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Layar loading animasi untuk Hayvan Barber.id.
///
/// Gunting yang memotong rambut, logo muncul bertahap, lalu bar loading.
/// Tanpa package tambahan (hanya google_fonts yang sudah dipakai di proyek).
///
/// Contoh pemakaian di main.dart:
///   home: SplashPage(next: (_) => const WelcomePage()),
class SplashPage extends StatefulWidget {
  /// Halaman tujuan setelah loading selesai.
  final WidgetBuilder next;

  /// Opsional: pekerjaan yang ditunggu (mis. cek sesi login, memuat data awal).
  /// Splash pindah setelah ini selesai DAN [minDuration] terlewati.
  /// Jika berakhir error, splash tetap lanjut ke [next].
  final Future<void>? ready;

  /// Lama minimal splash ditampilkan.
  final Duration minDuration;

  const SplashPage({
    super.key,
    required this.next,
    this.ready,
    this.minDuration = const Duration(milliseconds: 2800),
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const Color _bg = Color(0xff0D0D0D);
  static const Color _blue = Color(0xff2DB7F5);

  static const List<String> _messages = [
    "Menyiapkan kursi...",
    "Memanaskan clipper...",
    "Merapikan jadwal...",
    "Hampir siap...",
  ];

  // Satu "jam" untuk semua animasi supaya selalu sinkron
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  )..forward();

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    try {
      await Future.wait<void>([
        Future<void>.delayed(widget.minDuration),
        widget.ready ?? Future<void>.value(),
      ]);
    } catch (e) {
      debugPrint('SplashPage ready error: $e');
    }
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, _, __) => widget.next(context),
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: AnimatedBuilder(
        animation: _clock,
        builder: (context, _) {
          final t = _clock.value * 60.0; // detik sejak splash tampil

          final intro = Curves.easeOutCubic.transform(
            (t / 0.9).clamp(0.0, 1.0),
          );
          final textIn = Curves.easeOut.transform(
            ((t - 0.35) / 0.7).clamp(0.0, 1.0),
          );
          final tagIn = Curves.easeOut.transform(
            ((t - 0.7) / 0.6).clamp(0.0, 1.0),
          );
          final msgIndex = (t / 0.95).floor() % _messages.length;

          return Stack(
            children: [
              // Cahaya halus di belakang gunting
              Positioned.fill(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -0.25),
                      radius: 0.95,
                      colors: [Color(0xff10212d), _bg],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: intro,
                        child: Transform.scale(
                          scale: 0.7 + 0.3 * intro,
                          child: SizedBox(
                            width: 200,
                            height: 200,
                            child: CustomPaint(painter: _ScissorsPainter(t: t)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Opacity(
                        opacity: textIn,
                        child: Text(
                          "HAYVAN",
                          style: GoogleFonts.bebasNeue(
                            color: Colors.white,
                            fontSize: 52,
                            height: 1.0,
                            letterSpacing: 4 + 12 * (1 - textIn),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Opacity(
                        opacity: tagIn,
                        child: Text(
                          "BARBER.ID",
                          style: GoogleFonts.poppins(
                            color: _blue,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      Opacity(
                        opacity: tagIn,
                        child: _LoadingBar(phase: (t / 1.4) % 1.0),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 18,
                        child: Opacity(
                          opacity: tagIn,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              _messages[msgIndex],
                              key: ValueKey<int>(msgIndex),
                              style: GoogleFonts.poppins(
                                color: Colors.white54,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Bar loading tipis dengan sorotan biru yang bergeser.
class _LoadingBar extends StatelessWidget {
  final double phase; // 0..1
  const _LoadingBar({required this.phase});

  @override
  Widget build(BuildContext context) {
    const w = 150.0;
    const seg = 56.0;
    final x = -seg + (w + seg) * Curves.easeInOut.transform(phase);

    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        width: w,
        height: 4,
        color: Colors.white12,
        child: Stack(
          children: [
            Positioned(
              left: x,
              top: 0,
              bottom: 0,
              width: seg,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0x002DB7F5),
                      Color(0xff2DB7F5),
                      Color(0x002DB7F5),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gunting yang membuka-menutup (snip) dan menjatuhkan potongan rambut.
class _ScissorsPainter extends CustomPainter {
  final double t; // detik
  _ScissorsPainter({required this.t});

  static const Color _blue = Color(0xff2DB7F5);
  static const double _period = 1.1; // detik per satu "snip"
  static const double _bladeLen = 70;
  static const double _shaft = 26;
  static const double _ring = 15;

  // 0 = tertutup, 1 = terbuka. Membuka pelan, menutup cepat (kesan memotong).
  double get _openness {
    final p = (t / _period) % 1.0;
    if (p < 0.55) return Curves.easeOut.transform(p / 0.55);
    if (p < 0.75) return 1.0;
    return 1.0 - Curves.easeIn.transform((p - 0.75) / 0.25);
  }

  double _lerp(double a, double b, double v) => a + (b - a) * v;

  double _hash(int n) {
    final x = math.sin(n * 12.9898) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.56);
    final theta = _lerp(3, 27, _openness) * math.pi / 180;

    // Cahaya di sekitar bilah
    final glowCenter = c.translate(0, -34);
    canvas.drawCircle(
      glowCenter,
      80,
      Paint()
        ..shader = RadialGradient(
          colors: [_blue.withOpacity(0.28), _blue.withOpacity(0)],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: 80)),
    );

    _drawHair(canvas, c);

    // Dua bilah bersilang: yang ujungnya ke kiri pegangannya ke kanan, dan sebaliknya
    _drawBlade(canvas, c, -theta, _blue);
    _drawBlade(canvas, c, theta, Colors.white);

    // Poros
    canvas.drawCircle(c, 6, Paint()..color = Colors.white);
    canvas.drawCircle(c, 2.5, Paint()..color = const Color(0xff0D0D0D));
  }

  void _drawBlade(Canvas canvas, Offset c, double angle, Color handleColor) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);

    // Bilah
    final blade = Path()
      ..moveTo(-8, 10)
      ..lineTo(0, -_bladeLen)
      ..lineTo(8, 10)
      ..close();
    canvas.drawPath(
      blade,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xffaab8c4)],
        ).createShader(Rect.fromLTWH(-8, -_bladeLen, 16, _bladeLen + 10)),
    );
    canvas.drawLine(
      const Offset(-2, -_bladeLen + 10),
      const Offset(-2, 2),
      Paint()
        ..color = Colors.white.withOpacity(0.6)
        ..strokeWidth = 1.2,
    );

    // Batang dan cincin pegangan
    canvas.drawRRect(
      RRect.fromLTRBR(-3, 8, 3, 8 + _shaft, const Radius.circular(3)),
      Paint()..color = handleColor,
    );
    canvas.drawCircle(
      const Offset(0, 8 + _shaft + _ring - 2),
      _ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = handleColor,
    );

    canvas.restore();
  }

  // Potongan rambut terlempar dan jatuh setiap kali gunting menutup
  void _drawHair(Canvas canvas, Offset c) {
    final n = (t / _period).floor();
    final origin = c.translate(0, -66);

    for (var k = math.max(1, n - 1); k <= n; k++) {
      final age = (t - k * _period) / _period; // satuan siklus
      if (age < 0 || age > 1.6) continue;
      final alpha = (1 - age / 1.6).clamp(0.0, 1.0);

      for (var i = 0; i < 6; i++) {
        final r1 = _hash(k * 31 + i);
        final r2 = _hash(k * 57 + i * 7 + 3);
        final dir = i.isEven ? -1.0 : 1.0;

        final x = origin.dx + dir * (18 + 40 * r1) * age;
        final y = origin.dy + (-10 - 20 * r2) * age + 40 * age * age;

        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(dir * (0.6 + 2.5 * age * r2));
        canvas.drawLine(
          const Offset(-6, 0),
          const Offset(6, 0),
          Paint()
            ..color = Colors.white.withOpacity(0.75 * alpha)
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScissorsPainter oldDelegate) =>
      oldDelegate.t != t;
}
