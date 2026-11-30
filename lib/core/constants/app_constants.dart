/// System-wide constants for BISHE Car Wash Service
class AppConstants {
  AppConstants._();

  static const String appName = 'BISHE Car Wash';
  static const String appTagline = 'Premier Auto Care in Bishoftu, Oromia';
  static const String appLocation = 'Bishoftu (Debre Zeyit), Oromia, Ethiopia';

  // Currency
  static const String currencyCode = 'ETB';
  static const String currencySymbol = 'Br'; // Ethiopian Birr

  // Station Capacity Specifications
  static const int totalStationBays = 2; // Bay 1 & Bay 2
  static const int totalMobileVans = 1;  // At-Home Mobile Van

  // Commission default
  static const double defaultCommissionRate = 0.15; // 15% commission per wash

  // Station GPS & Contact
  static const String stationName = 'BISHE CAR WASH service';
  static const String stationGpsCoordinates = '8°44\'57.2"N 38°58\'02.4"E';
  static const String stationGpsDecimal = '8.749222, 38.967333';
  static const String googleMapsLocationUrl = 'https://www.google.com/maps/search/?api=1&query=8%C2%B044%2757.2%22N+38%C2%B058%2702.4%22E';
  static const String stationPhoneNumber = '0910046553';
  static const String stationPhoneNumberSecondary = '0983948888';

  // Supabase Backend Configuration via --dart-define at build time (Zero Secrets in Code)
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static bool get isConfigured => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  // Bishoftu Popular Service Areas for Mobile Van
  static const List<String> bishoftuAreas = [
    'Bishoftu City Center (Kebele 01)',
    'Lake Babogaya Area',
    'Lake Bishoftu Resort Corridor',
    'Kuriftu Area (Kebele 04)',
    'Lake Hora Ras Side',
    'Meda Welabu Area',
    'Addis-Bishoftu Expressway Gate',
    'Industrial Park Road',
  ];
}
