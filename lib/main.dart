import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/supabase_client.dart';
import 'core/theme.dart';
import 'features/chat/chat_screen.dart';
import 'features/dashboard/dashboard_screen.dart';

const _supabaseUrl = 'https://lnajfiozzecssauewyav.supabase.co';
const _supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxuYWpmaW96emVjc3NhdWV3eWF2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzczMzUxOTYsImV4cCI6MjA5MjkxMTE5Nn0.pErbXg2NJc0qbS_FidEBA257nqukrpgA2BlWdAqMcH4';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');

  await Supabase.initialize(url: _supabaseUrl, anonKey: _supabaseAnonKey);

  if (supabase.auth.currentSession == null) {
    try {
      await supabase.auth.signInAnonymously();
    } catch (e) {
      // Auth failed — app launches in read-only mode.
      debugPrint('Anonymous auth failed: $e');
    }
  }

  runApp(const ProviderScope(child: RivaApp()));
}

class RivaApp extends StatelessWidget {
  const RivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Riva Finance',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _Shell(),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell();

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int _currentIndex = 0;

  static const _screens = <Widget>[
    ChatScreen(),
    DashboardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            activeIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Assistente',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_outline_rounded),
            activeIcon: Icon(Icons.pie_chart_rounded),
            label: 'Dashboard',
          ),
        ],
      ),
    );
  }
}
