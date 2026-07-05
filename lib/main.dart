import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/wakala_provider.dart';
import 'screens/root_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const WakalaApp());
}

class WakalaApp extends StatelessWidget {
  const WakalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WakalaProvider()..loadAll(),
      child: MaterialApp(
        title: 'Wakala Calculator',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const RootScreen(),
      ),
    );
  }
}