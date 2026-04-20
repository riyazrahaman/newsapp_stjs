import 'package:cloud_firestore/cloud_firestore.dart';

class NewsModel {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String? imagePath;
  final String category;
  final DateTime createdAt;
  final int views;

  const NewsModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    this.imagePath,
    required this.category,
    required this.createdAt,
    this.views = 0,
  });

  factory NewsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NewsModel(
      id:          doc.id,
      title:       data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      imageUrl:    data['imageUrl'] as String?,
      imagePath:   data['imagePath'] as String?,
      category:    data['category'] as String? ?? 'general',
      createdAt:   (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      views:       data['views'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'title':       title,
    'description': description,
    'imageUrl':    imageUrl,
    'imagePath':   imagePath,
    'category':    category,
    'createdAt':   Timestamp.fromDate(createdAt),
    'views':       views,
  };

  NewsModel copyWith({
    String? title,
    String? description,
    String? imageUrl,
    String? category,
    int? views,
  }) => NewsModel(
    id:          id,
    title:       title ?? this.title,
    description: description ?? this.description,
    imageUrl:    imageUrl ?? this.imageUrl,
    imagePath:   imagePath,
    category:    category ?? this.category,
    createdAt:   createdAt,
    views:       views ?? this.views,
  );
}
