import 'package:flutter/material.dart';

import 'pages/home_page.dart';

void main() {
  runApp(const TodayEatApp());
}

/// 应用入口：使用 Flutter Material 3 默认主题（默认 ColorScheme 即设计稿中的基线令牌）
class TodayEatApp extends StatelessWidget {
  const TodayEatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '今天吃什么',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const HomePage(),
    );
  }
}
