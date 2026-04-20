import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/news_model.dart';
import '../models/notification_model.dart';
import '../services/firebase_service.dart';

// ─── News Feed (paginated + infinite scroll) ──────────────────────────────────

class NewsFeedState {
  final List<NewsModel> news;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final DocumentSnapshot? lastDoc;

  const NewsFeedState({
    this.news          = const [],
    this.isLoading     = false,
    this.isLoadingMore = false,
    this.hasMore       = true,
    this.error,
    this.lastDoc,
  });

  NewsFeedState copyWith({
    List<NewsModel>? news,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    DocumentSnapshot? lastDoc,
  }) =>
      NewsFeedState(
        news:          news ?? this.news,
        isLoading:     isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        hasMore:       hasMore ?? this.hasMore,
        error:         error,
        lastDoc:       lastDoc ?? this.lastDoc,
      );
}

class NewsFeedNotifier extends StateNotifier<NewsFeedState> {
  String? _category;

  NewsFeedNotifier() : super(const NewsFeedState()) {
    loadInitial();
  }

  Future<void> loadInitial({String? category}) async {
    _category = category;
    state = state.copyWith(
        isLoading: true, news: [], lastDoc: null, hasMore: true);
    try {
      final result = await FirebaseService.getNews(category: _category);
      state = state.copyWith(
        isLoading: false,
        news:      result.news,
        lastDoc:   result.lastDoc,
        hasMore:   result.hasMore,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final result = await FirebaseService.getNews(
        lastDoc:  state.lastDoc,
        category: _category,
      );
      state = state.copyWith(
        isLoadingMore: false,
        news:          [...state.news, ...result.news],
        lastDoc:       result.lastDoc,
        hasMore:       result.hasMore,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  Future<void> refresh() => loadInitial(category: _category);
}

final newsFeedProvider =
    StateNotifierProvider<NewsFeedNotifier, NewsFeedState>(
  (ref) => NewsFeedNotifier(),
);

// ─── Category filter ──────────────────────────────────────────────────────────

final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// ─── Real-time news stream — used by notifications screen ─────────────────────
// This reads news directly from Firestore in real time.
// When admin posts new news → it appears here instantly without Cloud Functions.

final newsStreamProvider = StreamProvider<List<NewsModel>>(
  (ref) => FirebaseService.newsStream(),
);

// ─── Notifications (from Firestore notifications collection) ──────────────────

final notificationsProvider = StreamProvider<List<NotificationModel>>(
  (ref) => FirebaseService.notificationsStream(),
);

// ─── Unread count — based on news stream (always up to date) ─────────────────

final unreadCountProvider = Provider<int>((ref) {
  final newsAsync = ref.watch(newsStreamProvider);
  return newsAsync.when(
    data:    (list) => list.length,
    loading: () => 0,
    error:   (_, __) => 0,
  );
});

