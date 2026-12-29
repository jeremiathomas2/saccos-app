import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'header.dart';

/// One entry in [QuickTransferRow]: a pastel avatar circle with initials
/// (never photos) plus a short name label.
class QuickTransferContact {
  const QuickTransferContact({
    required this.name,
    required this.initials,
    this.color,
    this.onTap,
  });

  final String name;
  final String initials;
  final Color? color;
  final VoidCallback? onTap;
}

/// Row of circular avatar shortcuts led by a dashed "Add" button and a thin
/// divider — the wallet-app quick-transfer strip.
class QuickTransferRow extends StatelessWidget {
  const QuickTransferRow({
    super.key,
    required this.contacts,
    this.onAdd,
    this.addLabel = 'Add',
  });

  final List<QuickTransferContact> contacts;
  final VoidCallback? onAdd;
  final String addLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        children: [
          _AddButton(onTap: onAdd, label: addLabel),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Container(width: 1, color: context.borderColor),
          ),
          for (final c in contacts)
            _ContactCircle(contact: c),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, required this.label});

  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomPaint(
              size: const Size(52, 52),
              painter: _DashedCirclePainter(
                color: context.accentColor.withValues(alpha: 0.55),
              ),
              child: const SizedBox(width: 52, height: 52),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: context.textSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactCircle extends StatelessWidget {
  const _ContactCircle({required this.contact});

  final QuickTransferContact contact;

  @override
  Widget build(BuildContext context) {
    final color = contact.color ?? context.accentColor;
    return Pressable(
      onTap: contact.onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: context.isDarkMode ? 0.2 : 0.12),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                contact.initials,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              contact.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: context.textSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  _DashedCirclePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final center = size.center(Offset.zero);
    const radius = 24.0;
    const sweep = 0.35; // fraction of circle per dash
    const gap = 0.12;
    var start = 0.0;
    while (start < 1.0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start * 2 * 3.14159265 - 1.5708,
        sweep * 2 * 3.14159265,
        false,
        paint,
      );
      start += sweep + gap;
    }
    // Plus glyph in the middle.
    final plus = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center + const Offset(-7, 0),
      center + const Offset(7, 0),
      plus,
    );
    canvas.drawLine(
      center + const Offset(0, -7),
      center + const Offset(0, 7),
      plus,
    );
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter old) => old.color != color;
}
