import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:provider/provider.dart';

import '../models/blog_post.dart';
import '../providers/blog_provider.dart';
import '../widgets/markdown_highlight_controller.dart';

class BlogEditorScreen extends StatefulWidget {
  final BlogPost? existingPost;

  const BlogEditorScreen({super.key, this.existingPost});

  @override
  State<BlogEditorScreen> createState() => _BlogEditorScreenState();
}

class _BlogEditorScreenState extends State<BlogEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _tagsController;
  late final MarkdownHighlightController _bodyController;

  @override
  void initState() {
    super.initState();
    final post = widget.existingPost;
    _titleController = TextEditingController(text: post?.title ?? '');
    _authorController = TextEditingController(text: post?.author ?? '');
    _tagsController = TextEditingController(text: post?.tags.join(', ') ?? '');
    _bodyController = MarkdownHighlightController(text: post?.contentMarkdown ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _tagsController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty) return;

    final tags = _tagsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final provider = context.read<BlogProvider>();
    final existing = widget.existingPost;

    if (existing == null) {
      await provider.addPost(BlogPost(
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        createdAt: DateTime.now(),
        tags: tags,
        contentMarkdown: _bodyController.text,
      ));
    } else {
      await provider.updatePost(existing.copyWith(
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        tags: tags,
        contentMarkdown: _bodyController.text,
      ));
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.existingPost == null ? '写文章' : '编辑文章'),
          actions: [
            IconButton(icon: const Icon(Icons.check), onPressed: _save),
          ],
          bottom: const TabBar(
            tabs: [Tab(text: '编辑'), Tab(text: '预览')],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: '标题'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _authorController,
                          decoration: const InputDecoration(labelText: '作者'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _tagsController,
                          decoration: const InputDecoration(labelText: '标签(逗号分隔)'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TextField(
                      controller: _bodyController,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 15),
                      decoration: const InputDecoration(
                        hintText: '支持 Markdown 语法...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: AnimatedBuilder(
                      animation: _bodyController,
                      builder: (context, _) => Markdown(data: _bodyController.text),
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
