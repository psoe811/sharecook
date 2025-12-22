import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';

import '../../../models/shopping_list_item.dart';
import '../services/shopping_list_service.dart';
import '../../../shared/enums/unit.dart';
import '../../../shared/unit_converter.dart';
import '../../../shared/number_utils.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/auth_state.dart';

final shoppingListProvider =
    AsyncNotifierProvider<ShoppingListNotifier, List<ShoppingListItem>>(
  ShoppingListNotifier.new,
);

class ShoppingListNotifier
    extends AsyncNotifier<List<ShoppingListItem>> {
  final ShoppingListService service = ShoppingListService();

  @override
  Future<List<ShoppingListItem>> build() async {
    ref.listen<AsyncValue<AuthState>>(authProvider, (_, next) {
      final auth = next.asData?.value;

      if (auth == null || !auth.isAuthenticated || auth.userId == null) {
        state = const AsyncValue.data([]);
      } else {
        _reload(auth.userId!);
      }
    });

    final auth = ref.read(authProvider).asData?.value;
    if (auth == null || !auth.isAuthenticated || auth.userId == null) {
      return [];
    }

    return service.getItems(auth.userId!);
  }

  Future<void> _reload(String userId) async {
    state = const AsyncValue.loading();
    try {
      final items = await service.getItems(userId);
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // add or merge (with base units)
  Future<void> addOrMerge({
  required String name,
  required double amount,
  required Unit unit,
}) async {
  final auth = ref.read(authProvider).asData?.value;
  if (auth == null || auth.userId == null) return;

  try {
    final current = state.value ?? [];
    final normalized = ShoppingListItem.normalizeName(name);

    final existing = current.firstWhereOrNull(
      (i) =>
          i.normalizedName == normalized &&
          i.unit.category == unit.category &&
          !i.isChecked,
    );

    final addedBase = toBase(amount, unit);

    if (existing != null && unit.isConvertible) {
      final newBase = round1(existing.amountBase + addedBase);

      await service.updateAmount(
        id: existing.id,
        newAmountBase: newBase,
      );
    } else {
      await service.insertItem(
        userId: auth.userId!,
        name: name,
        amountBase: round1(addedBase),
        unit: unit,
      );
    }

    await reload();
  } catch (e, st) {
    state = AsyncValue.error(e, st);
  }
}


  Future<void> toggleChecked(ShoppingListItem item) async {
    final updated = item.copyWith(isChecked: !item.isChecked);

    state = AsyncValue.data([
      for (final i in state.value ?? [])
        if (i.id == item.id) updated else i,
    ]);

    await service.toggleChecked(
      id: item.id,
      value: updated.isChecked,
    );
  }

  Future<void> reload() async {
    final auth = ref.read(authProvider).asData?.value;
    if (auth == null || auth.userId == null) return;

    await _reload(auth.userId!);
  }

  Future<void> deleteItem(String id) async {
    await service.deleteItem(id);
    state = AsyncValue.data(
      (state.value ?? []).where((i) => i.id != id).toList(),
    );
  }

  Future<void> clearAll() async {
    final auth = ref.read(authProvider).asData?.value;
    if (auth == null || auth.userId == null) return;

    await service.clearAll(auth.userId!);
    state = const AsyncValue.data([]);
  }
}
