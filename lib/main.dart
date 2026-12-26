import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  runApp(const NewtonLabApp());
}

class NewtonLabApp extends StatelessWidget {
  const NewtonLabApp({super.key, this.home = const HomeScreen()});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Лаборатория третьего закона',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: home,
    );
  }
}
