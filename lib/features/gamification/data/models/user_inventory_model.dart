import 'package:sqflite/sqflite.dart';

/// User's inventory of owned items
class UserInventoryModel {
  final int? id;
  final String itemId; // References reward_items.id
  final int quantity; // For consumables; always 1 for cosmetics
  final bool isEquipped; // For cosmetics (themes, icons)
  final DateTime? equippedAt;
  final DateTime acquiredAt;

  UserInventoryModel({
    this.id,
    required this.itemId,
    this.quantity = 1,
    this.isEquipped = false,
    this.equippedAt,
    DateTime? acquiredAt,
  }) : acquiredAt = acquiredAt ?? DateTime.now();

  // Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'itemId': itemId,
      'quantity': quantity,
      'isEquipped': isEquipped ? 1 : 0,
      'equippedAt': equippedAt?.toIso8601String(),
      'acquiredAt': acquiredAt.toIso8601String(),
    };
  }

  // Create from database map
  factory UserInventoryModel.fromMap(Map<String, dynamic> map) {
    return UserInventoryModel(
      id: map['id'] as int?,
      itemId: map['itemId'] as String,
      quantity: map['quantity'] as int,
      isEquipped: (map['isEquipped'] as int) == 1,
      equippedAt: map['equippedAt'] != null
          ? DateTime.parse(map['equippedAt'] as String)
          : null,
      acquiredAt: DateTime.parse(map['acquiredAt'] as String),
    );
  }

  // CopyWith for updates
  UserInventoryModel copyWith({
    int? id,
    String? itemId,
    int? quantity,
    bool? isEquipped,
    DateTime? equippedAt,
    DateTime? acquiredAt,
  }) {
    return UserInventoryModel(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      quantity: quantity ?? this.quantity,
      isEquipped: isEquipped ?? this.isEquipped,
      equippedAt: equippedAt ?? this.equippedAt,
      acquiredAt: acquiredAt ?? this.acquiredAt,
    );
  }

  // SQL table creation
  static String get createTableSql => '''
    CREATE TABLE user_inventory (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      itemId TEXT NOT NULL,
      quantity INTEGER NOT NULL DEFAULT 1,
      isEquipped INTEGER NOT NULL DEFAULT 0,
      equippedAt TEXT,
      acquiredAt TEXT NOT NULL,
      FOREIGN KEY (itemId) REFERENCES reward_items(id)
    )
  ''';

  // Index for fast equipped item queries
  static String get createIndexSql => '''
    CREATE INDEX idx_user_inventory_equipped ON user_inventory(isEquipped)
  ''';
}
