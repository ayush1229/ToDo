import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'controllers/focus_controller.dart';

class FocusScreen extends ConsumerWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusState = ref.watch(focusProvider);
    final controller = ref.read(focusProvider.notifier);

    // Format remaining time
    final minutes = (focusState.remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (focusState.remainingSeconds % 60).toString().padLeft(2, '0');
    final progress = focusState.targetSeconds == 0 
        ? 0.0 
        : focusState.remainingSeconds / focusState.targetSeconds;

    return Scaffold(
      appBar: AppBar(title: const Text('Focus Mode')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 250,
                  height: 250,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      focusState.status == FocusStatus.working ? Colors.blue : Colors.green,
                    ),
                  ),
                ),
                Text(
                  '$minutes:$seconds',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              focusState.status == FocusStatus.working 
                  ? 'Stay Focused!' 
                  : focusState.status == FocusStatus.shortBreak 
                      ? 'Take a Break' 
                      : 'Ready to Start?',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 32),
            
            // Duration Slider (Only in initial state)
            if (focusState.status == FocusStatus.initial) ...[
              Text(
                'Focus Duration: ${(focusState.targetSeconds / 60).round()} min',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Slider(
                value: (focusState.targetSeconds / 60).toDouble(),
                min: 5,
                max: 60,
                divisions: 11,
                label: '${(focusState.targetSeconds / 60).round()} min',
                onChanged: (value) {
                  controller.setWorkDuration(value.round());
                },
              ),
              const SizedBox(height: 16),
            ],
            
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!focusState.isRunning)
                  ElevatedButton.icon(
                    onPressed: controller.startTimer,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: controller.pauseTimer,
                    icon: const Icon(Icons.pause),
                    label: const Text('Pause'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      backgroundColor: Colors.orange,
                    ),
                  ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  onPressed: controller.stopTimer,
                  icon: const Icon(Icons.stop),
                  label: const Text('Reset'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
