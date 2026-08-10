import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:diff_match_patch/diff_match_patch.dart';
import '../providers/gloss_provider.dart';

class FullTextScreen extends StatefulWidget {
  final GlossProvider provider;

  const FullTextScreen({super.key, required this.provider});

  @override
  State<FullTextScreen> createState() => _FullTextScreenState();
}

class _FullTextScreenState extends State<FullTextScreen> {
  final _audioRecorder = AudioRecorder();
  final _playbackPlayer = AudioPlayer();
  bool _isRecording = false;
  String? _audioPath;
  String _recognizedText = "";
  List<Diff> _diffResult = [];
  bool _isProcessing = false;

  @override
  void dispose() {
    _audioRecorder.dispose();
    _playbackPlayer.dispose();
    super.dispose();
  }

  Future<void> _playRecording() async {
    if (_audioPath == null) return;
    await _playbackPlayer.play(DeviceFileSource(_audioPath!));
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        _audioPath = '${directory.path}/rec.wav';

        const config = RecordConfig(); // Default wav config if possible or m4a
        await _audioRecorder.start(config, path: _audioPath!);

        setState(() {
          _isRecording = true;
          _recognizedText = "";
          _diffResult = [];
        });
      }
    } catch (e) {
      debugPrint('Error starting record: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _audioPath = path;
      });
      if (_audioPath != null) {
        _processRecording(_audioPath!);
      }
    } catch (e) {
      debugPrint('Error stopping record: $e');
    }
  }

  Future<void> _processRecording(String path) async {
    setState(() => _isProcessing = true);

    try {
      // 1. Send to API (Hugging Face Whisper example)
      final text = await _callSpeechToTextAPI(path);

      // 2. Diff with original text
      final originalText = widget.provider.fullText;
      final dmp = DiffMatchPatch();
      final diffs = dmp.diff(originalText, text);
      dmp.diffCleanupSemantic(diffs);

      setState(() {
        _recognizedText = text;
        _diffResult = diffs;
      });
    } catch (e) {
      debugPrint('Processing error: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<String> _callSpeechToTextAPI(String filePath) async {
    const String apiUrl =
        "https://api-inference.huggingface.co/models/openai/whisper-large-v3";
    // Never hardcode API tokens in source. Pass yours at build/run time:
    //   flutter run --dart-define=HUGGINGFACE_API_TOKEN=hf_xxx
    const String apiToken = String.fromEnvironment('HUGGINGFACE_API_TOKEN');
    if (apiToken.isEmpty) {
      throw Exception(
        'HUGGINGFACE_API_TOKEN not set. Run with '
        '--dart-define=HUGGINGFACE_API_TOKEN=<your token>',
      );
    }

    final bytes = await File(filePath).readAsBytes();

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        "Authorization": "Bearer $apiToken",
        "Content-Type": "audio/wav",
      },
      body: bytes,
    );

    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      return data['text'] ?? "";
    } else {
      throw Exception('Failed to recognize speech: ${response.body}');
    }
  }

  Widget _buildDiffResult(BuildContext context) {
    final baseStyle =
        Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.9) ??
            const TextStyle(fontSize: 18, height: 1.9);

    if (_diffResult.isEmpty) {
      return Text(widget.provider.fullText, style: baseStyle);
    }

    return RichText(
      text: TextSpan(
        style:
            baseStyle.copyWith(color: Theme.of(context).colorScheme.onSurface),
        children: _diffResult.map((diff) {
          final text = diff.text;
          switch (diff.operation) {
            case DIFF_INSERT: // User said extra words (gray + strikethrough)
              return TextSpan(
                text: text,
                style: const TextStyle(
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                ),
              );
            case DIFF_DELETE: // User missed words (red + underline)
              return TextSpan(
                text: text,
                style: const TextStyle(
                  color: Colors.red,
                  decoration: TextDecoration.underline,
                ),
              );
            case DIFF_EQUAL: // Correct
            default:
              return TextSpan(text: text);
          }
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('全文背诵')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          children: [
            Expanded(
              child: Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: _buildDiffResult(context),
                ),
              ),
            ),
            if (_isProcessing)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: LinearProgressIndicator(),
              ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  if (_recognizedText.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text('识别内容: $_recognizedText',
                          style: const TextStyle(fontStyle: FontStyle.italic)),
                    ),
                  if (!_isRecording && _audioPath != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.play_circle_outline),
                            onPressed: _playRecording,
                          ),
                          Flexible(
                            child: Text(
                              '保存于: $_audioPath',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ElevatedButton.icon(
                    onPressed: _isProcessing
                        ? null
                        : (_isRecording ? _stopRecording : _startRecording),
                    icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                    label: Text(_isRecording ? '停止录音' : '开始背诵'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                      backgroundColor: _isRecording ? Colors.red : null,
                      foregroundColor: _isRecording ? Colors.white : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
