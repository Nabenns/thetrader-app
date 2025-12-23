import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'videos_controller.dart';
import 'videos_repository.dart' as model;
import '../auth/auth_repository.dart';
import 'widgets/video_card.dart';

class VideosScreen extends ConsumerStatefulWidget {
  const VideosScreen({super.key});

  @override
  ConsumerState<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends ConsumerState<VideosScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final videosAsync = ref.watch(videosProvider);
    final user = ref.watch(authRepositoryProvider).currentUser;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            expandedHeight: 120,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
              title: Text(
                'Video Classes',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.deepPurpleAccent,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.deepPurple.withOpacity(0.1),
                      Theme.of(context).scaffoldBackgroundColor,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search videos...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
          ),
          videosAsync.when(
            data: (videos) {
              final filteredVideos = videos.where((video) {
                return video.title
                        .toLowerCase()
                        .contains(_searchQuery.toLowerCase()) ||
                    video.description
                        .toLowerCase()
                        .contains(_searchQuery.toLowerCase());
              }).toList();

              if (filteredVideos.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.videocam_off, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No videos found'),
                      ],
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final model.Video video = filteredVideos[index];
                      final isLocked = video.isPremium &&
                          user?.role != 'premium' &&
                          user?.role != 'admin';

                      return VideoCard(
                        video: video,
                        isLocked: isLocked,
                        onTap: () {
                          if (isLocked) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'This video is for Premium users only.'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          } else {
                            context.push('/videos/${video.id}');
                          }
                        },
                      );
                    },
                    childCount: filteredVideos.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, stack) => SliverFillRemaining(
              child: Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
