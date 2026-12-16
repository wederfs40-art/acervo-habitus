import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/database_helper.dart';
import 'pages/acervo_page.dart';
import 'pages/auth_gate_page.dart';
import 'pages/documentos_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/perfil_page.dart';
import 'pages/resumo_page.dart';
import 'pages/treinos_page.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  await ThemeController.init();
  runApp(const AcervoHabitusApp());
}

class AcervoHabitusApp extends StatelessWidget {
  const AcervoHabitusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, mode, _) => ValueListenableBuilder<AppBackgroundPreset>(
        valueListenable: ThemeController.background,
        builder: (context, bgPreset, _) {
          final grad = ThemeController.currentGradient();
          return MaterialApp(
            title: 'Acervo & Habitus',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light().copyWith(
              scaffoldBackgroundColor:
                  grad != null ? Colors.transparent : null,
            ),
            darkTheme: AppTheme.dark().copyWith(
              scaffoldBackgroundColor:
                  grad != null ? Colors.transparent : null,
            ),
            themeMode: mode,
            builder: (context, child) {
              if (grad == null || child == null) {
                return child ?? const SizedBox.shrink();
              }
              return DecoratedBox(
                decoration: BoxDecoration(gradient: grad),
                child: child,
              );
            },
            home: const AuthGatePage(child: _RootGate()),
          );
        },
      ),
    );
  }
}

class _RootGate extends StatefulWidget {
  const _RootGate();

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  bool _checking = true;
  bool _hasProfile = false;

  @override
  void initState() {
    super.initState();
    _checkProfile();
  }

  Future<void> _checkProfile() async {
    final profile = await DatabaseHelper.instance.getProfile();
    if (!mounted) return;
    setState(() {
      _hasProfile = profile != null;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!_hasProfile) {
      return OnboardingPage(
        onCompleted: () => setState(() => _hasProfile = true),
      );
    }
    return const AppShell();
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ResumoPage(onNavigateTab: _onTabSelected),
      const TreinosPage(),
      const AcervoPage(),
      const DocumentosPage(),
      const PerfilPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_rounded),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.track_changes_rounded),
            label: 'Habitualidade',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_rounded),
            label: 'Acervo',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_copy_rounded),
            label: 'Documentos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
