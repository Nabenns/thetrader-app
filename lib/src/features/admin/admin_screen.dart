import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../materials/materials_repository.dart' as model;
import '../materials/materials_controller.dart';
import '../videos/videos_repository.dart';
import '../videos/videos_controller.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Materials'),
            Tab(text: 'Videos'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _MaterialsTab(),
          _VideosTab(),
        ],
      ),
    );
  }
}

class _MaterialsTab extends ConsumerWidget {
  const _MaterialsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upload New Material',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const _UploadMaterialForm(),
          const Divider(height: 48, thickness: 2),
          const Text(
            'Manage Materials',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const _MaterialsList(),
        ],
      ),
    );
  }
}

class _VideosTab extends ConsumerWidget {
  const _VideosTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upload New Video',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const _UploadVideoForm(),
          const Divider(height: 48, thickness: 2),
          const Text(
            'Manage Videos',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const _VideosList(),
        ],
      ),
    );
  }
}

class _MaterialsList extends ConsumerWidget {
  const _MaterialsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final materialsAsync = ref.watch(materialsProvider);

    return materialsAsync.when(
      data: (materials) {
        if (materials.isEmpty) {
          return const Text('No materials found.');
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: materials.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final material = materials[index];
            return ListTile(
              title: Text(material.title),
              subtitle: Text(material.category),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Material?'),
                      content: Text(
                          'Are you sure you want to delete "${material.title}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete',
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await ref
                        .read(model.materialsRepositoryProvider)
                        .deleteMaterial(material.id);
                    // Force refresh is handled by StreamProvider if implemented, otherwise invalidate
                    ref.invalidate(materialsProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Material deleted')),
                      );
                    }
                  }
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Text('Error: $err'),
    );
  }
}

class _VideosList extends ConsumerWidget {
  const _VideosList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(videosProvider);

    return videosAsync.when(
      data: (videos) {
        if (videos.isEmpty) {
          return const Text('No videos found.');
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: videos.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final video = videos[index];
            return ListTile(
              leading: video.thumbnailUrl.isNotEmpty
                  ? Image.network(video.thumbnailUrl,
                      width: 50, fit: BoxFit.cover)
                  : const Icon(Icons.video_library),
              title: Text(video.title),
              subtitle: Text(video.isPremium ? 'Premium' : 'Free'),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Video?'),
                      content: Text(
                          'Are you sure you want to delete "${video.title}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete',
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await ref
                        .read(videosRepositoryProvider)
                        .deleteVideo(video.id);
                    // StreamProvider updates automatically
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Video deleted')),
                      );
                    }
                  }
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Text('Error: $err'),
    );
  }
}

class _UploadMaterialForm extends ConsumerStatefulWidget {
  const _UploadMaterialForm();

  @override
  ConsumerState<_UploadMaterialForm> createState() =>
      _UploadMaterialFormState();
}

class _UploadMaterialFormState extends ConsumerState<_UploadMaterialForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contentController = TextEditingController();
  final _pdfUrlController = TextEditingController();
  String _selectedCategory = 'Basic';
  bool _isPremium = false;
  bool _isLoading = false;

  final List<String> _categories = ['Basic', 'Technical', 'Risk', 'Strategy'];

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final material = model.Material(
          id: DateTime.now().millisecondsSinceEpoch.toString(), // Temp ID
          title: _titleController.text,
          description: _descriptionController.text,
          category: _selectedCategory,
          content: _contentController.text,
          pdfUrl: _pdfUrlController.text,
          isPremium: _isPremium,
        );

        await ref.read(model.materialsRepositoryProvider).addMaterial(material);
        ref.invalidate(materialsProvider); // Refresh list

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Material uploaded successfully!')),
          );
          _formKey.currentState!.reset();
          _titleController.clear();
          _descriptionController.clear();
          _contentController.clear();
          _pdfUrlController.clear();
          setState(() {
            _isPremium = false;
            _selectedCategory = 'Basic';
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: const InputDecoration(labelText: 'Category'),
            items: _categories.map((String category) {
              return DropdownMenuItem<String>(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedCategory = newValue!;
              });
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _contentController,
            decoration: const InputDecoration(labelText: 'Content (Text Body)'),
            maxLines: 5,
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _pdfUrlController,
            decoration: const InputDecoration(
              labelText: 'PDF URL (Optional)',
              hintText: 'https://example.com/file.pdf',
            ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Premium Content'),
            value: _isPremium,
            onChanged: (v) => setState(() => _isPremium = v),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Upload Material'),
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadVideoForm extends ConsumerStatefulWidget {
  const _UploadVideoForm();

  @override
  ConsumerState<_UploadVideoForm> createState() => _UploadVideoFormState();
}

class _UploadVideoFormState extends ConsumerState<_UploadVideoForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _thumbnailUrlController = TextEditingController();
  bool _isPremium = false;
  bool _isLoading = false;

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final video = Video(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text,
          description: _descriptionController.text,
          videoUrl: _videoUrlController.text,
          thumbnailUrl: _thumbnailUrlController.text,
          isPremium: _isPremium,
        );

        await ref.read(videosRepositoryProvider).addVideo(video);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Video uploaded successfully!')),
          );
          _formKey.currentState!.reset();
          _titleController.clear();
          _descriptionController.clear();
          _videoUrlController.clear();
          _thumbnailUrlController.clear();
          setState(() => _isPremium = false);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _videoUrlController,
            decoration: const InputDecoration(
              labelText: 'Video URL or Embed Code',
              hintText: 'Paste the full Streamable embed code here',
              helperText: 'Supports direct URLs or <iframe> embed codes.',
            ),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _thumbnailUrlController,
            decoration:
                const InputDecoration(labelText: 'Thumbnail URL (Optional)'),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Premium Content'),
            value: _isPremium,
            onChanged: (v) => setState(() => _isPremium = v),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Upload Video'),
            ),
          ),
        ],
      ),
    );
  }
}
