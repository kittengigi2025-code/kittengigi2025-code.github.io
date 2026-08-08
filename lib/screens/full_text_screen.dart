import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:diff_match_patch/diff_match_patch.dart';
import '../providers/gloss_provider.dart';

class FullTextScreen extends StatefulWidget {
  const FullTextScreen({super.key});

  @override
  State<FullTextScreen> createState() => _FullTextScreenState();
}

class _FullTextScreenState extends State<FullTextScreen> {
  final _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  String? _audioPath;
  String _recognizedText = "";
  List<Diff> _diffResult = [];
  bool _isProcessing = false;

  @override
  void dispose() {
    _audioRecorder.dispose();
    super.dispose();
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
      final originalText = Provider.of<GlossProvider>(context, listen: false).fullText;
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
    // This is a placeholder for actual API call logic
    // Replace with your Hugging Face API Token and URL
    const String apiUrl = "https://api-inference.huggingface.co/models/openai/whisper-large-v3";
    const String apiToken = "REDACTED_SEE_DART_DEFINE";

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

  Widget _buildDiffResult() {
    if (_diffResult.isEmpty) {
      return Text(
        Provider.of<GlossProvider>(context).fullText,
        style: const TextStyle(fontSize: 18),
      );
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 18, color: Colors.black),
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
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: _buildDiffResult(),
            ),
          ),
          if (_isProcessing) const LinearProgressIndicator(),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                if (_recognizedText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text('识别内容: $_recognizedText', style: const TextStyle(fontStyle: FontStyle.italic)),
                  ),
                ElevatedButton.icon(
                  onPressed: _isProcessing ? null : (_isRecording ? _stopRecording : _startRecording),
                  icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                  label: Text(_isRecording ? '停止录音' : '开始背诵'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    backgroundColor: _isRecording ? Colors.red : null,
                    foregroundColor: _isRecording ? Colors.white : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
