import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/text_set.dart';
import 'providers/gloss_provider.dart';
import 'providers/github_favorites_provider.dart';
import 'providers/blog_provider.dart';
import 'screens/learning_screen.dart';
import 'screens/github_favorites_screen.dart';
import 'screens/blog_list_screen.dart';

final qianziwenProvider = GlossProvider(qianziwenTextSet)..loadData();
final zengguangXianwenProvider = GlossProvider(zengguangXianwenTextSet)..loadData();

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => GithubFavoritesProvider()..loadFavorites(),
        ),
        ChangeNotifierProvider(
          create: (context) => BlogProvider()..loadPosts(),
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
      initialRoute: '/qianziwen',
      routes: {
        '/qianziwen': (context) => LearningScreen(provider: qianziwenProvider),
        '/zengguangxianwen': (context) => LearningScreen(provider: zengguangXianwenProvider),
        '/github_favorites': (context) => const GithubFavoritesScreen(),
        '/blog': (context) => const BlogListScreen(),
      },
    );
  }
}
