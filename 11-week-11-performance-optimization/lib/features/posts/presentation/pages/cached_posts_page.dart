// Halaman cache-first read (tab "Posts") + paginasi (Minggu 11).
//
// Presentation murni: tidak ada akses jaringan, SQL, atau parsing JSON mentah
// di file ini. Halaman hanya membaca `cachedPostsProvider` dan memanggil
// notifier.
//
// Alur stale-while-revalidate:
//   1. `build()` mengembalikan isi cache -> UI tidak blank meski offline.
//   2. Di background, data di-refresh dari jaringan lewat repository.
//   3. Infinite scroll memuat halaman berikutnya tanpa mengosongkan layar.
//
// Optimasi Minggu 11: `ListView.builder` + `itemExtent` + `RepaintBoundary`
// per baris + `RefreshIndicator` yang tidak menghapus data lama.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/posts_providers.dart';
import '../widgets/post_tile.dart';

class CachedPostsPage extends ConsumerStatefulWidget {
  const CachedPostsPage({super.key});

  @override
  ConsumerState<CachedPostsPage> createState() => _CachedPostsPageState();
}

class _CachedPostsPageState extends ConsumerState<CachedPostsPage> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
      ref.read(cachedPostsProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(cachedPostsProvider);
    final forceOffline = ref.watch(forceOfflineProvider);
    final loadingMore = ref.watch(postsLoadingMoreProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts (Cache)'),
        actions: [
          IconButton(
            tooltip: 'Refresh dari jaringan',
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(cachedPostsProvider.notifier).refreshFromNetwork(),
          ),
        ],
      ),
      body: Column(
        children: [
          MaterialBanner(
            leading: Icon(
              forceOffline ? Icons.wifi_off : Icons.cloud_sync,
              color: theme.colorScheme.primary,
            ),
            content: Text(
              forceOffline
                  ? 'Mode offline: data ditampilkan dari cache lokal.'
                  : 'Cache-first + paginasi 10 item per halaman.',
            ),
            actions: const [SizedBox.shrink()],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(cachedPostsProvider.notifier).refreshFromNetwork(),
              child: postsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 80),
                    const Icon(Icons.cloud_off, size: 40),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Belum ada cache dan jaringan tidak tersedia.\n'
                        '${userMessage(err)}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: FilledButton(
                        onPressed: () => ref.invalidate(cachedPostsProvider),
                        child: const Text('Coba lagi'),
                      ),
                    ),
                  ],
                ),
                data: (posts) {
                  if (posts.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 120),
                        Center(
                          child: Text(
                            'Cache kosong. Hubungkan internet lalu refresh.',
                          ),
                        ),
                      ],
                    );
                  }
                  final itemCount = posts.length + (loadingMore ? 1 : 0);
                  return ListView.builder(
                    key: const Key('posts-list'),
                    controller: _scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemExtent: 84,
                    itemCount: itemCount,
                    itemBuilder: (context, index) {
                      if (index >= posts.length) {
                        return const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }
                      return PostTile(post: posts[index]);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
