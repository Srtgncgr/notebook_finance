class Category {
  final String id;
  final String name;
  final String icon;
  final String color;
  final String userId;
  final bool isDefault;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.userId,
    this.isDefault = false,
  });

  Category copyWith({
    String? id,
    String? name,
    String? icon,
    String? color,
    String? userId,
    bool? isDefault,
  }) {
    return Category(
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
    return other is Category &&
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
    return 'Category(id: $id, name: $name, icon: $icon, color: $color, userId: $userId, isDefault: $isDefault)';
  }
}
