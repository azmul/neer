import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shared page transitions for go_router routes.
///
/// Mirrors the prototype's `@keyframes fade { translateY(8px) → 0 }` —
/// a gentle fade + upward slide on every screen change.
abstract final class AppTransitions {
  static const Duration _duration = Duration(milliseconds: 320);

  /// Fade + subtle slide-up. Used for most pushed screens.
  static CustomTransitionPage<T> fadeUp<T>({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: key,
      transitionDuration: _duration,
      reverseTransitionDuration: const Duration(milliseconds: 240),
      child: child,
      transitionsBuilder: (context, animation, secondary, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.035),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  /// Full-screen modal style (slide up from bottom) — for Call / Article /
  /// Partner overlays that cover the tab bar.
  static CustomTransitionPage<T> modal<T>({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: key,
      transitionDuration: _duration,
      child: child,
      transitionsBuilder: (context, animation, secondary, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.12),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }
}
