import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

/// Layar pembuka: logo (posisinya sama dengan splash HTML di web/index.html,
/// jadi peralihannya mulus), lalu nama dan tagline muncul, kemudian masuk ke aplikasi.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.next});
  final Widget next;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  // logo sedikit "memantul" lalu naik memberi ruang untuk teks
  late final _pop = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.1).chain(CurveTween(curve: Curves.easeOut)), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)), weight: 65),
  ]).animate(CurvedAnimation(parent: _c, curve: const Interval(0, .45)));
  late final _lift = Tween<double>(begin: 0, end: -34)
      .animate(CurvedAnimation(parent: _c, curve: const Interval(.25, .7, curve: Curves.easeOutCubic)));
  late final _title = CurvedAnimation(parent: _c, curve: const Interval(.42, .82, curve: Curves.easeOut));
  late final _tag = CurvedAnimation(parent: _c, curve: const Interval(.6, 1, curve: Curves.easeOut));
  late final _glow = CurvedAnimation(parent: _c, curve: const Interval(0, 1, curve: Curves.easeOut));

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // tunggu logo siap dulu supaya tidak "berkedip" saat splash HTML menghilang
    precacheImage(const AssetImage('assets/images/logo_mark.png'), context).whenComplete(() {
      if (!mounted) return;
      _c.forward();
      Future.delayed(const Duration(milliseconds: 1500), _go);
    });
  }

  void _go() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, _, _) => widget.next,
      transitionsBuilder: (_, a, _, child) {
        final t = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: t,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, .04), end: Offset.zero).animate(t),
            child: child,
          ),
        );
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
            builder: (context, _) => Stack(children: [
              Positioned(
                top: -90,
                right: -70,
                child: _Glow(size: 280 * (.8 + .2 * _glow.value), opacity: .1 * _glow.value),
              ),
              Positioned(
                bottom: -110,
                left: -90,
                child: _Glow(size: 320 * (.8 + .2 * _glow.value), opacity: .08 * _glow.value),
              ),
              Center(
                child: Transform.translate(
                  offset: Offset(0, _lift.value),
                  child: Transform.scale(
                    scale: _pop.value,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 24, offset: const Offset(0, 10))],
                      ),
                      child: ClipRRect(borderRadius: BorderRadius.circular(24), child: Image.asset('assets/images/logo_mark.png', width: 96, height: 96)),
                    ),
                  ),
                ),
              ),
              Center(
                child: Transform.translate(
                  offset: Offset(0, 62 + 12 * (1 - _title.value)),
                  child: Opacity(
                    opacity: _title.value,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text.rich(
                        TextSpan(children: [
                          TextSpan(text: 'patungan'),
                          TextSpan(text: '.', style: TextStyle(color: AppColors.butter, fontSize: 40, height: .8)),
                        ]),
                        style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1.2, height: 1),
                      ),
                      const SizedBox(height: 4),
                      Opacity(
                        opacity: _tag.value,
                        child: Text('Bagi tagihan, tanpa ribet.',
                            style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 14, fontWeight: FontWeight.w500)),
                      ),
                    ]),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: Opacity(
                      opacity: _tag.value,
                      child: Text('Patungan trip, kos, dan nongkrong',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white.withValues(alpha: .6), fontSize: 12.5)),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.opacity});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: opacity)),
      );
}
