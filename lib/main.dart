import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'logic/providers/auth_provider.dart';
import 'logic/providers/theme_provider.dart';
import 'logic/providers/analysis_provider.dart';
import 'logic/providers/cart_provider.dart';
import 'logic/providers/chat_provider.dart';
import 'logic/providers/marketplace_provider.dart';
import 'routes/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MarketplaceProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => AnalysisProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const CentralAgroApp(),
    ),
  );
}

class CentralAgroApp extends StatefulWidget {
  const CentralAgroApp({super.key});

  @override
  State<CentralAgroApp> createState() => _CentralAgroAppState();
}

class _CentralAgroAppState extends State<CentralAgroApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final authProvider = context.read<AuthProvider>();
    _router = AppRouter.createRouter(authProvider);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp.router(
      title: 'CentralAgro',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
