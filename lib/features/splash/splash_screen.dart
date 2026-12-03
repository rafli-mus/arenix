import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/stage_gate.dart';

import '../../core/theme.dart';

/// Layar pembuka Patungan: empat "koin" warna-warni datang dari keempat sudut
/// dan bergabung menjadi logo (uang patungan terkumpul), lalu tulisan "patungan"
/// naik dan titik kuningnya jatuh memantul.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.next});
  final Widget next;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  late final _gather = CurvedAnimation(parent: _c, curve: const Interval(0, .38, curve: Curves.easeInCubic));
  late final _logo = CurvedAnimation(parent: _c, curve: const Interval(.34, .58, curve: Curves.easeOutBack));
  late final _flash = CurvedAnimation(parent: _c, curve: const Interval(.34, .62, curve: Curves.easeOut));
  late final _word = CurvedAnimation(parent: _c, curve: const Interval(.55, .78, curve: Curves.easeOutCubic));
  late final _dot = CurvedAnimation(parent: _c, curve: const Interval(.72, .94, curve: Curves.bounceOut));
  late final _tag = CurvedAnimation(parent: _c, curve: const Interval(.85, 1, curve: Curves.easeOut));
  bool _started = false;

  static const _coins = [AppColors.butter, AppColors.coralSoft, Colors.white, AppColors.greenBright];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // tunggu logo siap DAN demo terlihat di layar (di portofolio demo dimuat lebih awal)
    Future.wait([precacheImage(const AssetImage('assets/images/logo_mark.png'), context), waitForStage()]).whenComplete(() {
      if (!mounted) return;
      _c.forward();
      Future.delayed(const Duration(milliseconds: 2100), _go);
    });
  }

  void _go() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, _, _) => widget.next,
      // beranda "membuka" dari tengah seperti lingkaran yang membesar
      transitionsBuilder: (context, a, _, child) {
        final t = CurvedAnimation(parent: a, curve: Curves.easeInOutCubic);
        final size = MediaQuery.sizeOf(context);
        final r = math.sqrt(size.width * size.width + size.height * size.height) / 2;
        return ClipPath(clipper: _CircleReveal(t.value * r), child: child);
      },
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.green,
          body: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final size = MediaQuery.sizeOf(context);
              final center = Offset(size.width / 2, size.height / 2 - 40);
              final corners = [
                const Offset(-40, -40),
                Offset(size.width + 40, -40),
                Offset(-40, size.height + 40),
                Offset(size.width + 40, size.height + 40),
              ];
              return Stack(children: [
                // koin-koin menuju tengah
                if (_c.value > 0 && _logo.value < 1)
                  for (var i = 0; i < 4; i++)
                    Positioned(
                      left: Offset.lerp(corners[i], center, _gather.value)!.dx - 14,
                      top: Offset.lerp(corners[i], center, _gather.value)!.dy - 14,
                      child: Opacity(
                        opacity: (1 - _logo.value * 1.6).clamp(0.0, 1.0),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: _coins[i],
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black.withValues(alpha: .12), width: 2),
                          ),
                        ),
                      ),
                    ),
                // kilatan saat koin bertemu
                Positioned(
                  left: center.dx - 90,
                  top: center.dy - 90,
                  child: Opacity(
                    opacity: (math.sin(_flash.value * math.pi) * .35).clamp(0.0, 1.0),
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.butter),
                    ),
                  ),
                ),
                Positioned(
                  left: center.dx - 46,
                  top: center.dy - 46,
                  child: Transform.scale(
                    scale: _logo.value,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 20, offset: const Offset(0, 8))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.asset('assets/images/logo_mark.png', width: 92, height: 92),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: center.dy + 66,
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                      // tulisan naik dari balik garis
                      ClipRect(
                        child: Align(
                          alignment: Alignment.topCenter,
                          heightFactor: 1,
                          child: Transform.translate(
                            offset: Offset(0, 40 * (1 - _word.value)),
                            child: const Text('patungan',
                                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1.2, height: 1.15)),
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: Offset(0, -90 * (1 - _dot.value)),
                        child: Opacity(
                          opacity: _dot.value > 0 ? 1 : 0,
                          child: Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(left: 3, bottom: 7),
                            decoration: const BoxDecoration(color: AppColors.butter, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Opacity(
                      opacity: _tag.value,
                      child: Transform.translate(
                        offset: Offset(0, 6 * (1 - _tag.value)),
                        child: Text('Bagi tagihan, tanpa ribet.',
                            style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 14, fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ]),
                ),
              ]);
            },
          ),
        ),
      );
}

class _CircleReveal extends CustomClipper<Path> {
  _CircleReveal(this.r);
  final double r;
  @override
  Path getClip(Size size) => Path()..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: r));
  @override
  bool shouldReclip(_CircleReveal old) => old.r != r;
}
