import '../../data/models/user_progress_model.dart';
import '../../data/models/reward_item_model.dart';
import '../../data/repositories/gamification_repository.dart';
import 'achievement_engine.dart';

/// Service for granting rewards and managing cosmetics
class RewardService {
  final GamificationRepository _repository;

  RewardService(this._repository);

  /// Grant achievement rewards (XP, coins, items)
  Future<void> grantAchievementRewards(AchievementUnlockResult achievement) async {
    final progress = await _repository.getUserProgress();
    
    // Grant XP
    if (achievement.xpReward > 0) {
      final newProgress = progress.copyWith(
        totalXp: progress.totalXp + achievement.xpReward,
        updatedAt: DateTime.now(),
      );
      await _repository.updateUserProgress(newProgress);
    }
    
    // Grant coins
    if (achievement.coinReward > 0) {
      final updatedProgress = await _repository.getUserProgress(); // Re-fetch to get latest
      final newProgress = updatedProgress.copyWith(
        coins: updatedProgress.coins + achievement.coinReward,
        updatedAt: DateTime.now(),
      );
      await _repository.updateUserProgress(newProgress);
    }
    
    // Grant reward item (if any)
    if (achievement.rewardItemId != null) {
      await _repository.addToInventory(achievement.rewardItemId!);
    }
  }

  /// Purchase item from shop
  Future<PurchaseResult> purchaseItem(String itemId) async {
    final item = await _repository.getRewardItem(itemId);
    
    if (item == null) {
      return PurchaseResult(
        success: false,
        message: 'Item not found',
      );
    }
    
    if (!item.isPurchasable) {
      return PurchaseResult(
        success: false,
        message: 'This item cannot be purchased',
      );
    }
    
    // Check if user already owns it (for non-consumables)
    if (!item.isConsumable) {
      final existing = await _repository.getInventoryItem(itemId);
      if (existing != null) {
        return PurchaseResult(
          success: false,
          message: 'You already own this item',
        );
      }
    }
    
    // Check if user has enough coins
    final progress = await _repository.getUserProgress();
    if (progress.coins < item.coinPrice) {
      return PurchaseResult(
        success: false,
        message: 'Not enough coins (need ${item.coinPrice}, have ${progress.coins})',
      );
    }
    
    // Deduct coins
    final newProgress = progress.copyWith(
      coins: progress.coins - item.coinPrice,
      updatedAt: DateTime.now(),
    );
    await _repository.updateUserProgress(newProgress);
    
    // Add to inventory
    await _repository.addToInventory(itemId);
    
    return PurchaseResult(
      success: true,
      message: 'Purchase successful!',
      item: item,
    );
  }

  /// Equip a cosmetic item
  Future<EquipResult> equipCosmetic(String itemId) async {
    final item = await _repository.getRewardItem(itemId);
    
    if (item == null) {
      return EquipResult(success: false, message: 'Item not found');
    }
    
    if (item.isConsumable) {
      return EquipResult(success: false, message: 'Cannot equip consumable items');
    }
    
    // Check ownership
    final inventoryItem = await _repository.getInventoryItem(itemId);
    if (inventoryItem == null) {
      return EquipResult(success: false, message: 'You do not own this item');
    }
    
    // Equip the item
    await _repository.equipItem(itemId, item.type);
    
    return EquipResult(
      success: true,
      message: 'Item equipped!',
      item: item,
    );
  }

  /// Use a consumable item
  Future<UseResult> useConsumable(String itemId) async {
    final item = await _repository.getRewardItem(itemId);
    
    if (item == null) {
      return UseResult(success: false, message: 'Item not found');
    }
    
    if (!item.isConsumable) {
      return UseResult(success: false, message: 'This item is not consumable');
    }
    
    // Check ownership and quantity
    final inventoryItem = await _repository.getInventoryItem(itemId);
    if (inventoryItem == null || inventoryItem.quantity <= 0) {
      return UseResult(success: false, message: 'You do not have this item');
    }
    
    // Use the consumable
    final success = await _repository.useConsumable(itemId);
    
    if (!success) {
      return UseResult(success: false, message: 'Failed to use item');
    }
    
    return UseResult(
      success: true,
      message: 'Item used!',
      item: item,
      remainingQuantity: inventoryItem.quantity - 1,
    );
  }

  /// Claim achievement reward (for rare items requiring explicit claim)
  Future<ClaimResult> claimAchievementReward(String achievementId) async {
    final progress = await _repository.getAchievementProgress(achievementId);
    
    if (progress == null || !progress.isUnlocked) {
      return ClaimResult(success: false, message: 'Achievement not unlocked');
    }
    
    if (progress.isClaimed) {
      return ClaimResult(success: false, message: 'Reward already claimed');
    }
    
    // Mark as claimed
    final updated = progress.copyWith(
      isClaimed: true,
      claimedAt: DateTime.now(),
    );
    await _repository.updateAchievementProgress(updated);
    
    // Get achievement definition for rewards
    final definition = await _repository.getAchievementDefinition(achievementId);
    if (definition == null) {
      return ClaimResult(success: false, message: 'Achievement definition not found');
    }
    
    // Grant rewards
    final userProgress = await _repository.getUserProgress();
    final newProgress = userProgress.copyWith(
      totalXp: userProgress.totalXp + definition.xpReward,
      coins: userProgress.coins + definition.coinReward,
      updatedAt: DateTime.now(),
    );
    await _repository.updateUserProgress(newProgress);
    
    // Grant reward item if any
    if (definition.rewardItemId != null) {
      await _repository.addToInventory(definition.rewardItemId!);
    }
    
    return ClaimResult(
      success: true,
      message: 'Reward claimed!',
      xpGained: definition.xpReward,
      coinsGained: definition.coinReward,
      itemGained: definition.rewardItemId,
    );
  }
}

/// Purchase result
class PurchaseResult {
  final bool success;
  final String message;
  final RewardItemModel? item;

  PurchaseResult({
    required this.success,
    required this.message,
    this.item,
  });
}

/// Equip result
class EquipResult {
  final bool success;
  final String message;
  final RewardItemModel? item;

  EquipResult({
    required this.success,
    required this.message,
    this.item,
  });
}

/// Use consumable result
class UseResult {
  final bool success;
  final String message;
  final RewardItemModel? item;
  final int remainingQuantity;

  UseResult({
    required this.success,
    required this.message,
    this.item,
    this.remainingQuantity = 0,
  });
}

/// Claim achievement reward result
class ClaimResult {
  final bool success;
  final String message;
  final int xpGained;
  final int coinsGained;
  final String? itemGained;

  ClaimResult({
    required this.success,
    required this.message,
    this.xpGained = 0,
    this.coinsGained = 0,
    this.itemGained,
  });
}
