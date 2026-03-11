import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// -- Provider imports (comment out when using Riverpod) --
// import 'package:provider/provider.dart';
// import 'modul_4/providers/dashboard_provider.dart';
// import 'modul_4/pages/dashboard_page.dart';
// import 'modul_4/core/theme/app_theme.dart';

// -- Riverpod imports (comment out when using Provider) --
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'modul_4/pages/dashboard_page.dart';
import 'modul_4/core/theme/app_theme.dart';
import 'modul_4/providers/riverpod_dashboard_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  // -- Provider --
  // runApp(const MyApp());

  // -- Riverpod --
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider);
    // -- Provider --
    // return ChangeNotifierProvider(
    //   create: (_) => DashboardProvider(),
    //   child: MaterialApp(
    //     title: 'Dashboard App',
    //     debugShowCheckedModeBanner: false,
    //     theme: AppTheme.lightTheme,
    //     darkTheme: AppTheme.darkTheme,
    //     themeMode: ThemeMode.dark,
    //     home: const DashboardPage(),
    //   ), // MaterialApp
    // ); // ChangeNotifierProvider

    // -- Riverpod --
    return MaterialApp(
      title: 'Dashboard App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const DashboardPage(),
    ); // MaterialApp
  }
}

