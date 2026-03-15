import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import '../../domain/services/xp_calculator.dart';
import '../../domain/services/level_service.dart';
import '../../domain/services/achievement_engine.dart';
import '../../data/models/achievement_definition_model.dart';

/// Result object containing all gamification feedback
class GamificationResult {
  final int xpGained;
  final String xpBreakdown;
  final bool didLevelUp;
  final int? oldLevel;
  final int? newLevel;
  final int? coinsGained;
  final List<AchievementUnlockResult> achievementsUnlocked;
  final bool streakIncreased;
  final int? newStreak;

  GamificationResult({
    required this.xpGained,
    required this.xpBreakdown,
    this.didLevelUp = false,
    this.oldLevel,
    this.newLevel,
    this.coinsGained,
    this.achievementsUnlocked = const [],
    this.streakIncreased = false,
    this.newStreak,
  });

  bool get hasAnyFeedback => 
      xpGained > 0 || 
      didLevelUp || 
      achievementsUnlocked.isNotEmpty ||
      streakIncreased;
}

/// Widget that displays staggered gamification feedback
class GamificationResultWidget extends StatefulWidget {
  final GamificationResult result;
  final VoidCallback? onComplete;

  const GamificationResultWidget({
    Key? key,
    required this.result,
    this.onComplete,
  }) : super(key: key);

  @override
  State<GamificationResultWidget> createState() => _GamificationResultWidgetState();
}

class _GamificationResultWidgetState extends State<GamificationResultWidget>
    with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _xpBarController;
  late AnimationController _coinFountainController;
  
  bool _showXpBar = false;
  bool _showAchievements = false;

  @override
  void initState() {
    super.initState();
    
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _xpBarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _coinFountainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _startAnimationSequence();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _xpBarController.dispose();
    _coinFountainController.dispose();
    super.dispose();
  }

  void _startAnimationSequence() async {
    if (!widget.result.hasAnyFeedback) {
      widget.onComplete?.call();
      return;
    }

    // 0ms: Immediate - Task completion sound + haptic
    _playCompletionSound();
    _triggerHaptic();

    // 200ms: XP bar fills + coin fountain
    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted) {
      setState(() {
        _showXpBar = true;
      });
      _xpBarController.forward();
      _coinFountainController.forward();
    }

    // 500ms: Level-up confetti (if applicable)
    if (widget.result.didLevelUp) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) {
        _confettiController.play();
        _playLevelUpSound();
        _triggerHaptic(intensity: HapticFeedbackIntensity.heavy);
      }
    }

    // 1000ms: Achievement toasts
    if (widget.result.achievementsUnlocked.isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        setState(() {
          _showAchievements = true;
        });
        _playAchievementSound();
      }
    }

    // Auto-dismiss after all animations
    await Future.delayed(const Duration(milliseconds: 2000));
    if (mounted) {
      widget.onComplete?.call();
    }
  }

  void _playCompletionSound() {
    // TODO: Implement with audioplayers package
    // For now, just haptic feedback
  }

  void _playLevelUpSound() {
    // TODO: Implement with audioplayers package
  }

  void _playAchievementSound() {
    // TODO: Implement with audioplayers package
  }

  void _triggerHaptic({HapticFeedbackIntensity intensity = HapticFeedbackIntensity.medium}) {
    switch (intensity) {
      case HapticFeedbackIntensity.light:
        HapticFeedback.lightImpact();
        break;
      case HapticFeedbackIntensity.medium:
        HapticFeedback.mediumImpact();
        break;
      case HapticFeedbackIntensity.heavy:
        HapticFeedback.heavyImpact();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // XP Bar Animation
        if (_showXpBar)
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: _buildXpBar(),
          ),

        // Coin Fountain
        if (_showXpBar && widget.result.coinsGained != null)
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: _buildCoinFountain(),
          ),

        // Level Up Confetti
        if (widget.result.didLevelUp)
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              particleDrag: 0.05,
              emissionFrequency: 0.05,
              numberOfParticles: 50,
              gravity: 0.1,
              colors: const [
                Colors.amber,
                Colors.blue,
                Colors.green,
                Colors.red,
                Colors.purple,
              ],
            ),
          ),

        // Level Up Banner
        if (widget.result.didLevelUp)
          Positioned(
            top: 200,
            left: 0,
            right: 0,
            child: _buildLevelUpBanner(),
          ),

        // Achievement Toasts
        if (_showAchievements && widget.result.achievementsUnlocked.isNotEmpty)
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: _buildAchievementToasts(),
          ),
      ],
    );
  }

  Widget _buildXpBar() {
    return AnimatedBuilder(
      animation: _xpBarController,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    '+${widget.result.xpGained} XP',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _xpBarController.value,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade800,
                  valueColor: const AlwaysStoppedAnimation(Colors.amber),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCoinFountain() {
    return AnimatedBuilder(
      animation: _coinFountainController,
      builder: (context, child) {
        return Opacity(
          opacity: 1 - _coinFountainController.value,
          child: Transform.translate(
            offset: Offset(0, -100 * _coinFountainController.value),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    Icons.monetization_on,
                    color: Colors.amber,
                    size: 32 + (index * 4),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLevelUpBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.shade900.withOpacity(0.9),
            Colors.blue.shade900.withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber, width: 2),
      ),
      child: Column(
        children: [
          const Text(
            '🎉 LEVEL UP! 🎉',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.amber,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Level ${widget.result.oldLevel} → Level ${widget.result.newLevel}',
            style: const TextStyle(
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          if (widget.result.coinsGained != null) ...[
            const SizedBox(height: 8),
            Text(
              '+${widget.result.coinsGained} Coins Reward!',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.amber,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAchievementToasts() {
    return Column(
      children: widget.result.achievementsUnlocked.take(3).map((achievement) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _getAchievementColor(achievement.rarity).withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _getAchievementColor(achievement.rarity),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.emoji_events,
                color: _getAchievementColor(achievement.rarity),
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      achievement.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '+${achievement.xpReward} XP',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getAchievementColor(AchievementRarity rarity) {
    switch (rarity) {
      case AchievementRarity.common:
        return Colors.grey;
      case AchievementRarity.rare:
        return Colors.blue;
      case AchievementRarity.epic:
        return Colors.purple;
      case AchievementRarity.legendary:
        return Colors.amber;
    }
  }
}

enum HapticFeedbackIntensity {
  light,
  medium,
  heavy,
}
