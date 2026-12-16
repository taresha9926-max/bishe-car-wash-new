import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/services/umami_analytics.dart';

void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  group('UmamiAnalytics Service Tests', () {
    test('trackEvent and trackView execute safely without throwing', () {
      expect(() => UmamiAnalytics.trackEvent('test_event', {'role': 'cashier'}), returnsNormally);
      expect(() => UmamiAnalytics.trackView('/cashier', 'Cashier Desk'), returnsNormally);
      expect(() => UmamiAnalytics.trackEvent('simple_event'), returnsNormally);
      expect(() => UmamiAnalytics.trackView('/welcome'), returnsNormally);
    });
  });
}
