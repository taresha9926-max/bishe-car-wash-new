import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'core/constants/app_constants.dart';
import 'core/constants/app_theme.dart';
import 'features/auth_roles/presentation/screens/role_shell_screen.dart';
import 'features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'features/booking_service/presentation/state/app_state_notifier.dart';
import 'features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/core/widgets/auto_hide_snack_bars.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Custom ErrorWidget builder to guarantee zero white screens on unexpected rendering errors
  ErrorWidget.builder = (FlutterErrorDetails details) {
    debugPrint('Global ErrorWidget captured: ${details.exception}');
    return Material(
      color: const Color(0xFF0F172A),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(PhosphorIconsRegular.carProfile, color: Color(0xFF007791), size: 48),
              const SizedBox(height: 16),
              const Text(
                'BISHE Car Wash Station',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'A temporary display refresh is required.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007791),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  // Soft reset
                },
                icon: const Icon(PhosphorIconsRegular.arrowsClockwise, size: 18),
                label: const Text('Refresh Screen'),
              ),
            ],
          ),
        ),
      ),
    );
  };

  // Fail-Safe: If SUPABASE_URL / ANON_KEY are not configured, show unconfigured screen
  if (!AppConstants.isConfigured) {
    runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: UnconfiguredStationScreen(),
    ));
    return;
  }

  // Clean Architecture Dependency Injection (Live Supabase + Offline Fallback)
  final washRepository = SupabaseWashRepositoryImpl(
    supabaseUrl: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );
  final appStateNotifier = AppStateNotifier(repository: washRepository);

  runApp(BisheCarWashApp(appStateNotifier: appStateNotifier));
}

/// Fall-safe screen displayed when build defines are missing
class UnconfiguredStationScreen extends StatelessWidget {
  const UnconfiguredStationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.redAccent.withValues(alpha: 0.4)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(PhosphorIconsRegular.cloudSlash, color: Colors.redAccent, size: 40),
              ),
              const SizedBox(height: 18),
              const Text(
                'Station Terminal Not Configured',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'This release was launched without required backend environment variables. '
                'For security, hard-coded project credentials have been removed.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white12),
                ),
                child: const Text(
                  'Launch with environment arguments:\n'
                  '--dart-define=SUPABASE_URL=...\n'
                  '--dart-define=SUPABASE_ANON_KEY=...\n\n'
                  'Or run: run_dev.bat for local testing.',
                  style: TextStyle(color: Color(0xFF38BDF8), fontSize: 11.5, fontFamily: 'monospace'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BisheCarWashApp extends StatelessWidget {
  final AppStateNotifier appStateNotifier;

  const BisheCarWashApp({
    super.key,
    required this.appStateNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return AppStateProvider(
      notifier: appStateNotifier,
      child: AnimatedBuilder(
        animation: appStateNotifier,
        builder: (context, _) {
          return MaterialApp(
            title: 'BISHE Car Wash',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            // Messages at the bottom close by themselves (see AutoHideSnackBars).
            builder: (context, child) => AutoHideSnackBars(child: child ?? const SizedBox.shrink()),
            home: const RoleShellScreen(),
          );
        },
      ),
    );
  }
}
