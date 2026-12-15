import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'pages/acervo_page.dart';
import 'pages/documentos_page.dart';
import 'pages/resumo_page.dart';
import 'pages/treinos_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  runApp(const AcervoHabitusApp());
}

class AcervoHabitusApp extends StatelessWidget {
  const AcervoHabitusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Acervo & Habitus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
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
      const AcervoPage(),
      const DocumentosPage(),
      const TreinosPage(),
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
            icon: Icon(Icons.dashboard_rounded),
            label: 'Resumo',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_rounded),
            label: 'Meu Acervo',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_copy_rounded),
            label: 'Documentos',
          ),
          NavigationDestination(
            icon: Icon(Icons.track_changes_rounded),
            label: 'Treinos',
          ),
        ],
      ),
    );
  }
}
