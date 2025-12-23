import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'materials_repository.dart';

final materialsProvider = FutureProvider<List<Material>>((ref) async {
  final repository = ref.watch(materialsRepositoryProvider);
  return repository.getMaterials();
});

final materialProvider =
    FutureProvider.family<Material?, String>((ref, id) async {
  final repository = ref.watch(materialsRepositoryProvider);
  return repository.getMaterial(id);
});
