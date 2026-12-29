import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/widgets/buttons.dart';

/// Welcome / brand screen. A soft blue brand panel with the app logo, a
/// single headline and floating stat chips flows into a clean white action
/// area with the primary CTA.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    Widget enter(int index, Widget child, {double dy = 18}) {
      if (reduceMotion) return child;
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.normal * (index + 1),
        curve: AppMotion.easeOut,
        builder: (context, t, c) => Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * dy),
            child: c,
          ),
        ),
        child: child,
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // ── Blue brand panel ──────────────────────────────────────
            Expanded(
              flex: 11,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(36),
                  ),
                ),
                child: Stack(
                  children: [
                    // Soft decorative glows.
                    Positioned(
                      top: -60,
                      right: -50,
                      child: _Glow(size: 220, opacity: 0.14),
                    ),
                    Positioned(
                      bottom: 40,
                      left: -70,
                      child: _Glow(size: 200, opacity: 0.10),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xxl,
                          AppSpacing.lg,
                          AppSpacing.xxl,
                          AppSpacing.xxl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            enter(
                              0,
                              Row(
                                children: [
                                  // App logo.
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius:
                                          BorderRadius.circular(15),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x33000000),
                                          blurRadius: 16,
                                          offset: Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Image.asset(
                                      'assets/icon/app_icon.png',
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  const Text(
                                    'T20 GROUP\nKIGANJANI',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1,
                                      height: 1.25,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            enter(
                              1,
                              const Text(
                                'Your money,\nsimplified.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  height: 1.15,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              dy: 24,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            enter(
                              2,
                              Text(
                                'Savings, shares and loans — '
                                'all in one secure place.',
                                style: TextStyle(
                                  color:
                                      Colors.white.withValues(alpha: 0.82),
                                  fontSize: 14.5,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            enter(
                              3,
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: const [
                                  _StatChip(
                                    icon: Icons.verified_user_outlined,
                                    label: 'Licensed & secure',
                                  ),
                                  _StatChip(
                                    icon: Icons.groups_outlined,
                                    label: 'Member owned',
                                  ),
                                  _StatChip(
                                    icon: Icons.schedule_outlined,
                                    label: '24/7 access',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── White action area ─────────────────────────────────────
            Expanded(
              flex: 9,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  AppSpacing.xl,
                  AppSpacing.xxl,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    enter(
                      4,
                      Text(
                        'Welcome to\nT20 GROUP',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                          letterSpacing: -0.4,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    enter(
                      5,
                      Text(
                        'Trusted, digital driven — '
                        'transform to today, build tomorrow.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    enter(
                      6,
                      GradientButton(
                        label: 'Get Started',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () => context.push('/login'),
                      ),
                      dy: 14,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    enter(
                      7,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'New member? ',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push('/activate'),
                            child: Text(
                              'Activate account',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: isDark
                                    ? AppColors.brandLight
                                    : AppColors.brand,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    enter(
                      8,
                      Text(
                        'T20 GROUP Kiganjani  ·  Member-owned, '
                        'community driven',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textMuted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft radial glow used as decoration inside the brand panel.
class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Colors.white.withValues(alpha: opacity),
            Colors.white.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

/// Compact white pill shown over the blue panel.
class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F101828),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.brand),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
