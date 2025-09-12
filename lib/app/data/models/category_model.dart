import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/category.dart';

class CategoryModel {
  final String id;
  final String name;
  final String icon;
  final String color;
  final String userId;
  final bool isDefault;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.userId,
    this.isDefault = false,
  });

  // Entity'den Model'e dönüştür
  factory CategoryModel.fromEntity(Category category) {
    return CategoryModel(
      id: category.id,
      name: category.name,
      icon: category.icon,
      color: category.color,
      userId: category.userId,
      isDefault: category.isDefault,
    );
  }

  // Firestore'dan Model'e dönüştür
  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CategoryModel(
      id: doc.id,
      name: data['name'] as String,
      icon: data['icon'] as String,
      color: data['color'] as String,
      userId: data['userId'] as String,
      isDefault: data['isDefault'] as bool? ?? false,
    );
  }

  // Model'den Entity'e dönüştür
  Category toEntity() {
    return Category(
      id: id,
      name: name,
      icon: icon,
      color: color,
      userId: userId,
      isDefault: isDefault,
    );
  }

  // Model'den Firestore'a dönüştür
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'icon': icon,
      'color': color,
      'userId': userId,
      'isDefault': isDefault,
    };
  }

  // Kopyala
  CategoryModel copyWith({
    String? id,
    String? name,
    String? icon,
    String? color,
    String? userId,
    bool? isDefault,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      userId: userId ?? this.userId,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CategoryModel &&
        other.id == id &&
        other.name == name &&
        other.icon == icon &&
        other.color == color &&
        other.userId == userId &&
        other.isDefault == isDefault;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        icon.hashCode ^
        color.hashCode ^
        userId.hashCode ^
        isDefault.hashCode;
  }

  @override
  String toString() {
    return 'CategoryModel(id: $id, name: $name, icon: $icon, color: $color, userId: $userId, isDefault: $isDefault)';
  }
}
