class TagModel {
  final int? id;
  final String name;
  final int colorValue;

  TagModel({
    this.id,
    required this.name,
    required this.colorValue,
  });

  String get hexColor => colorValue.toRadixString(16);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'colorValue': colorValue,
    };
  }

  factory TagModel.fromMap(Map<String, dynamic> map) {
    return TagModel(
      id: map['id'],
      name: map['name'],
      colorValue: map['colorValue'],
    );
  }
}
