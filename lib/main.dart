import 'package:flutter/material.dart';

import 'ui/home.dart';

void main() {
  runApp(const ZinknoteApp());
}

class ZinknoteApp extends StatelessWidget {
  const ZinknoteApp({super.key});

  static const Color navy = Color(0xFF102F47);
  static const Color skyBlue = Color(0xFF87CEEC);
  static const Color activeBlue = Color(0xFF11658E);
  static const Color surfaceTint = Color(0xFFF2F6F9);

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: activeBlue,
      brightness: Brightness.light,
      primary: navy,
      onPrimary: Colors.white,
      secondary: skyBlue,
      onSecondary: navy,
      surface: Colors.white,
      onSurface: navy,
    );

    return MaterialApp(
      title: 'Zinknote',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: surfaceTint,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: navy,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: skyBlue,
            foregroundColor: navy,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: activeBlue,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              color: selected ? activeBlue : navy,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(color: selected ? Colors.white : navy);
          }),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
