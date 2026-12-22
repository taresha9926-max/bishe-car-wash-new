import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/cashier/presentation/screens/daily_closing_dialog.dart';

/// The daily closing's washers & tips section has both buttons: print the tips sheet,
/// and upload the signed photo & pay (Cashier and Manager closings).
void main() {
  final original = FinancialTotalsService.payRulesV2From;
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2000));
  tearDown(() => FinancialTotalsService.payRulesV2From = original);

  for (final manager in [false, true]) {
    testWidgets('${manager ? 'Manager' : 'Cashier'} closing shows print and upload & pay for unpaid tips', (tester) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final s = AppStateNotifier(repository: WashRepositoryImpl());
      await s.loadData();
      s.switchRole(manager ? UserRole.manager : UserRole.cashier);
      final washer = s.availableWashers.first.id;
      final b = await s.registerWalkIn(
        licensePlate: 'TIP-1', customerPhone: '0911000099', carType: CarType.automobile,
        package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 500, assignedWasherIds: [washer],
      );
      await s.setTipRecipients(b.id, [washer]);
      await s.processPayment(bookingId: b.id, method: PaymentMethod.telebirr, amount: 500, tipAmount: 100, paidToPhone: 'brighten');
      expect(s.unpaidTipsByWasher(manager ? 'manager' : 'cashier'), isNotEmpty);

      await tester.pumpWidget(
        AppStateProvider(
          notifier: s,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(body: DailyClosingDialog(isManagerClosing: manager)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('closing_tips_print')), findsOneWidget);
      expect(find.byKey(const ValueKey('closing_tips_mark_paid')), findsOneWidget);
    });
  }
}
