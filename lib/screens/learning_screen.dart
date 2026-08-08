import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../providers/gloss_provider.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playAudio(String path) async {
    // Note: path should be configured in pubspec.yaml assets
    // Use AssetSource for local assets
    await _audioPlayer.play(AssetSource(path.replaceFirst('assets/', '')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<GlossProvider>(context);

    if (provider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentUnit = provider.currentUnit;

    return Scaffold(
      appBar: AppBar(
        title: const Text('千字文学习'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () => Navigator.pushNamed(context, '/full_text'),
          ),
          IconButton(
            icon: const Icon(Icons.star),
            onPressed: () => Navigator.pushNamed(context, '/github_favorites'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '第 ${currentUnit.id} 单元',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            Text(
              currentUnit.text,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  currentUnit.explanation,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.play_arrow, size: 48),
                  onPressed: () => _playAudio(currentUnit.audioPath),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: provider.currentIndex > 0 ? provider.previousUnit : null,
                  child: const Text('上一单元'),
                ),
                ElevatedButton(
                  onPressed: provider.currentIndex < provider.units.length - 1 ? provider.nextUnit : null,
                  child: const Text('下一单元'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
