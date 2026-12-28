import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/auth/session.dart';

/// Animated branded splash shown on every cold start. Waits for the minimum
/// brand animation *and* the session check, then routes onward.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoCtrl;
  late final AnimationController _ringCtrl;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _ring;
  Timer? _minTimer;
  bool _minElapsed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _logoScale = CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut);
    _logoFade = CurvedAnimation(
      parent: _logoCtrl,
      curve: const Interval(0, 0.6, curve: Curves.easeOut),
    );
    _ring = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ringCtrl, curve: Curves.linear),
    );

    _minTimer = Timer(const Duration(milliseconds: 1800), () {
      _minElapsed = true;
      _maybeNavigate();
    });
  }

  @override
  void dispose() {
    _minTimer?.cancel();
    _logoCtrl.dispose();
    _ringCtrl.dispose();
    super.dispose();
  }

  void _maybeNavigate() {
    if (_navigated || !mounted || !_minElapsed) return;
    final session = ref.read(sessionProvider);
    final status = session.value?.status;
    if (status == null || status == SessionStatus.unknown) return;

    _navigated = true;
    context.go(status == SessionStatus.authenticated ? '/app' : '/welcome');
  }

  @override
  Widget build(BuildContext context) {
    // Re-check navigation whenever the session resolves.
    ref.listen(sessionProvider, (_, _) => _maybeNavigate());
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeNavigate());

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              // Logo mark with expanding ring
              SizedBox(
                width: 160,
                height: 160,
                child: AnimatedBuilder(
                  animation: _ring,
                  builder: (context, _) => Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.scale(
                        scale: 0.6 + _ring.value * 0.9,
                        child: Opacity(
                          opacity: (1 - _ring.value) * 0.5,
                          child: Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 24,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.account_balance_rounded,
                              color: AppColors.brand,
                              size: 48,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FadeTransition(
                opacity: _logoFade,
                child: const Text(
                  'T20 KIGANJANI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.5,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FadeTransition(
                opacity: _logoFade,
                child: Text(
                  'SACCOS · Member-owned, community driven',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 13,
                  ),
                ),
              ),
              const Spacer(flex: 4),
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
