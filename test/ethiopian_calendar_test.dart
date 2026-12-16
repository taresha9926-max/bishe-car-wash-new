import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/core/utils/ethiopian_calendar.dart';
import 'package:bishe_car_wash/features/admin/domain/models/salary_payment.dart';

/// Ethiopian calendar: conversion, names, and pay months (1st–30th, Pagume in Nehase).
void main() {
  tearDown(() {
    DateFormatter.useEthiopian = true;
    DateFormatter.lang = 'EN';
  });

  test('known dates convert both ways', () {
    final cases = <DateTime, EthDate>{
      DateTime(2026, 12, 16): const EthDate(2019, 4, 7), // ታኅሣሥ 7, 2019 (Wednesday)
      DateTime(2025, 9, 11): const EthDate(2018, 1, 1),
      DateTime(2023, 9, 12): const EthDate(2016, 1, 1),
      DateTime(2027, 9, 11): const EthDate(2019, 13, 6), // Pagume 6 (leap year)
      DateTime(2027, 9, 12): const EthDate(2020, 1, 1),
      DateTime(2027, 1, 7): const EthDate(2019, 4, 29), // Genna
      DateTime(2000, 1, 1): const EthDate(1992, 4, 22),
    };
    cases.forEach((g, e) {
      expect(EthiopianCalendar.fromGregorian(g), e, reason: '$g');
      expect(EthiopianCalendar.toGregorian(e), g, reason: '$e');
    });
  });

  test('every day of 10 years round-trips', () {
    var d = DateTime(2024, 1, 1);
    for (var i = 0; i < 3653; i++) {
      final g = DateTime(d.year, d.month, d.day + i);
      expect(EthiopianCalendar.toGregorian(EthiopianCalendar.fromGregorian(g)), g);
    }
  });

  test('Amharic date with weekday: ታኅሣሥ 7, 2019 (ረቡዕ)', () {
    expect(EthiopianCalendar.formatDate(DateTime(2026, 12, 16), 'AM'), 'ታኅሣሥ 7, 2019 (ረቡዕ)');
    DateFormatter.lang = 'AM';
    expect(DateFormatter.formatShortDate(DateTime(2026, 12, 16)), 'ታኅሣሥ 7 (ረቡዕ)');
    DateFormatter.useEthiopian = false;
    expect(DateFormatter.formatDate(DateTime(2026, 12, 16)), '16 Dec, 2026');
  });

  test('pay months: Tahsas 1–30; Nehase runs to the end of Pagume', () {
    final today = DateTime(2026, 12, 16);
    expect(EthiopianCalendar.payMonthStart(today), DateTime(2026, 12, 10)); // ታኅሣሥ 1
    expect(EthiopianCalendar.payMonthEnd(today), DateTime(2027, 1, 8)); // ታኅሣሥ 30
    expect(EthiopianCalendar.isSinglePayMonth(DateTime(2026, 12, 10), DateTime(2027, 1, 8)), isTrue);
    expect(EthiopianCalendar.shiftPayMonth(today, -1), DateTime(2026, 11, 10)); // ኅዳር 1
    // Nehase 2019 + Pagume (6 days, leap year): 7 Aug 2027 .. 11 Sep 2027.
    final pagume = DateTime(2027, 9, 9);
    expect(EthiopianCalendar.payMonthStart(pagume), DateTime(2027, 8, 7));
    expect(EthiopianCalendar.payMonthEnd(pagume), DateTime(2027, 9, 11));
    expect(EthiopianCalendar.shiftPayMonth(pagume, 1), DateTime(2027, 9, 12)); // መስከረም 1, 2020
    expect(EthiopianCalendar.payMonthsBetween(DateTime(2026, 12, 10), DateTime(2027, 2, 1)), 2); // ታኅሣሥ and ጥር
    // Salaries are recorded per pay month.
    expect(SalaryPayment.monthStart(today), DateTime(2026, 12, 10));
  });
}
