import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/gloss_provider.dart';
import 'providers/github_favorites_provider.dart';
import 'screens/learning_screen.dart';
import 'screens/full_text_screen.dart';
import 'screens/github_favorites_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => GlossProvider()..loadData()),
        ChangeNotifierProvider(
          create: (context) => GithubFavoritesProvider()..loadFavorites(),
        ),
      ],
      child: const ThousandGlossApp(),
    ),
  );
}

class ThousandGlossApp extends StatelessWidget {
  const ThousandGlossApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Thousand Gloss',
      theme: ThemeData(
        primarySwatch: Colors.brown,
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LearningScreen(),
        '/full_text': (context) => const FullTextScreen(),
        '/github_favorites': (context) => const GithubFavoritesScreen(),
      },
    );
  }
}
