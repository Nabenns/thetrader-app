import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firestore_materials_repository.dart';

class Material {
  final String id;
  final String title;
  final String description;
  final String category; // 'Basic', 'Technical', 'Risk', 'Strategy'
  final String content; // For text materials
  final String? pdfUrl; // For PDF materials
  final bool isPremium;

  Material({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.content,
    this.pdfUrl,
    this.isPremium = false,
  });
}

abstract class MaterialsRepository {
  Future<List<Material>> getMaterials();
  Future<Material?> getMaterial(String id);
  Future<void> addMaterial(Material material);
  Future<void> deleteMaterial(String id);
}

class MockMaterialsRepository implements MaterialsRepository {
  final List<Material> _materials = [
    Material(
      id: '1',
      title: 'Introduction to Trading',
      description: 'Learn the basics of financial markets.',
      category: 'Basic',
      content: 'Trading is the buying and selling of financial instruments...',
      isPremium: false,
    ),
    Material(
      id: '2',
      title: 'Candlestick Patterns',
      description: 'Master the art of reading charts.',
      category: 'Technical',
      content: 'Candlestick patterns are used to predict market movements...',
      isPremium: true,
    ),
    Material(
      id: '3',
      title: 'Risk Management 101',
      description: 'Protect your capital.',
      category: 'Risk',
      content: 'Never risk more than 1-2% of your account per trade...',
      isPremium: false,
    ),
    Material(
      id: '4',
      title: 'Advanced Moving Averages',
      description: 'Using MA for trend identification.',
      category: 'Strategy',
      content: 'Moving averages smooth out price data...',
      isPremium: true,
    ),
  ];

  @override
  Future<List<Material>> getMaterials() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _materials;
  }

  @override
  Future<Material?> getMaterial(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      return _materials.firstWhere((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> addMaterial(Material material) async {
    _materials.add(material);
  }

  @override
  Future<void> deleteMaterial(String id) async {
    _materials.removeWhere((m) => m.id == id);
  }
}

final materialsRepositoryProvider = Provider<MaterialsRepository>((ref) {
  return ref.watch(firestoreMaterialsRepositoryProvider);
});
