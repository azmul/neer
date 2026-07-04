import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lab_test.dart';
import 'data_providers.dart';

/// Selection state for the Tests booking screen.
class TestsState {
  const TestsState({required this.selectedIds, this.homeCollection = false});

  final Set<String> selectedIds;
  final bool homeCollection;

  int get count => selectedIds.length;

  bool isSelected(String id) => selectedIds.contains(id);

  /// Sum of the prices of every selected test within [tests].
  int total(List<LabTest> tests) => tests
      .where((t) => selectedIds.contains(t.id))
      .fold(0, (sum, t) => sum + t.price);

  TestsState copyWith({Set<String>? selectedIds, bool? homeCollection}) =>
      TestsState(
        selectedIds: selectedIds ?? this.selectedIds,
        homeCollection: homeCollection ?? this.homeCollection,
      );
}

/// Drives test multi-select + home-collection toggle.
///
/// Default selection is derived from the fetched tests ([testsListProvider]):
/// the notifier rebuilds once they resolve, pre-selecting those flagged
/// `defaultSelected`.
class TestsNotifier extends Notifier<TestsState> {
  @override
  TestsState build() {
    final tests = ref.watch(testsListProvider).valueOrNull ?? const [];
    return TestsState(
      selectedIds:
          tests.where((t) => t.defaultSelected).map((t) => t.id).toSet(),
    );
  }

  void toggle(String id) {
    final next = {...state.selectedIds};
    next.contains(id) ? next.remove(id) : next.add(id);
    state = state.copyWith(selectedIds: next);
  }

  void toggleHomeCollection() =>
      state = state.copyWith(homeCollection: !state.homeCollection);
}

final testsProvider =
    NotifierProvider<TestsNotifier, TestsState>(TestsNotifier.new);
