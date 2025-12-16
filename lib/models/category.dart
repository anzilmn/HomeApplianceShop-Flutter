// models/category.dart

class Category {
  int? id;
  final String name;
  final String? iconPath;

  Category({
    this.id,
    required this.name,
    this.iconPath,
  });

  // Convert a Category object into a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_path': iconPath,
    };
  }

  // Convert a Map into a Category object
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      iconPath: map['icon_path'] as String?,
    );
  }
}