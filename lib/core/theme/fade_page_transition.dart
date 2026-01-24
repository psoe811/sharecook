import 'package:flutter/material.dart';

/// Custom page transition builder that creates a simple fade animation.
///
/// This class provides a clean fade-in/fade-out effect for page navigation
/// without any sliding or other motion effects. It's useful for modal dialogs,
/// overlays, or when a subtle transition is preferred over the default slide.
///
/// ## Usage
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     pageTransitionsTheme: PageTransitionsTheme(
///       builders: {
///         TargetPlatform.android: FadePageTransitionsBuilder(),
///         TargetPlatform.iOS: FadePageTransitionsBuilder(),
///       },
///     ),
///   ),
/// )
/// ```
class FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadePageTransitionsBuilder();

  /// Builds a fade transition for page navigation.
  ///
  /// Uses [FadeTransition] with the primary [animation] to create a smooth
  /// opacity change. The child widget fades in when entering and fades out
  /// when exiting.
  ///
  /// [route]: The page route being transitioned
  /// [context]: The build context
  /// [animation]: Primary animation driving the transition (0.0 → 1.0)
  /// [secondaryAnimation]: Animation for the outgoing page (1.0 → 0.0)
  /// [child]: The widget to animate (typically the page content)
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation,
      child: child,
    );
  }
}