import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/abel_logo_mark.dart';
import 'product_list_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({
    super.key,
    this.duration = const Duration(milliseconds: 1900),
  });

  final Duration duration;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _wordOpacity;
  late final Animation<Offset> _wordSlide;
  late final Animation<double> _logoSpin;
  late final Animation<double> _taglineOpacity;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    _wordOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _wordSlide = Tween<Offset>(
      begin: const Offset(-0.06, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
      ),
    );

    _logoSpin = Tween<double>(begin: 0, end: math.pi * 2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.12, 0.84, curve: Curves.easeInOutCubic),
      ),
    );

    _taglineOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.55, 0.9, curve: Curves.easeOut),
    );

    _controller.forward();
    _navTimer = Timer(widget.duration, _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => const ProductListView(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    final fontSize = (shortest * 0.082).clamp(24.0, 34.0);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _logoSpin,
                        builder: (_, child) {
                          final transform = Matrix4.identity()
                            ..setEntry(3, 2, 0.002)
                            ..rotateY(_logoSpin.value);
                          return Transform(
                            alignment: Alignment.center,
                            transform: transform,
                            child: child,
                          );
                        },
                        child: AbelLogoMark(size: fontSize * 1.1),
                      ),
                      const SizedBox(width: 12),
                      SlideTransition(
                        position: _wordSlide,
                        child: FadeTransition(
                          opacity: _wordOpacity,
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: fontSize,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                                height: 1.0,
                              ),
                              children: const [
                                TextSpan(
                                  text: 'Abel ',
                                  style: TextStyle(color: AppTheme.brandCyan),
                                ),
                                TextSpan(
                                  text: 'Techsoft',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FadeTransition(
                    opacity: _taglineOpacity,
                    child: const Text(
                      'PRODUCT EXPLORER',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 3.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
