import 'package:cloud_firestore/cloud_firestore.dart';

/// Dokumen tips/{id}: title, content, category.
/// category: transportasi | listrik | makanan | umum
class Tip {
  const Tip({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
  });

  final String id;
  final String title;
  final String content;
  final String category;

  factory Tip.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Tip(
      id: doc.id,
      title: d['title'] as String? ?? '',
      content: d['content'] as String? ?? '',
      category: d['category'] as String? ?? 'umum',
    );
  }
}
