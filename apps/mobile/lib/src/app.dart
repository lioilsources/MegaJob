import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_localizations.dart';
import 'calendar_screen.dart';
import 'coordinator.dart';
import 'customer_screens.dart';
import 'login_screen.dart';
import 'outbox.dart';
import 'privacy_screen.dart';
import 'session.dart';
import 'today_screen.dart';

/// Palette of the MegaJob sketches (web plan 5.1).
class Palette {
  static const primary = Color(0xFF2F6FED);
  static const warn = Color(0xFFD97706);
  static const ok = Color(0xFF2E9E5B);
  static const muted = Color(0xFF8A8A8E);
  static const fill = Color(0xFFF2F2F4);
}

class MegaJobApp extends ConsumerWidget {
  const MegaJobApp({super.key, this.locale});

  /// Fixed language (tests); null follows the device.
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authSessionProvider) != null;
    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appName,
      theme: ThemeData(colorSchemeSeed: Palette.primary, useMaterial3: true),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: signedIn ? const HomeShell() : const LoginScreen(),
    );
  }
}

/// R02 Dnes · R08 Kalendář · Nástěnka (coordinators only) · Zakázky (the
/// customer's jobs, plan 10) · R10 Soukromí.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _tab = 0;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    // The queue loads and sends what waits; back in the app it tries again (A3).
    ref.read(outboxProvider);
    _life = AppLifecycleListener(onResume: () => ref.read(outboxProvider.notifier).flush());
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final coordinator = ref.watch(managedWorkspacesProvider).value?.isNotEmpty ?? false;
    final tabs = <(Widget, NavigationDestination)>[
      (const TodayScreen(), NavigationDestination(icon: const Icon(Icons.today), label: t.tabToday)),
      (const CalendarScreen(), NavigationDestination(icon: const Icon(Icons.calendar_view_week), label: t.tabCalendar)),
      if (coordinator)
        (const BoardScreen(), NavigationDestination(icon: const Icon(Icons.dashboard), label: t.tabBoard)),
      (const JobsScreen(), NavigationDestination(icon: const Icon(Icons.home_work), label: t.tabJobs)),
      (const PrivacyScreen(), NavigationDestination(icon: const Icon(Icons.person), label: t.tabMe)),
    ];
    final tab = _tab.clamp(0, tabs.length - 1);
    return Scaffold(
      body: SafeArea(child: tabs[tab].$1),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [for (final x in tabs) x.$2],
      ),
    );
  }
}
