import 'package:flutter/material.dart';
import 'footer_desktop.dart';
import 'footer_mobile.dart';

class ResponsiveFooter extends StatelessWidget {
  const ResponsiveFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isDesktop = w >= 900;

    return isDesktop ? const FooterDesktop() : const FooterMobile();
  }
}
