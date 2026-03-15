import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/notification_service.dart';
import '../../../analytics/presentation/controllers/analytics_controller.dart';
import '../../../gamification/presentation/controllers/gamification_controller.dart';
import '../../../analytics/data/models/activity_log_model.dart';

enum FocusStatus { initial, working, shortBreak, longBreak }

class FocusState {
  final FocusStatus status;
  final int remainingSeconds;
  final bool isRunning;
  final int targetSeconds;

  const FocusState({
    this.status = FocusStatus.initial,
    this.remainingSeconds = 25 * 60, // Default 25 min
    this.isRunning = false,
    this.targetSeconds = 25 * 60,
  });

  FocusState copyWith({
    FocusStatus? status,
    int? remainingSeconds,
    bool? isRunning,
    int? targetSeconds,
  }) {
    return FocusState(
      status: status ?? this.status,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      targetSeconds: targetSeconds ?? this.targetSeconds,
    );
  }
}

final focusProvider = StateNotifierProvider<FocusController, FocusState>((ref) {
  return FocusController(ref);
});

class FocusController extends StateNotifier<FocusState> {
  final Ref _ref;
  Timer? _timer;

  // Settings (could be pulled from SettingsProvider)
  static const int workDuration = 25 * 60;
  static const int shortBreakDuration = 5 * 60;
  static const int longBreakDuration = 15 * 60;

  FocusController(this._ref) : super(const FocusState());

  void setWorkDuration(int minutes) {
    if (!state.isRunning && state.status == FocusStatus.initial) {
      final seconds = minutes * 60;
      state = state.copyWith(
        remainingSeconds: seconds,
        targetSeconds: seconds,
      );
    }
  }

  void startTimer() {
    if (state.isRunning) return;

    state = state.copyWith(isRunning: true);
    if (state.status == FocusStatus.initial) {
      // First start implies starting Work - rely on current state values (defaults or set by user)
      state = state.copyWith(
        status: FocusStatus.working, 
        // remainingSeconds and targetSeconds are already set (default 25 or custom)
      );
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 0) {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      } else {
        _handleTimerComplete();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void stopTimer() {
    _timer?.cancel();
    state = const FocusState(); // Reset to initial
  }

  Future<void> _handleTimerComplete() async {
    pauseTimer();
    
    // Notify
    final notificationService = _ref.read(notificationServiceProvider);
    await notificationService.scheduleNotification(
      id: 999, // Fixed ID for timer
      title: 'Timer Finished!', 
      body: state.status == FocusStatus.working ? 'Time for a break!' : 'Break over, back to work!',
      scheduledDate: DateTime.now().add(const Duration(seconds: 1)), // Immediate
    );

    if (state.status == FocusStatus.working) {
      // Log Analytics
      try {
        final durationMinutes = state.targetSeconds ~/ 60;
        _ref.read(analyticsProvider.notifier).logActivity(
          ActivityType.focus_session_completed,
          value: durationMinutes,
          taskTitle: 'Focus Session',
          taskDescription: 'Completed $durationMinutes minutes of deep work.',
        );
      } catch (e) {
        print('Error logging focus session: $e');
      }
      
      // Award XP
      // TODO: Integrate with new gamification orchestrator
      // _ref.read(gamification Provider.notifier).addXp(50); // Old API

      // Check Achievements
      // TODO: Integrate with new gamification orchestrator
      // _ref.read(gamificationProvider.notifier).checkAchievements(ActivityType.focus_session_completed); // Old API

      // Switch to Break

      state = state.copyWith(
        status: FocusStatus.shortBreak,
        remainingSeconds: shortBreakDuration,
        targetSeconds: shortBreakDuration,
        isRunning: false, // User starts break manually or auto? Let's say manual start for next phase
      );
    } else {
      // Break done, back to work
      state = state.copyWith(
        status: FocusStatus.working,
        remainingSeconds: workDuration,
        targetSeconds: workDuration,
        isRunning: false,
      );
    }
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
