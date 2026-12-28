import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../app/theme_mode.dart';

/// Sun/moon toggle that switches between light and dark mode with a
/// pop-and-spring scale animation on tap.
class ThemeModeToggle extends ConsumerStatefulWidget {
  const ThemeModeToggle({super.key, this.color});

  /// Icon color; defaults to the theme's primary text color.
  final Color? color;

  @override
  ConsumerState<ThemeModeToggle> createState() => _ThemeModeToggleState();
}

class _ThemeModeToggleState extends ConsumerState<ThemeModeToggle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    // Pop-and-spring: snap small, then elastic-out back past 1.0 and settle.
    _scale = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle(bool showDarkIcon) {
    _controller.forward(from: 0);
    setThemeMode(
      ref,
      showDarkIcon ? ThemeMode.light : ThemeMode.dark,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mode = ref.watch(themeModeProvider);

    // In system mode, follow the effective brightness for the icon.
    final showDarkIcon = mode == ThemeMode.dark ||
        (mode == ThemeMode.system && isDark);

    return IconButton(
      tooltip: showDarkIcon ? 'Switch to light mode' : 'Switch to dark mode',
      onPressed: () => _toggle(showDarkIcon),
      icon: ScaleTransition(
        scale: _scale,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            showDarkIcon
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            key: ValueKey(showDarkIcon),
            color: widget.color ?? context.textPrimaryColor,
          ),
        ),
      ),
    );
  }
}
