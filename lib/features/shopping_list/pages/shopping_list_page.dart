import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';

import '../../../providers/auth_provider.dart';
import '../providers/shopping_list_provider.dart';

import '../widgets/shopping_list_actions.dart';
import '../widgets/shopping_list_card.dart';
import '../widgets/shopping_list_add_form.dart';
import '../../auth/widgets/auth_required.dart';
import '../../auth/widgets/auth_page_wrapper.dart';
import '../../../shared/widgets/page_header.dart';

class ShoppingListPage extends ConsumerWidget {
  const ShoppingListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final authAsync = ref.watch(authProvider);

    Widget content;

    if (authAsync.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (authAsync.hasError ||
        !(authAsync.asData?.value.isAuthenticated ?? false)) {
      // Not authenticated 
      content = const AuthRequired(
        message: 'Bitte melde dich an, um deine Einkaufsliste zu sehen.',
      );
    } else {
      // Authenticated
      content = _ShoppingListContent();
    }

    // desktop
    if (nav.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            nav.widget,
            Expanded(
              child: authAsync.value?.isAuthenticated == true
                  ? SingleChildScrollView(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: 100,
                            right: 100,
                            bottom: 100,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1920),
                            child: content,
                          ),
                        ),
                      ),
                    )
                  : AuthPageWrapper(
                      child: content, 
                    ),
            ),
          ],
        ),
      );
    }

    // mobile
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      backgroundColor: Colors.white,
      body: content is AuthRequired
        ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30), 
          child: AuthPageWrapper(child: content),
        )
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: content,
          ),
    );
  }
}

class _ShoppingListContent extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(title: 'Einkaufsliste'),
        const SizedBox(height: 16),

        ShoppingListActions(
          onClear: () {
            ref.read(shoppingListProvider.notifier).clearAll();
          },
          onShare: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Teilen kommt bald'),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        // List card
        Center(child: ShoppingListCard()),

        const SizedBox(height: 24),

        // add form
        const ShoppingListAddForm(),

        const SizedBox(height: 40),
      ],
    );
  }
}
