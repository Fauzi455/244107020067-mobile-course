// WIRING DI + STATE fitur posts (cache-first read).
//
// Perbedaan penting dibanding Minggu 5: dulu widget memanggil fungsi bebas
// `readCachedPosts()` / `fetchPostsFromNetwork()` langsung dari `sync.dart`.
// Sekarang semuanya lewat kontrak `PostRepository` di domain, dan Dio hanya
// dikenal oleh layer data.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/datasources/post_cache_datasource.dart';
import '../../data/datasources/post_remote_datasource.dart';
import '../../data/repositories/post_repository_impl.dart';
import '../../domain/cache_freshness.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';

final postRepositoryProvider = Provider<PostRepository>(
  (ref) => PostRepositoryImpl(
    ref.watch(postRemoteDataSourceProvider),
    ref.watch(postCacheDataSourceProvider),
  ),
);

class CachedPostsNotifier extends AsyncNotifier<List<Post>> {
  static const int pageSize = 10;

  int _page = 1;
  bool _hasMore = true;
  bool _loadingMore = false;

  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;

  @override
  Future<List<Post>> build() async {
    final repository = ref.watch(postRepositoryProvider);
    _page = 1;
    _hasMore = true;
    _loadingMore = false;
    // 1) Segera kembalikan cache agar UI tidak blank saat offline.
    final cached = await repository.cachedPosts();
    // 2) Refresh di background HANYA bila cache kosong atau sudah basi.
    //    Dengan TTL 5 menit, membuka tab berulang tidak memicu request baru.
    final last = await repository.lastCachedAt();
    final fresh = cached.posts.isNotEmpty && isCacheFresh(last);
    if (!ref.read(forceOfflineProvider) && !fresh) {
      Future.microtask(refreshFromNetwork);
    }
    return cached.posts;
  }

  Future<void> refreshFromNetwork() async {
    if (ref.read(forceOfflineProvider)) {
      return;
    }
    final result = await ref
        .read(postRepositoryProvider)
        .refresh(limit: pageSize);
    final failure = result.failure;
    if (failure == null) {
      _page = 1;
      _hasMore = true;
      state = AsyncData(result.posts);
      return;
    }
    // Cache-first: bila jaringan gagal, pertahankan cache yang ada.
    final cached = await ref.read(postRepositoryProvider).cachedPosts();
    if (cached.posts.isEmpty) {
      state = AsyncError(FailureException(failure), StackTrace.current);
    } else {
      state = AsyncData(cached.posts);
    }
  }

  /// Infinite scroll: muat halaman berikutnya tanpa mengosongkan layar.
  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore) return;
    if (ref.read(forceOfflineProvider)) return;
    final current = state.value ?? const <Post>[];
    if (current.isEmpty) return;

    _loadingMore = true;
    ref.read(postsLoadingMoreProvider.notifier).set(true);
    try {
      final result = await ref
          .read(postRepositoryProvider)
          .page(start: _page * pageSize, limit: pageSize);
      final failure = result.failure;
      if (failure != null) {
        _hasMore = false;
        return;
      }
      if (result.posts.isEmpty) {
        _hasMore = false;
        return;
      }
      final existing = current.map((p) => p.id).toSet();
      final merged = [
        ...current,
        ...result.posts.where((p) => !existing.contains(p.id)),
      ];
      _page++;
      state = AsyncData(merged);
    } finally {
      _loadingMore = false;
      ref.read(postsLoadingMoreProvider.notifier).set(false);
    }
  }
}

final postsLoadingMoreProvider = NotifierProvider<LoadingMoreNotifier, bool>(
  LoadingMoreNotifier.new,
);

class LoadingMoreNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final cachedPostsProvider =
    AsyncNotifierProvider<CachedPostsNotifier, List<Post>>(
      CachedPostsNotifier.new,
      retry: (retryCount, error) => null,
    );
