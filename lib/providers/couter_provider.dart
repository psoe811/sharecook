import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Test placeholder notifier
class CounterNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    return 0;
  }

  Future<void> increment() async {
    state = const AsyncValue.loading();
    try {
      final current = state.value ?? 0;
      state = AsyncValue.data(current + 1);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final counterProvider = AsyncNotifierProvider<CounterNotifier, int>(CounterNotifier.new);