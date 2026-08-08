import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/github_favorites_provider.dart';

class GithubFavoritesScreen extends StatelessWidget {
  const GithubFavoritesScreen({super.key});

  Future<void> _showAddDialog(BuildContext context) async {
    final provider = context.read<GithubFavoritesProvider>();
    final controller = TextEditingController();
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: const Text('添加收藏'),
              content: TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'owner/repo 或 GitHub 链接',
                  errorText: errorText,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('取消'),
                ),
                TextButton(
                  onPressed: () async {
                    final error = await provider.addFavorite(controller.text);
                    if (!dialogContext.mounted) return;
                    if (error == null) {
                      Navigator.pop(dialogContext);
                    } else {
                      setState(() => errorText = error);
                    }
                  },
                  child: const Text('添加'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GithubFavoritesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('GitHub 精品珍藏')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.items.isEmpty
              ? const Center(child: Text('还没有收藏，点右下角加一个吧'))
              : RefreshIndicator(
                  onRefresh: provider.refreshAll,
                  child: ListView.builder(
                    itemCount: provider.items.length,
                    itemBuilder: (context, index) {
                      final item = provider.items[index];
                      final favorite = item.favorite;
                      final snapshot = favorite.snapshot;

                      return Dismissible(
                        key: ValueKey(favorite.id),
                        onDismissed: (_) {
                          provider.removeFavorite(favorite.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('已删除 ${favorite.id}'),
                              action: SnackBarAction(
                                label: '撤销',
                                onPressed: () => provider.restoreFavorite(item),
                              ),
                            ),
                          );
                        },
                        background: Container(color: Colors.red),
                        child: ListTile(
                          leading: snapshot == null
                              ? const Icon(Icons.error_outline)
                              : CircleAvatar(
                                  backgroundImage:
                                      NetworkImage(snapshot.ownerAvatarUrl),
                                ),
                          title: Text(favorite.id),
                          subtitle: Text(item.subtitleText),
                          isThreeLine: snapshot != null,
                          trailing: item.isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
