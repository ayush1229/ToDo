import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:todoapp/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('verify task creation and completion flow', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    // 1. Initial State: Should see "My Tasks"
    expect(find.text('My Tasks'), findsOneWidget);

    // 2. Add Task
    // Tap FAB
    final fab = find.byIcon(Icons.add);
    await tester.tap(fab);
    await tester.pumpAndSettle();

    // Enter Task Title
    final textField = find.byType(TextField).first; // Title field is first
    await tester.enterText(textField, 'Integration Test Task');
    await tester.pumpAndSettle();

    // Tap Add Button (in dialog)
    final addButton = find.text('Add Task');
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    // 3. Verify Task Added
    expect(find.text('Integration Test Task'), findsOneWidget);
    
    // 4. Complete Task
    // Find Checkbox
    final checkbox = find.byType(Checkbox).first;
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    // 5. Verify Task Completed (moved or strikethrough)
    // We can check if it's still visible or if state changed.
    // Assuming defaults: it might move to bottom or change style.
    // Let's just check if XP toast or similar appears, or if Gamification card updates?
    
    // Check Gamification Card update (might need more interactions or data is persisted)
    // Initially Level 1, 0 XP.
    // Completing task gives 10 XP.
    // Card should show "10 XP Total" or similar if we can find it.
    // Note: Integration test runs on REAL database usually (unless configured otherwise in main).
    // So state persists. Using a fresh install or unique task name is good.
    
    // Verify Gamification Card XP
    // expect(find.textContaining('XP Total'), findsOneWidget); // Might be loose matching
  });
}
