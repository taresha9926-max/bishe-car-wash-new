import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/cashier/presentation/widgets/staff_intake_helpers.dart';

/// Booking washer picker (Cashier and Manager): one tick box per washer, no attendance.
void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  testWidgets('booking picker: one tick box per washer assigns them, no attendance', (tester) async {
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

    // New pay rules: one tick box per washer, no attendance boxes, no "mark all present".
    expect(find.byKey(const ValueKey('washer-mark-all-present')), findsNothing);
    expect(find.byKey(ValueKey('washer-absent-${first.id}')), findsNothing);

    // Ticking assigns the washer to this car; ticking again removes him.
    await tester.ensureVisible(find.byKey(ValueKey('washer-tick-${first.id}')));
    await tester.tap(find.byKey(ValueKey('washer-tick-${first.id}')));
    await tester.pumpAndSettle();
    expect(assigned, {first.id});
    final second = washers[1];
    await tester.ensureVisible(find.byKey(ValueKey('washer-tick-${second.id}')));
    await tester.tap(find.byKey(ValueKey('washer-tick-${second.id}')));
    await tester.pumpAndSettle();
    expect(assigned, {first.id, second.id});
    await tester.tap(find.byKey(ValueKey('washer-tick-${first.id}')));
    await tester.pumpAndSettle();
    expect(assigned, {second.id});
  });
}
