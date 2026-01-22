import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../utils/shopping_list_share.dart';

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
import '../../../shared/widgets/footer/responsive_footer.dart';

class ShoppingListPage extends ConsumerWidget {
  const ShoppingListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final nav = ResponsiveNav.build(
      context,
      ref,
      isDarkTheme
      ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
      : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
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
        body: Column(
          children: [
            nav.widget,
            Expanded(
              child: authAsync.value?.isAuthenticated == true
                  ? SingleChildScrollView(
                      child: Column(
                        children: [
                          Padding(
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
                          const ResponsiveFooter(),
                        ]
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
      body: content is AuthRequired
        ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30), 
          child: AuthPageWrapper(child: content),
        )
        : SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: content,
                ),
                const SizedBox(height: 50),
                const ResponsiveFooter(),
              ],
            ), 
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
            final state = ref.read(shoppingListProvider);

            state.when(
              data: (items) {
                if (items.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Die Einkaufsliste ist leer'),
                    ),
                  );
                  return;
                }

                final text = buildShoppingListShareText(items);

                SharePlus.instance.share(
                  ShareParams(
                    text: text,
                    subject: 'Meine Einkaufsliste 🛒',
                  ),
                );
              },
              loading: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Einkaufsliste wird geladen…'),
                  ),
                );
              },
              error: (_, _) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Fehler beim Teilen der Einkaufsliste'),
                  ),
                );
              },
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
