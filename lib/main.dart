import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// -- Provider imports (comment out when using Riverpod) --
import 'package:provider/provider.dart';
import 'modul_3/providers/dashboard_provider.dart';
import 'modul_3/pages/dashboard_page.dart';
import 'modul_3/core/theme/app_theme.dart';

// -- Riverpod imports (comment out when using Provider) --
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'modul_3/features/dashboard/presentation/pages/dashboard_page.dart';
// import 'modul_3/core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  // -- Provider --
  runApp(const MyApp());

  // -- Riverpod --
  // runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // -- Provider --
    return ChangeNotifierProvider(
      create: (_) => DashboardProvider(),
      child: MaterialApp(
        title: 'Dashboard App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: const DashboardPage(),
      ), // MaterialApp
    ); // ChangeNotifierProvider

    // -- Riverpod --
    // return MaterialApp(
    //   title: 'Dashboard App',
    //   debugShowCheckedModeBanner: false,
    //   theme: AppTheme.lightTheme,
    //   darkTheme: AppTheme.darkTheme,
    //   themeMode: ThemeMode.dark,
    //   home: const RiverpodDashboardPage(),
    // ); // MaterialApp
  }
}

