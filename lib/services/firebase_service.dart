import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/news_model.dart';
import '../models/notification_model.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const int _pageSize = 10;

  // ─── News (paginated) ─────────────────────────────────────────────────────

  static Future<
      ({List<NewsModel> news, DocumentSnapshot? lastDoc, bool hasMore})> getNews({
    DocumentSnapshot? lastDoc,
    String? category,
  }) async {
    Query<Map<String, dynamic>> q = _db
        .collection('news')
        .orderBy('createdAt', descending: true)
        .limit(_pageSize);

    if (category != null && category != 'all') {
      q = _db
          .collection('news')
          .where('category', isEqualTo: category)
          .orderBy('createdAt', descending: true)
          .limit(_pageSize);
    }

    if (lastDoc != null) {
      q = q.startAfterDocument(lastDoc);
    }

    final snap = await q.get();
    final news = snap.docs.map(NewsModel.fromFirestore).toList();

    return (
      news:    news,
      lastDoc: snap.docs.isNotEmpty ? snap.docs.last : null,
      hasMore: snap.docs.length == _pageSize,
    );
  }

  // ─── Real-time news stream (for notifications screen) ────────────────────
  // Listens to Firestore — updates instantly when admin posts new news

  static Stream<List<NewsModel>> newsStream({String? category}) {
    Query<Map<String, dynamic>> q = _db
        .collection('news')
        .orderBy('createdAt', descending: true)
        .limit(50);

    if (category != null && category != 'all') {
      q = _db
          .collection('news')
          .where('category', isEqualTo: category)
          .orderBy('createdAt', descending: true)
          .limit(50);
    }

    return q.snapshots().map(
      (snap) => snap.docs.map(NewsModel.fromFirestore).toList(),
    );
  }

  // ─── Get single news by ID ────────────────────────────────────────────────

  static Future<NewsModel?> getNewsById(String newsId) async {
    final doc = await _db.collection('news').doc(newsId).get();
    if (!doc.exists) return null;
    return NewsModel.fromFirestore(doc);
  }

  // ─── Notifications stream ─────────────────────────────────────────────────

  static Stream<List<NotificationModel>> notificationsStream() {
    return _db
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) =>
            snap.docs.map(NotificationModel.fromFirestore).toList());
  }

  // ─── FCM Token ────────────────────────────────────────────────────────────

  static Future<void> saveFcmToken(String token, String deviceId) async {
    await _db.collection('fcmTokens').doc(deviceId).set({
      'token':     token,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

