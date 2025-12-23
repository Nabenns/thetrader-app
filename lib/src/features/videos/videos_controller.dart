import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'videos_repository.dart';

final videosProvider = StreamProvider<List<Video>>((ref) {
  final repository = ref.watch(videosRepositoryProvider);
  return repository.getVideos();
});

final videoProvider = FutureProvider.family<Video?, String>((ref, id) async {
  final repository = ref.watch(videosRepositoryProvider);
  return repository.getVideo(id);
});
