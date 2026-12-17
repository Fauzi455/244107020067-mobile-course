// Baris post (presentation murni, Minggu 11).
//
// Diekstrak dari halaman agar item dapat berdiri sendiri dan dibungkus
// `RepaintBoundary`. Tinggi baris dipatok oleh `itemExtent` di halaman.

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/post.dart';

class PostTile extends StatelessWidget {
  const PostTile({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RepaintBoundary(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text('${post.id}'),
        ),
        title: Text(post.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
