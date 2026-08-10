import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/blog_provider.dart';
import 'blog_detail_screen.dart';
import 'blog_editor_screen.dart';

class BlogListScreen extends StatelessWidget {
  const BlogListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BlogProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('博客')),
      floatingActionButton: provider.isUnavailable
          ? null
          : FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BlogEditorScreen()),
              ),
              child: const Icon(Icons.add),
            ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.isUnavailable
              ? const Center(child: Text('博客功能在当前平台不可用'))
              : provider.posts.isEmpty
                  ? const Center(child: Text('还没有文章，点右下角写一篇吧'))
                  : ListView.builder(
                      itemCount: provider.posts.length,
                      itemBuilder: (context, index) {
                        final post = provider.posts[index];
                        return Dismissible(
                          key: ValueKey(post.id),
                          onDismissed: (_) => provider.deletePost(post.id!),
                          background: Container(color: Colors.red),
                          child: ListTile(
                            title: Text(post.title),
                            subtitle: Text(
                              '${post.author} · ${post.createdAt.toLocal().toString().split(' ').first}'
                              '${post.tags.isNotEmpty ? ' · ${post.tags.join('、')}' : ''}',
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BlogDetailScreen(post: post)),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
