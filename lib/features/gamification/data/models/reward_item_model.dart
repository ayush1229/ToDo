import 'package:sqflite/sqflite.dart';

/// Reward item catalog (cosmetics + consumables)
enum RewardItemType {
  theme,
  icon,
  streakFreeze,
  xpBooster,
  coinBooster,
}

class RewardItemModel {
  final String id; // e.g., 'theme_dark_blue', 'booster_xp_2x'
  final String name;
  final String description;
  final RewardItemType type;
  final int coinPrice;
  final bool isPurchasable; // false for achievement-only rewards
  final bool isConsumable; // true for boosters, freezes
  
  // Type-specific data (stored as JSON)
  final String? metadata; // e.g., theme colors, booster multiplier (2.0), duration (1 hour)
  
  final String? iconPath;

  RewardItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.coinPrice = 0,
    this.isPurchasable = true,
    this.isConsumable = false,
    this.metadata,
    this.iconPath,
  });

  // Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.index,
      'coinPrice': coinPrice,
      'isPurchasable': isPurchasable ? 1 : 0,
      'isConsumable': isConsumable ? 1 : 0,
      'metadata': metadata,
      'iconPath': iconPath,
    };
  }

  // Create from database map
  factory RewardItemModel.fromMap(Map<String, dynamic> map) {
    return RewardItemModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      type: RewardItemType.values[map['type'] as int],
      coinPrice: map['coinPrice'] as int? ?? 0,
      isPurchasable: (map['isPurchasable'] as int) == 1,
      isConsumable: (map['isConsumable'] as int) == 1,
      metadata: map['metadata'] as String?,
      iconPath: map['iconPath'] as String?,
    );
  }

  // SQL table creation
  static String get createTableSql => '''
    CREATE TABLE reward_items (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT NOT NULL,
      type INTEGER NOT NULL,
      coinPrice INTEGER NOT NULL DEFAULT 0,
      isPurchasable INTEGER NOT NULL DEFAULT 1,
      isConsumable INTEGER NOT NULL DEFAULT 0,
      metadata TEXT,
      iconPath TEXT
    )
  ''';
}
