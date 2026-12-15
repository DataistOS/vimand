import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/vimand_theme.dart';
import 'features/wallet_dashboard/presentation/vimand_dashboard_page.dart';

void main() {
  runApp(const VimandApp());
}

class VimandApp extends StatefulWidget {
  const VimandApp({super.key});

  @override
  State<VimandApp> createState() => _VimandAppState();
}

class _VimandAppState extends State<VimandApp> {
  bool _isDarkMode = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VimanD',
      debugShowCheckedModeBanner: false,
      theme: VimandTheme.lightTheme(),
      darkTheme: VimandTheme.darkTheme(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: VimandDashboardPage(
        isDarkMode: _isDarkMode,
        onToggleTheme: () => setState(() => _isDarkMode = !_isDarkMode),
      ),
    );
  }
}
