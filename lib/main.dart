import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/repository_config.dart';
import 'viewmodels/dashboard_viewmodel.dart';
import 'views/screens/dashboard_screen.dart';

void main() {
  final repository = RepositoryConfig.createRepository();

  runApp(
    ChangeNotifierProvider(
      create: (_) => DashboardViewModel(repository),
      child: const SmartHomeApp(),
    ),
  );
}

class SmartHomeApp extends StatelessWidget {
  const SmartHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Home Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4A90D9)),
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}
