import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'materials_repository.dart';

class FirestoreMaterialsRepository implements MaterialsRepository {
  final FirebaseFirestore _firestore;

  FirestoreMaterialsRepository(this._firestore);

  @override
  Future<List<Material>> getMaterials() async {
    final snapshot = await _firestore.collection('materials').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Material(
        id: doc.id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        category: data['category'] ?? 'General',
        content: data['content'] ?? '',
        pdfUrl: data['pdfUrl'],
        isPremium: data['isPremium'] ?? false,
      );
    }).toList();
  }

  @override
  Future<Material?> getMaterial(String id) async {
    final doc = await _firestore.collection('materials').doc(id).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    return Material(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? 'General',
      content: data['content'] ?? '',
      pdfUrl: data['pdfUrl'],
      isPremium: data['isPremium'] ?? false,
    );
  }

  @override
  Future<void> addMaterial(Material material) async {
    // If ID is empty or placeholder, let Firestore generate one,
    // but our model requires ID. So we can use .doc() to generate ID first if needed.
    // However, the model passed in likely has a temporary ID.
    // Let's assume we want to create a new doc.

    // Better approach: The UI should probably not set the ID, or we ignore it.
    // But to keep it simple and consistent with the model:
    DocumentReference docRef;
    if (material.id.isEmpty) {
      docRef = _firestore.collection('materials').doc();
    } else {
      docRef = _firestore.collection('materials').doc(material.id);
    }

    await docRef.set({
      'title': material.title,
      'description': material.description,
      'category': material.category,
      'content': material.content,
      'pdfUrl': material.pdfUrl,
      'isPremium': material.isPremium,
    });
  }

  @override
  Future<void> deleteMaterial(String id) async {
    await _firestore.collection('materials').doc(id).delete();
  }
}

final firestoreMaterialsRepositoryProvider =
    Provider<MaterialsRepository>((ref) {
  return FirestoreMaterialsRepository(FirebaseFirestore.instance);
});
