import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/commission_logs_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/staff_management_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/supply_recipes_screen.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/cashier/presentation/screens/bank_deposit_dialog.dart';
import 'package:bishe_car_wash/features/cashier/presentation/screens/petty_cash_dialog.dart';
import 'package:bishe_car_wash/features/cashier/presentation/screens/phone_booking_dialog.dart';
import 'package:bishe_car_wash/features/customer/presentation/screens/booking_history_screen.dart';

/// The screens that had few tests open without errors, on a phone-sized and a laptop-sized screen.
void main() {
  late AppStateNotifier s;
  setUp(() async {
    s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
  });

  final screens = <String, (UserRole, Widget Function())>{
    'Booking history': (UserRole.customer, () => const BookingHistoryScreen()),
    'Bank deposit': (UserRole.cashier, () => const BankDepositDialog()),
    'Petty cash': (UserRole.cashier, () => const PettyCashDialog()),
    'Phone booking': (UserRole.cashier, () => const PhoneBookingDialog()),
    'Supply recipes': (UserRole.admin, () => const SupplyRecipesScreen()),
    'Staff management': (UserRole.admin, () => const StaffManagementScreen()),
    'Commission logs': (UserRole.admin, () => const CommissionLogsScreen()),
  };

  for (final size in const [Size(390, 844), Size(1280, 900)]) {
    for (final e in screens.entries) {
      testWidgets('${e.key} opens without errors (${size.width.toInt()} wide)', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        s.switchRole(e.value.$1);
        await tester.pumpWidget(AppStateProvider(
          notifier: s,
          child: MaterialApp(theme: AppTheme.lightTheme, home: Scaffold(body: e.value.$2())),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
