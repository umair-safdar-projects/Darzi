import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';

enum AppNotifyType { success, error, info, warning }

class AppNotifier {
  AppNotifier._();

  static OverlayEntry? _entry;
  static Timer? _timer;

  static void success(String title, [String? message, Duration duration = const Duration(seconds: 2)]) {
    show(title: title, message: message, type: AppNotifyType.success, duration: duration);
  }

  static void error(String title, [String? message, Duration duration = const Duration(seconds: 3)]) {
    show(title: title, message: message, type: AppNotifyType.error, duration: duration);
  }

  static void info(String title, [String? message, Duration duration = const Duration(seconds: 2)]) {
    show(title: title, message: message, type: AppNotifyType.info, duration: duration);
  }

  static void warning(String title, [String? message, Duration duration = const Duration(seconds: 2)]) {
    show(title: title, message: message, type: AppNotifyType.warning, duration: duration);
  }

  static OverlayState? _overlayState() {
    final rootOverlay = Get.key.currentState?.overlay;
    if (rootOverlay != null && rootOverlay.mounted) return rootOverlay;

    final contexts = [Get.overlayContext, Get.context];
    for (final context in contexts) {
      if (context == null) continue;
      final overlay = Overlay.maybeOf(context, rootOverlay: true);
      if (overlay != null && overlay.mounted) return overlay;
    }

    return null;
  }

  static void show({
    required String title,
    String? message,
    AppNotifyType type = AppNotifyType.info,
    Duration duration = const Duration(seconds: 2),
  }) {
    final overlay = _overlayState();
    if (overlay == null) {
      debugPrint('[AppNotifier] Overlay not available for: $title');
      return;
    }

    hide();

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _TopNotificationBanner(
        title: title,
        message: message,
        type: type,
        onDismiss: () {
          if (_entry == entry) {
            entry.remove();
            _entry = null;
          }
        },
      ),
    );

    _entry = entry;
    overlay.insert(entry);

    _timer = Timer(duration, hide);
  }

  static void hide() {
    _timer?.cancel();
    _timer = null;
    final entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }
}

class _TopNotificationBanner extends StatefulWidget {
  const _TopNotificationBanner({
    required this.title,
    required this.message,
    required this.type,
    required this.onDismiss,
  });

  final String title;
  final String? message;
  final AppNotifyType type;
  final VoidCallback onDismiss;

  @override
  State<_TopNotificationBanner> createState() => _TopNotificationBannerState();
}

class _TopNotificationBannerState extends State<_TopNotificationBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _slide = Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismiss();
  }

  _NotifyStyle get _style {
    switch (widget.type) {
      case AppNotifyType.success:
        return const _NotifyStyle(
          accent: AppColors.success,
          surface: AppColors.successLight,
          icon: Icons.check_circle_rounded,
        );
      case AppNotifyType.error:
        return const _NotifyStyle(
          accent: AppColors.danger,
          surface: AppColors.dangerLight,
          icon: Icons.error_outline_rounded,
        );
      case AppNotifyType.warning:
        return const _NotifyStyle(
          accent: AppColors.warning,
          surface: AppColors.warningLight,
          icon: Icons.warning_amber_rounded,
        );
      case AppNotifyType.info:
        return const _NotifyStyle(
          accent: AppColors.primary,
          surface: AppColors.primarySurface,
          icon: Icons.info_outline_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _style;
    final topPadding = MediaQuery.of(context).padding.top;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _fade,
          child: Material(
            color: Colors.transparent,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 0),
              child: GestureDetector(
                onTap: _dismiss,
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) < 0) _dismiss();
                },
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(width: 4, color: style.accent),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: style.surface,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(style.icon, color: style.accent, size: 18),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          widget.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (widget.message != null && widget.message!.trim().isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            widget.message!,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                              height: 1.25,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                    onPressed: _dismiss,
                                    icon: const Icon(Icons.close, size: 16, color: AppColors.textMuted),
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
    );
  }
}

class _NotifyStyle {
  const _NotifyStyle({
    required this.accent,
    required this.surface,
    required this.icon,
  });

  final Color accent;
  final Color surface;
  final IconData icon;
}
