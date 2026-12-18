import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Live test 18 Dec: the customer SMS was cut at "&" (service "Body Hand Wash with Shampoo &
/// Fiber Towel", and "BOOK ONLINE & FEEDBACK:" before the app link).
void main() {
  test('the text handed to the SMS app has no "&" or "#" and keeps the app link', () {
    const msg = 'Dear Tare, car wash (Body Hand Wash with Shampoo & Fiber Towel, AA12345) is ready. '
        'Pay ETB 500.00.\n\nBOOK ONLINE & FEEDBACK:\n${AppStateNotifier.webAppUrl}';
    final safe = AppStateNotifier.smsSafeText(msg);
    expect(safe, isNot(contains('&')));
    expect(safe, contains('Shampoo and Fiber Towel, AA12345) is ready'));
    expect(safe, contains('BOOK ONLINE and FEEDBACK:\nhttps://bishecarwash.vercel.app'));
    // The whole message survives the encoding the app uses for sms: links.
    final uri = Uri.parse('sms:0911000000?body=${Uri.encodeComponent(safe)}');
    expect(uri.queryParameters['body'], safe);
    expect(AppStateNotifier.smsSafeText('Bay #2'), 'Bay No. 2');
  });
}
