import 'package:flutter/material.dart';

/// Simple overlay toast. Usage: showToast(context, 'Saved', success: true);
void showToast(
  BuildContext context,
  String message, {
  bool success = true,
  Duration duration = const Duration(seconds: 2),
}) {
  final overlay = Overlay.of(context);

  final backgroundColor = success
      ? const Color(0xFFDFF7E5)
      : const Color(0xFFFFE5E5);
  final textColor = success ? const Color(0xFF145214) : const Color(0xFF7F1D1D);

  final entry = OverlayEntry(
    builder: (context) => Positioned(
      bottom: 80,
      left: 24,
      right: 24,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);
  Future.delayed(duration, () {
    try {
      entry.remove();
    } catch (_) {}
  });
}
