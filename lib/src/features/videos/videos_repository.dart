import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firestore_videos_repository.dart';

class Video {
  final String id;
  final String title;
  final String description;
  final String videoUrl;
  final String thumbnailUrl;
  final bool isPremium;

  Video({
    required this.id,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.thumbnailUrl,
    this.isPremium = true, // Videos are mostly premium
  });
}

abstract class VideosRepository {
  Stream<List<Video>> getVideos();
  Future<Video?> getVideo(String id);
  Future<void> addVideo(Video video);
  Future<void> deleteVideo(String id);
}

class MockVideosRepository implements VideosRepository {
  final List<Video> _videos = [
    Video(
      id: '1',
      title: 'Market Analysis - Week 1',
      description: 'Weekly breakdown of major pairs.',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', // Sample video
      thumbnailUrl: 'https://via.placeholder.com/150',
      isPremium: true,
    ),
    Video(
      id: '2',
      title: 'Scalping Strategy Live',
      description: 'Live trading session.',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      thumbnailUrl: 'https://via.placeholder.com/150',
      isPremium: true,
    ),
    Video(
      id: '3',
      title: 'Free Intro Class',
      description: 'Introduction to our platform.',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      thumbnailUrl: 'https://via.placeholder.com/150',
      isPremium: false,
    ),
  ];

  @override
  Stream<List<Video>> getVideos() {
    return Stream.value(_videos);
  }

  @override
  Future<Video?> getVideo(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      return _videos.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> addVideo(Video video) async {
    _videos.add(video);
  }

  @override
  Future<void> deleteVideo(String id) async {
    _videos.removeWhere((v) => v.id == id);
  }
}

final videosRepositoryProvider = Provider<VideosRepository>((ref) {
  return ref.watch(firestoreVideosRepositoryProvider);
});
