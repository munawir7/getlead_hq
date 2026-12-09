import 'dart:async';

import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';

/// Green success / red error message used across the app.
///
/// By default it is a normal SnackBar at the bottom. With `atTop: true`
/// it slides down from the top as a card (used on Task details, where the
/// status / priority you just changed are near the top of the screen):
///
///   ┃ (✓)  Task updated                     ✕
///   ┃      Status changed to Active
///
/// [title] is the bold first line of the top card; without it the
/// [message] is shown alone.
abstract final class AppSnackBar {
  static const Duration _duration = Duration(seconds: 3);

  static void show(
    BuildContext context,
    String message, {
    String? title,
    bool isError = false,
    bool atTop = false,
  }) {
    if (atTop) {
      _TopMessage.show(context, title: title, message: message, isError: isError);
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: _duration,
          backgroundColor: isError ? AppColors.overdueBg : AppColors.completedBg,
          content: Text(
            title == null ? message : '$title. $message',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isError ? AppColors.overdueText : AppColors.completedText,
            ),
          ),
        ),
      );
  }
}

/// The top card. Only one is shown at a time; a new one replaces it.
/// Closes by itself, or with ✕, a tap, or a swipe up.
class _TopMessage extends StatefulWidget {
  static OverlayEntry? _current;

  final String? title;
  final String message;
  final bool isError;
  final VoidCallback onClosed;

  const _TopMessage({
    required this.title,
    required this.message,
    required this.isError,
    required this.onClosed,
  });

  static void show(
    BuildContext context, {
    required String? title,
    required String message,
    required bool isError,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    // A bottom SnackBar should not show at the same time.
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    _remove();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _TopMessage(
        title: title,
        message: message,
        isError: isError,
        onClosed: () {
          if (_current == entry) _remove();
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  static void _remove() {
    _current?.remove();
    _current = null;
  }

  @override
  State<_TopMessage> createState() => _TopMessageState();
}

class _TopMessageState extends State<_TopMessage> with SingleTickerProviderStateMixin {
  static const double _radius = 14;
  static const double _accentWidth = 4;
  static const double _iconCircle = 36;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    reverseDuration: const Duration(milliseconds: 200),
  )..forward();
  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppSnackBar._duration, _close);
  }

  Future<void> _close() async {
    if (_closing) return;
    _closing = true;
    _timer?.cancel();
    if (mounted) await _controller.reverse();
    widget.onClosed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.isError ? AppColors.error : AppColors.success;
    final tint = widget.isError ? AppColors.overdueBg : AppColors.completedBg;
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight + 8;
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final title = widget.title;

    return Positioned(
      top: top,
      left: AppSizes.gridSpacing + 4,
      right: AppSizes.gridSpacing + 4,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, -0.5), end: Offset.zero).animate(animation),
        child: FadeTransition(
          opacity: animation,
          child: Dismissible(
            key: const ValueKey('top-message'),
            direction: DismissDirection.up,
            onDismissed: (_) {
              _timer?.cancel();
              _closing = true;
              widget.onClosed();
            },
            child: Semantics(
              liveRegion: true,
              container: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(_radius),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(color: Color(0x1F0F172A), blurRadius: 24, offset: Offset(0, 8)),
                    BoxShadow(color: Color(0x0D0F172A), blurRadius: 4, offset: Offset(0, 1)),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_radius),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: _close,
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(width: _accentWidth, color: accent),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: _iconCircle,
                                      height: _iconCircle,
                                      decoration: BoxDecoration(
                                        color: tint,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        widget.isError
                                            ? Icons.error_outline_rounded
                                            : Icons.check_rounded,
                                        size: 20,
                                        color: accent,
                                      ),
                                    ),
                                    AppGap.w12,
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (title != null) ...[
                                            Text(
                                              title,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.dark,
                                              ),
                                            ),
                                            AppGap.h2,
                                          ],
                                          Text(
                                            widget.message,
                                            style: TextStyle(
                                              fontSize: 13,
                                              height: 1.35,
                                              fontWeight: title == null
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: title == null
                                                  ? AppColors.dark
                                                  : AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: _close,
                                      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
