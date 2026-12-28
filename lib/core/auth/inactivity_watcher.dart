import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session.dart';

/// Logs the user out after [_timeout] without touch/scroll interaction.
/// Wrap the app navigator with this widget.
class InactivityWatcher extends ConsumerStatefulWidget {
  const InactivityWatcher({super.key, required this.child});

  final Widget child;

  static const _timeout = Duration(minutes: 5);

  @override
  ConsumerState<InactivityWatcher> createState() => _InactivityWatcherState();
}

class _InactivityWatcherState extends ConsumerState<InactivityWatcher> {
  Timer? _timer;

  void _reset() {
    _timer?.cancel();
    _timer = Timer(InactivityWatcher._timeout, _logout);
  }

  Future<void> _logout() async {
    final session = ref.read(sessionProvider).value;
    if (session?.isAuthenticated == true) {
      await ref.read(sessionProvider.notifier).logout();
    }
  }

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      // pointerDown covers taps; pointerMove covers scrolls and drags.
      onPointerDown: (_) => _reset(),
      onPointerMove: (_) => _reset(),
      child: widget.child,
    );
  }
}
