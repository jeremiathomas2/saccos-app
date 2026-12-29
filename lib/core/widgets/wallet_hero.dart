import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/utils/format.dart';
import 'header.dart';

/// One secondary stat rendered as a tile inside [WalletHeroCard]
/// (e.g. shares balance, outstanding loan balance).
class WalletStat {
  const WalletStat({required this.label, required this.amount});

  final String label;
  final double amount;
}

/// Signature wallet hero: a membership card and back strip peek out above a
/// blue wallet body with a dashed inner stitch. Shows the label, the large
/// balance with a small TZS suffix, an "Add savings" glass pill and two round
/// glass buttons (transfer / hide balance).
class WalletHeroCard extends ConsumerStatefulWidget {
  const WalletHeroCard({
    super.key,
    required this.label,
    required this.amount,
    this.memberName,
    this.memberNo,
    this.stats = const [],
    this.onAddSavings,
    this.onTransfer,
    this.onTap,
    this.hidden = false,
    this.onToggleHidden,
  });

  final String label;
  final double amount;
  final String? memberName;
  final String? memberNo;
  final List<WalletStat> stats;
  final VoidCallback? onAddSavings;
  final VoidCallback? onTransfer;
  final VoidCallback? onTap;

  /// When non-null the card is controlled; otherwise it manages its own
  /// hide state internally.
  final bool? hidden;
  final ValueChanged<bool>? onToggleHidden;

  @override
  ConsumerState<WalletHeroCard> createState() => _WalletHeroCardState();
}

class _WalletHeroCardState extends ConsumerState<WalletHeroCard> {
  bool get _hidden =>
      widget.hidden ?? ref.watch(balanceVisibilityProvider);

  void _toggle() {
    if (widget.onToggleHidden != null) {
      widget.onToggleHidden!(!_hidden);
    } else {
      ref.read(balanceVisibilityProvider.notifier).state = !_hidden;
    }
  }

  String _mask(num v) => '••••••';

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final hidden = _hidden;

    return GestureDetector(
      onTap: widget.onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Wallet body — non-positioned child sizes the stack, so the card
          // always fits its content regardless of text scale.
          Padding(
            padding: const EdgeInsets.only(top: 34),
            child: Container(
                decoration: BoxDecoration(
                  gradient: isDark
                      ? AppColors.brandGradientDark
                      : AppColors.walletBodyGradient,
                  borderRadius: BorderRadius.circular(AppRadii.hero),
                  boxShadow: isDark
                      ? const []
                      : const [
                          BoxShadow(
                            color: Color(0x47001CED), // rgba(0,28,237,.28)
                            blurRadius: 30,
                            offset: Offset(0, 18),
                          ),
                        ],
                ),
                child: CustomPaint(
                  painter: _StitchPainter(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 40, 20, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.label.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                            _GlassPillButton(
                              icon: Icons.add_rounded,
                              label: 'Add savings',
                              onTap: widget.onAddSavings,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Flexible(
                              child: AnimatedSwitcher(
                                duration: AppMotion.normal,
                                child: Text(
                                  hidden
                                      ? _mask(widget.amount)
                                      : _moneyDigits(widget.amount),
                                  key: ValueKey(hidden),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.6,
                                    height: 1.05,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Text(
                                'TZS',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.memberNo != null ||
                            widget.memberName != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            [
                              if (widget.memberName != null) widget.memberName!,
                              if (widget.memberNo != null) widget.memberNo!,
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 12,
                            ),
                          ),
                        ],
                        if (widget.stats.isNotEmpty)
                          Row(
                            children: [
                              for (var i = 0;
                                  i < widget.stats.length && i < 3;
                                  i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                Expanded(
                                  child: _WalletStatTile(
                                    stat: widget.stats[i],
                                    hidden: hidden,
                                  ),
                                ),
                              ],
                            ],
                          )
                        else
                          const SizedBox(height: 8),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _GlassRoundButton(
                              icon: Icons.swap_horiz_rounded,
                              tooltip: 'Transfer',
                              onTap: widget.onTransfer,
                            ),
                            const SizedBox(width: 10),
                            _GlassRoundButton(
                              icon: hidden
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              tooltip: hidden ? 'Show balance' : 'Hide balance',
                              onTap: _toggle,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Front membership card peeking out
            Positioned(
              left: 22,
              right: 22,
              top: 0,
              child: Container(
                height: 58,
                decoration: BoxDecoration(
                  gradient: isDark
                      ? AppColors.brandGradientDark
                      : AppColors.walletFrontGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26001CED),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'MEMBER',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Back strip behind everything
            Positioned(
              left: 40,
              right: 40,
              top: 10,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.brandBack,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      );
  }

  /// Digits only — the TZS suffix is rendered separately per spec.
  String _moneyDigits(num v) {
    final digits = formatMoney(v.abs()).replaceAll(RegExp(r'[^\d.,]'), '');
    return '${v < 0 ? '-' : ''}$digits';
  }
}

class _WalletStatTile extends StatelessWidget {
  const _WalletStatTile({required this.stat, required this.hidden});

  final WalletStat stat;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stat.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hidden ? '•••' : formatMoney(stat.amount, compact: true),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassPillButton extends StatelessWidget {
  const _GlassPillButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassRoundButton extends StatelessWidget {
  const _GlassRoundButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    Widget b = Pressable(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
    if (tooltip != null) b = Tooltip(message: tooltip!, child: b);
    return b;
  }
}

/// Dashed rounded-rect stroke inset 8px, drawn inside the wallet body.
class _StitchPainter extends CustomPainter {
  _StitchPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
      const Radius.circular(AppRadii.hero - 8),
    );
    const dash = 6.0;
    const gap = 5.0;
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        canvas.drawPath(
          metric.extractPath(dist, (dist + dash).clamp(0, metric.length)),
          paint,
        );
        dist += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StitchPainter old) => old.color != color;
}

/// Glass-style helper kept for sheets that render content over the hero.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: Icon(icon, size: 19, color: color),
      ),
    );
  }
}
