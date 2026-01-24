import 'package:flutter/material.dart';
import 'footer_desktop.dart';
import 'footer_mobile.dart';

/// Responsive footer wrapper.
///
/// Selects and renders the appropriate footer layout based on the
/// current screen width:
/// - [FooterDesktop] for large screens
/// - [FooterMobile] for smaller devices
///
/// This widget contains no business logic and only delegates
/// layout responsibility to the respective implementations.
class ResponsiveFooter extends StatelessWidget {
  const ResponsiveFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isDesktop = w >= 900;

    return isDesktop ? const FooterDesktop() : const FooterMobile();
  }
}
