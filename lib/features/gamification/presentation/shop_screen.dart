import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/reward_item_model.dart';
import '../data/repositories/gamification_repository.dart';
import '../domain/services/reward_service.dart';
import '../../../core/database/database_helper.dart';

/// Provider for shop data
final shopProvider = FutureProvider<ShopData>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  final repo = GamificationRepository(db);
  
  final items = await repo.getAllRewardItems();
  final inventory = await repo.getUserInventory();
  final progress = await repo.getUserProgress();
  
  return ShopData(
    items: items,
    ownedItemIds: inventory.map((i) => i.itemId).toList(),
    coins: progress.coins,
  );
});

/// Shop screen for purchasing themes, icons, and consumables
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shopAsync = ref.watch(shopProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Themes'),
            Tab(text: 'Icons'),
            Tab(text: 'Consumables'),
          ],
        ),
      ),
      body: shopAsync.when(
        data: (data) {
          return Column(
            children: [
              // Coin Balance
              _buildCoinBalance(data.coins),
              
              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildItemGrid(
                      data.items.where((i) => i.type == RewardItemType.theme).toList(),
                      data,
                    ),
                    _buildItemGrid(
                      data.items.where((i) => i.type == RewardItemType.icon).toList(),
                      data,
                    ),
                    _buildItemGrid(
                      data.items.where((i) => 
                        i.type == RewardItemType.streakFreeze ||
                        i.type == RewardItemType.xpBooster ||
                        i.type == RewardItemType.coinBooster
                      ).toList(),
                      data,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildCoinBalance(int coins) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.amber.shade900.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade700),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.monetization_on, color: Colors.amber.shade300, size: 28),
          const SizedBox(width: 12),
          Text(
            '$coins Coins',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemGrid(List<RewardItemModel> items, ShopData data) {
    if (items.isEmpty) {
      return const Center(child: Text('No items available'));
    }

    // Filter purchasable items first
    final purchasable = items.where((i) => i.isPurchasable).toList();
    final exclusive = items.where((i) => !i.isPurchasable).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (purchasable.isNotEmpty) ...[
          const Text(
            'Available for Purchase',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: purchasable.length,
            itemBuilder: (context, index) {
              return _buildItemCard(purchasable[index], data);
            },
          ),
        ],
        
        if (exclusive.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'Exclusive Rewards',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: exclusive.length,
            itemBuilder: (context, index) {
              return _buildItemCard(exclusive[index], data);
            },
          ),
        ],
      ],
    );
  }

  Widget _buildItemCard(RewardItemModel item, ShopData data) {
    final isOwned = data.ownedItemIds.contains(item.id);
    final canAfford = data.coins >= item.coinPrice;

    return GestureDetector(
      onTap: () => _showItemDetails(item, data),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getItemColor(item.type).withOpacity(0.5),
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Icon(
                _getItemIcon(item.type),
                size: 48,
                color: _getItemColor(item.type),
              ),
              
              const SizedBox(height: 8),
              
              // Name
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const Spacer(),
              
              // Description
              Text(
                item.description,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 8),
              
              // Price or Status
              if (isOwned)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'OWNED',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                )
              else if (!item.isPurchasable)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'EXCLUSIVE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    Icon(
                      Icons.monetization_on,
                      size: 16,
                      color: canAfford ? Colors.amber.shade300 : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${item.coinPrice}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: canAfford ? Colors.white : Colors.grey,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showItemDetails(RewardItemModel item, ShopData data) {
    final isOwned = data.ownedItemIds.contains(item.id);
    final canAfford = data.coins >= item.coinPrice;

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getItemIcon(item.type),
                  size: 48,
                  color: _getItemColor(item.type),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            Text(
              item.description,
              style: const TextStyle(fontSize: 16),
            ),
            
            const SizedBox(height: 24),
            
            if (!isOwned && item.isPurchasable)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: canAfford ? () => _purchaseItem(item.id) : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                  child: Text(
                    canAfford 
                        ? 'Purchase for ${item.coinPrice} Coins'
                        : 'Not enough coins',
                  ),
                ),
              ),
            
            if (isOwned && !item.isConsumable)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _equipItem(item.id),
                  child: const Text('Equip'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _purchaseItem(String itemId) async {
    final db = await ref.read(databaseProvider.future);
    final repo = GamificationRepository(db);
    final rewardService = RewardService(repo);
    
    final result = await rewardService.purchaseItem(itemId);
    
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
    
    if (result.success) {
      Navigator.pop(context);
      ref.invalidate(shopProvider);
    }
  }

  Future<void> _equipItem(String itemId) async {
    final db = await ref.read(databaseProvider.future);
    final repo = GamificationRepository(db);
    final rewardService = RewardService(repo);
    
    final item = await repo.getRewardItem(itemId);
    if (item == null) return;
    
    final result = await rewardService.equipCosmetic(itemId);
    
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
    
    if (result.success) {
      Navigator.pop(context);
    }
  }

  IconData _getItemIcon(RewardItemType type) {
    switch (type) {
      case RewardItemType.theme:
        return Icons.palette;
      case RewardItemType.icon:
        return Icons.emoji_events;
      case RewardItemType.streakFreeze:
        return Icons.ac_unit;
      case RewardItemType.xpBooster:
        return Icons.bolt;
      case RewardItemType.coinBooster:
        return Icons.monetization_on;
    }
  }

  Color _getItemColor(RewardItemType type) {
    switch (type) {
      case RewardItemType.theme:
        return Colors.purple;
      case RewardItemType.icon:
        return Colors.amber;
      case RewardItemType.streakFreeze:
        return Colors.blue;
      case RewardItemType.xpBooster:
        return Colors.orange;
      case RewardItemType.coinBooster:
        return Colors.yellow;
    }
  }
}

class ShopData {
  final List<RewardItemModel> items;
  final List<String> ownedItemIds;
  final int coins;

  ShopData({
    required this.items,
    required this.ownedItemIds,
    required this.coins,
  });
}
