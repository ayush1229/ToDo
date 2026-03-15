import '../models/reward_item_model.dart';
import 'dart:convert';

/// Seeds for reward items (themes, icons, consumables)
class RewardItemSeeds {
  static List<RewardItemModel> getAll() {
    return [
      // ========== THEMES ==========
      ...getThemes(),
      
      // ========== ICONS ==========
      ...getIcons(),
      
      // ========== CONSUMABLES ==========
      ...getConsumables(),
    ];
  }

  // THEMES: Cosmetic app themes
  static List<RewardItemModel> getThemes() {
    return [
      RewardItemModel(
        id: 'theme_dark_ocean',
        name: 'Dark Ocean',
        description: 'Deep blue dark theme with ocean vibes',
        type: RewardItemType.theme,
        coinPrice: 100,
        isPurchasable: true,
        metadata: jsonEncode({
          'primaryColor': '#001F3F',
          'accentColor': '#0074D9',
          'backgroundColor': '#000814',
        }),
      ),
      RewardItemModel(
        id: 'theme_forest_green',
        name: 'Forest Green',
        description: 'Calm green theme inspired by nature',
        type: RewardItemType.theme,
        coinPrice: 100,
        isPurchasable: true,
        metadata: jsonEncode({
          'primaryColor': '#2D4520',
          'accentColor': '#6AB547',
          'backgroundColor': '#1C2E13',
        }),
      ),
      RewardItemModel(
        id: 'theme_sunset_orange',
        name: 'Sunset Orange',
        description: 'Warm orange theme for productivity',
        type: RewardItemType.theme,
        coinPrice: 100,
        isPurchasable: true,
        metadata: jsonEncode({
          'primaryColor': '#FF6B35',
          'accentColor': '#FFB30F',
          'backgroundColor': '#2C1810',
        }),
      ),
      RewardItemModel(
        id: 'theme_royal_purple',
        name: 'Royal Purple',
        description: 'Elegant purple theme for focus',
        type: RewardItemType.theme,
        coinPrice: 150,
        isPurchasable: true,
        metadata: jsonEncode({
          'primaryColor': '#5B2C6F',
          'accentColor': '#A569BD',
          'backgroundColor': '#1C0A23',
        }),
      ),
      RewardItemModel(
        id: 'theme_centurion_gold',
        name: 'Centurion Gold',
        description: 'Exclusive gold theme - Achievement reward',
        type: RewardItemType.theme,
        coinPrice: 0,
        isPurchasable: false,
        metadata: jsonEncode({
          'primaryColor': '#FFD700',
          'accentColor': '#FFA500',
          'backgroundColor': '#1A1300',
        }),
      ),
      RewardItemModel(
        id: 'theme_legendary_platinum',
        name: 'Legendary Platinum',
        description: 'Ultra-rare platinum theme - Achievement reward',
        type: RewardItemType.theme,
        coinPrice: 0,
        isPurchasable: false,
        metadata: jsonEncode({
          'primaryColor': '#E5E4E2',
          'accentColor': '#C0C0C0',
          'backgroundColor': '#18181A',
        }),
      ),
      RewardItemModel(
        id: 'theme_grand_master_diamond',
        name: 'Grand Master Diamond',
        description: 'The ultimate theme - For true masters only',
        type: RewardItemType.theme,
        coinPrice: 0,
        isPurchasable: false,
        metadata: jsonEncode({
          'primaryColor': '#B9F2FF',
          'accentColor': '#4DD0E1',
          'backgroundColor': '#0A1628',
        }),
      ),
      RewardItemModel(
        id: 'theme_monk_zen',
        name: 'Monk Zen',
        description: 'Minimalist zen theme for focus masters',
        type: RewardItemType.theme,
        coinPrice: 0,
        isPurchasable: false,
        metadata: jsonEncode({
          'primaryColor': '#8D6E63',
          'accentColor': '#BCAAA4',
          'backgroundColor': '#1C1411',
        }),
      ),
      RewardItemModel(
        id: 'theme_streak_flame',
        name: 'Streak Flame',
        description: 'Fiery theme for streak warriors',
        type: RewardItemType.theme,
        coinPrice: 0,
        isPurchasable: false,
        metadata: jsonEncode({
          'primaryColor': '#D32F2F',
          'accentColor': '#FF5722',
          'backgroundColor': '#1A0A0A',
        }),
      ),
      RewardItemModel(
        id: 'theme_legendary_phoenix',
        name: 'Legendary Phoenix',
        description: 'Phoenix rising theme - For 100-day streaks',
        type: RewardItemType.theme,
        coinPrice: 0,
        isPurchasable: false,
        metadata: jsonEncode({
          'primaryColor': '#FF6F00',
          'accentColor': '#FFD54F',
          'backgroundColor': '#1F1408',
        }),
      ),
      RewardItemModel(
        id: 'theme_birthday_celebration',
        name: 'Birthday Celebration',
        description: 'Special birthday theme with confetti',
        type: RewardItemType.theme,
        coinPrice: 0,
        isPurchasable: false,
        metadata: jsonEncode({
          'primaryColor': '#FF4081',
          'accentColor': '#FFD700',
          'backgroundColor': '#1A051A',
        }),
      ),
      RewardItemModel(
        id: 'theme_anniversary_gold',
        name: 'Anniversary Gold',
        description: 'Celebrate 1 year of productivity',
        type: RewardItemType.theme,
        coinPrice: 0,
        isPurchasable: false,
        metadata: jsonEncode({
          'primaryColor': '#FFB300',
          'accentColor': '#FDD835',
          'backgroundColor': '#1A1200',
        }),
      ),
    ];
  }

  // ICONS: Cosmetic app icons
  static List<RewardItemModel> getIcons() {
    return [
      RewardItemModel(
        id: 'icon_rocket',
        name: 'Rocket Icon',
        description: 'Launch your productivity to space',
        type: RewardItemType.icon,
        coinPrice: 50,
        isPurchasable: true,
        metadata: jsonEncode({'iconName': 'rocket'}),
      ),
      RewardItemModel(
        id: 'icon_star',
        name: 'Gold Star Icon',
        description: 'Be a shining star',
        type: RewardItemType.icon,
        coinPrice: 50,
        isPurchasable: true,
        metadata: jsonEncode({'iconName': 'star'}),
      ),
      RewardItemModel(
        id: 'icon_trophy',
        name: 'Trophy Icon',
        description: 'Champion status',
        type: RewardItemType.icon,
        coinPrice: 75,
        isPurchasable: true,
        metadata: jsonEncode({'iconName': 'trophy'}),
      ),
      RewardItemModel(
        id: 'icon_diamond',
        name: 'Diamond Icon',
        description: 'Shine bright like a diamond',
        type: RewardItemType.icon,
        coinPrice: 100,
        isPurchasable: true,
        metadata: jsonEncode({'iconName': 'diamond'}),
      ),
      RewardItemModel(
        id: 'icon_crown',
        name: 'Crown Icon',
        description: 'Royalty deserves a crown',
        type: RewardItemType.icon,
        coinPrice: 150,
        isPurchasable: true,
        metadata: jsonEncode({'iconName': 'crown'}),
      ),
    ];
  }

  // CONSUMABLES: Streak freezes and boosters
  static List<RewardItemModel> getConsumables() {
    return [
      RewardItemModel(
        id: 'consumable_streak_freeze',
        name: 'Streak Freeze',
        description: 'Protect your streak from breaking (1 day)',
        type: RewardItemType.streakFreeze,
        coinPrice: 50,
        isPurchasable: true,
        isConsumable: true,
        metadata: jsonEncode({
          'duration': 1, // days
          'description': 'Automatically consumed if you miss a day',
        }),
      ),
      RewardItemModel(
        id: 'booster_xp_2x',
        name: 'XP Booster (2x)',
        description: 'Double XP for 24 hours',
        type: RewardItemType.xpBooster,
        coinPrice: 100,
        isPurchasable: true,
        isConsumable: true,
        metadata: jsonEncode({
          'multiplier': 2.0,
          'duration': 24, // hours
        }),
      ),
      RewardItemModel(
        id: 'booster_xp_3x',
        name: 'XP Booster (3x)',
        description: 'Triple XP for 12 hours',
        type: RewardItemType.xpBooster,
        coinPrice: 200,
        isPurchasable: true,
        isConsumable: true,
        metadata: jsonEncode({
          'multiplier': 3.0,
          'duration': 12, // hours
        }),
      ),
      RewardItemModel(
        id: 'booster_coin_2x',
        name: 'Coin Booster (2x)',
        description: 'Double coins from achievements for 24 hours',
        type: RewardItemType.coinBooster,
        coinPrice: 75,
        isPurchasable: true,
        isConsumable: true,
        metadata: jsonEncode({
          'multiplier': 2.0,
          'duration': 24, // hours
        }),
      ),
      RewardItemModel(
        id: 'booster_focus_2x',
        name: 'Focus Booster',
        description: 'Double focus session XP for 48 hours',
        type: RewardItemType.xpBooster,
        coinPrice: 0,
        isPurchasable: false,
        isConsumable: true,
        metadata: jsonEncode({
          'multiplier': 2.0,
          'duration': 48, // hours
          'focusOnly': true,
        }),
      ),
    ];
  }
}
