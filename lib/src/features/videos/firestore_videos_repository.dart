import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'videos_repository.dart';

class FirestoreVideosRepository implements VideosRepository {
  final FirebaseFirestore _firestore;

  FirestoreVideosRepository(this._firestore);

  @override
  Stream<List<Video>> getVideos() {
    return _firestore.collection('videos').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Video(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          thumbnailUrl: data['thumbnailUrl'] ?? '',
          videoUrl: data['videoUrl'] ?? '',
          isPremium: data['isPremium'] ?? false,
        );
      }).toList();
    });
  }

  @override
  Future<Video?> getVideo(String id) async {
    final doc = await _firestore.collection('videos').doc(id).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    return Video(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      thumbnailUrl: data['thumbnailUrl'] ?? '',
      videoUrl: data['videoUrl'] ?? '',
      isPremium: data['isPremium'] ?? false,
    );
  }

  @override
  Future<void> addVideo(Video video) async {
    DocumentReference docRef;
    if (video.id.isEmpty) {
      docRef = _firestore.collection('videos').doc();
    } else {
      docRef = _firestore.collection('videos').doc(video.id);
    }

    await docRef.set({
      'title': video.title,
      'description': video.description,
      'thumbnailUrl': video.thumbnailUrl,
      'videoUrl': video.videoUrl,
      'isPremium': video.isPremium,
    });
  }

  @override
  Future<void> deleteVideo(String id) async {
    await _firestore.collection('videos').doc(id).delete();
  }
}

final firestoreVideosRepositoryProvider = Provider<VideosRepository>((ref) {
  return FirestoreVideosRepository(FirebaseFirestore.instance);
});
