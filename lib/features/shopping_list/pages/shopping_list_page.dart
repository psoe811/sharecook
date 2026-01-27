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

/// The main shopping list page that displays and manages user's shopping items.
///
/// This page provides a complete shopping list management interface with:
/// - Authentication-gated access (users must be logged in)
/// - Responsive layout for desktop and mobile
/// - Shopping item display, addition, and removal
/// - List sharing capabilities
/// - Bulk actions (clear all)
/// - Integration with application navigation and theming
///
/// The page adapts its layout based on screen size:
/// - Desktop: Wide layout with side navigation
/// - Mobile: App bar with drawer navigation
///
/// Authentication is required to view and manage the shopping list.
/// Non-authenticated users see an authentication prompt.
///
/// Example navigation:
/// ```dart
/// Navigator.pushNamed(context, '/shopping-list');
/// ```
class ShoppingListPage extends ConsumerWidget {
  /// Creates a [ShoppingListPage] widget.
  ///
  /// The [key] parameter is forwarded to the superclass constructor.
  const ShoppingListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Determine current theme for responsive navigation logo
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    
    // Build responsive navigation based on screen size
    final nav = ResponsiveNav.build(
      context,
      ref,
      isDarkTheme
      ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
      : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    // Watch authentication state
    final authAsync = ref.watch(authProvider);

    // Determine content based on authentication state
    Widget content;

    if (authAsync.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (authAsync.hasError ||
        !(authAsync.asData?.value.isAuthenticated ?? false)) {
      // Not authenticated - show auth prompt
      content = const AuthRequired(
        message: 'Bitte melde dich an, um deine Einkaufsliste zu sehen.',
      );
    } else {
      // Authenticated - show shopping list content
      content = _ShoppingListContent();
    }

    // Desktop layout
    if (nav.isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            // Desktop navigation bar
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
                  // Non-authenticated desktop layout
                  : AuthPageWrapper(
                      child: content, 
                    ),
            ),
          ],
        ),
      );
    }

    // Mobile layout
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: content is AuthRequired
      // Non-authenticated mobile layout
        ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30), 
          child: AuthPageWrapper(child: content),
        )
        // Authenticated mobile layout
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

/// A private widget that displays the shopping list content for authenticated users.
///
/// This widget contains the main shopping list interface including:
/// - Page header
/// - Action buttons (clear, share)
/// - Shopping list card with items
/// - Form for adding new items
///
/// It manages the shopping list state through Riverpod providers
/// and handles user interactions like sharing and clearing.
class _ShoppingListContent extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Page title
        PageHeader(title: 'Einkaufsliste'),
        const SizedBox(height: 16),

         // Action buttons (clear, share)
        ShoppingListActions(
          onClear: () {
            ref.read(shoppingListProvider.notifier).clearAll();
          },
          onShare: () {
            final state = ref.read(shoppingListProvider);

            state.when(
              data: (items) {
                // Check if list is empty
                if (items.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Die Einkaufsliste ist leer'),
                    ),
                  );
                  return;
                }

                // Generate shareable text
                final text = buildShoppingListShareText(items);

                // Share using device's native sharing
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

        // Shopping list items card
        Center(child: ShoppingListCard()),

        const SizedBox(height: 24),

        // Form for adding new items
        const ShoppingListAddForm(),

        const SizedBox(height: 40),
      ],
    );
  }
}
