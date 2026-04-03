import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/store_provider.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

// ─── Supabase Config ─────────────────────────────────────────────────────────
// TODO: Move these to flutter_dotenv before publishing to app stores
const _supabaseUrl = 'https://qqsbsuesbrpyruzhkrvm.supabase.co';
const _supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFxc2JzdWVzYnJweXJ1emhrcnZtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ2NTYzNDIsImV4cCI6MjA5MDIzMjM0Mn0.Fp_4cnbem36A6kSY81_RAfcJIVtoqFthYraDrsy79jc';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
  ));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await Supabase.initialize(url: _supabaseUrl, anonKey: _supabaseAnonKey);

  runApp(const OlaCodezStoreApp());
}

class OlaCodezStoreApp extends StatelessWidget {
  const OlaCodezStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => StoreProvider()..loadAll()),
      ],
      child: MaterialApp(
        title: 'OlaCodez Store',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const _AppRoot(),
      ),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  @override
  void initState() {
    super.initState();
    context.read<AuthProvider>().addListener(_onAuthChange);
  }

  void _onAuthChange() {
    final auth = context.read<AuthProvider>();
    if (auth.isLoggedIn) {
      context.read<StoreProvider>().loadLibrary();
    }
  }

  @override
  void dispose() {
    context.read<AuthProvider>().removeListener(_onAuthChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const AppShell();
}
