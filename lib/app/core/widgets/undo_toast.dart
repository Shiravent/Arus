import 'dart:async';

import 'package:flutter/material.dart';

class UndoToast {
  static OverlayEntry? _entry;

  static void show(
    BuildContext context, {
    required String message,
    required VoidCallback onUndo,
    String actionLabel = 'Undo',
    Duration duration = const Duration(seconds: 4),
  }) {
    // Hapus notifikasi sebelumnya kalau masih tampil
    _entry?.remove();
    _entry = null;

    final overlay = Overlay.of(context);
    late final OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => _UndoToastWidget(
        message: message,
        actionLabel: actionLabel,
        duration: duration,
        onUndo: onUndo,
        onClosed: () {
          entry.remove();
          if (_entry == entry) _entry = null;
        },
      ),
    );

    _entry = entry;
    overlay.insert(entry);
  }
}

class _UndoToastWidget extends StatefulWidget {
  const _UndoToastWidget({
    required this.message,
    required this.actionLabel,
    required this.duration,
    required this.onUndo,
    required this.onClosed,
  });

  final String message;
  final String actionLabel;
  final Duration duration;
  final VoidCallback onUndo;
  final VoidCallback onClosed;

  @override
  State<_UndoToastWidget> createState() => _UndoToastWidgetState();
}

class _UndoToastWidgetState extends State<_UndoToastWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offset;

  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _offset = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        );

    _controller.forward();
    _timer = Timer(widget.duration, _close);
  }

  Future<void> _close() async {
    if (_closing) return;
    _closing = true;
    _timer?.cancel();
    if (mounted) await _controller.reverse();
    widget.onClosed();
  }

  void _handleUndo() {
    if (_closing) return;
    widget.onUndo();
    _close();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Positioned(
      left: 16,
      right: 16,
      bottom: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SlideTransition(
            position: _offset,
            child: Material(
              color: scheme.inverseSurface,
              elevation: 6,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.only(left: 16, right: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          widget.message,
                          style: TextStyle(color: scheme.onInverseSurface),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _handleUndo,
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.inversePrimary,
                      ),
                      child: Text(widget.actionLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
