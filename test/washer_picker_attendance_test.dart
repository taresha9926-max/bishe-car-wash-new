import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/cashier/presentation/widgets/staff_intake_helpers.dart';

/// Booking washer picker (Cashier and Manager): assign washers and mark attendance in one list.
void main() {
  testWidgets('same list assigns washers, marks absent and marks all present', (tester) async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    final washers = state.availableWashers;
    expect(washers.length, greaterThanOrEqualTo(2));
    final first = washers.first;

    var assigned = <String>{};
    await tester.pumpWidget(
      AppStateProvider(
        notifier: state,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Builder(
                builder: (context) {
                  final s = AppStateProvider.of(context);
                  return StatefulBuilder(
                    builder: (context, setState) => StaffWasherPickerCard(
                      state: s,
                      washers: s.availableWashers,
                      selectedWasherIds: assigned,
                      onChanged: (list) => setState(() => assigned = list.map((w) => w.id).toSet()),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Mark-all and one Absent box per washer are in the same card.
    expect(find.byKey(const ValueKey('washer-mark-all-present')), findsOneWidget);
    expect(find.byKey(ValueKey('washer-absent-${first.id}')), findsOneWidget);

    // Mark the first washer absent (right box).
    expect(state.isWasherPresentToday(first.id), isTrue);
    await tester.ensureVisible(find.byKey(ValueKey('washer-absent-${first.id}')));
    await tester.tap(find.byKey(ValueKey('washer-absent-${first.id}')));
    await tester.pumpAndSettle();
    expect(state.isWasherPresentToday(first.id), isFalse);

    // Assigning him for this car (left box) marks him present: only washers at work can be assigned.
    await tester.ensureVisible(find.byKey(ValueKey('washer-tick-${first.id}')));
    await tester.tap(find.byKey(ValueKey('washer-tick-${first.id}')));
    await tester.pumpAndSettle();
    expect(assigned, {first.id});
    expect(state.isWasherPresentToday(first.id), isTrue);

    // While assigned, his Absent box is disabled.
    await tester.ensureVisible(find.byKey(ValueKey('washer-absent-${first.id}')));
    await tester.tap(find.byKey(ValueKey('washer-absent-${first.id}')));
    await tester.pumpAndSettle();
    expect(state.isWasherPresentToday(first.id), isTrue);

    // Another, unassigned washer can still be marked absent.
    final second = washers[1];
    await tester.ensureVisible(find.byKey(ValueKey('washer-absent-${second.id}')));
    await tester.tap(find.byKey(ValueKey('washer-absent-${second.id}')));
    await tester.pumpAndSettle();
    expect(state.isWasherPresentToday(second.id), isFalse);

    // Mark all present brings everyone back.
    await tester.ensureVisible(find.byKey(const ValueKey('washer-mark-all-present')));
    await tester.tap(find.byKey(const ValueKey('washer-mark-all-present')));
    await tester.pumpAndSettle();
    for (final w in washers) {
      expect(state.isWasherPresentToday(w.id), isTrue);
    }
  });
}
