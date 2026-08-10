import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/text_set.dart';
import '../providers/gloss_provider.dart';
import 'full_text_screen.dart';

class LearningScreen extends StatefulWidget {
  final GlossProvider provider;

  const LearningScreen({super.key, required this.provider});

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

  void _switchTextSet() {
    final other =
        allTextSets.firstWhere((t) => t.id != widget.provider.textSet.id);
    Navigator.pushReplacementNamed(context, '/${other.id}');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) {
        final provider = widget.provider;

        if (provider.isLoading) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        if (provider.units.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: Text(provider.textSet.title),
              actions: [
                IconButton(
                  icon: const Icon(Icons.menu_book),
                  tooltip: '切换文本',
                  onPressed: _switchTextSet,
                ),
              ],
            ),
            body: const Center(child: Text('还没有内容，请先添加文本/音频文件')),
          );
        }

        final currentUnit = provider.currentUnit;

        return Scaffold(
          appBar: AppBar(
            title: Text(provider.textSet.title),
            actions: [
              IconButton(
                icon: const Icon(Icons.menu_book),
                tooltip: '切换文本',
                onPressed: _switchTextSet,
              ),
              IconButton(
                icon: const Icon(Icons.list),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FullTextScreen(provider: provider),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.star),
                onPressed: () =>
                    Navigator.pushNamed(context, '/github_favorites'),
              ),
              IconButton(
                icon: const Icon(Icons.article),
                onPressed: () => Navigator.pushNamed(context, '/blog'),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                Text(
                  '第 ${currentUnit.id} / ${provider.units.length} 单元',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (currentUnit.id) / provider.units.length,
                    minHeight: 4,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Card(
                    elevation: 0,
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        currentUnit.text,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(height: 1.9),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ),
                ),
                if (currentUnit.explanation.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    currentUnit.explanation,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () => _playAudio(currentUnit.audioPath),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('播放读音'),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      onPressed: provider.currentIndex > 0
                          ? provider.previousUnit
                          : null,
                      icon: const Icon(Icons.arrow_back_ios, size: 16),
                      label: const Text('上一单元'),
                    ),
                    OutlinedButton.icon(
                      onPressed:
                          provider.currentIndex < provider.units.length - 1
                              ? provider.nextUnit
                              : null,
                      label: const Text('下一单元'),
                      icon: const Icon(Icons.arrow_forward_ios, size: 16),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
