import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Replaces Flutter's default `flutter create` template, which references
/// a placeholder `MyApp` class that doesn't exist in this project (our
/// root widget is `TravixaApp` in `lib/main.dart`).
///
/// This intentionally does NOT pump `TravixaApp` directly: that widget
/// depends on Firebase, Hive, and the GetIt service locator all being
/// initialized in `main()` before `runApp` — none of which happen
/// automatically inside a plain `testWidgets` block. Widget-testing the
/// real app requires bootstrapping those dependencies first (e.g. via
/// `setUpAll` calling `setupServiceLocator()` with a mocked Hive path
/// and Firebase test doubles) — a good next addition once the app's
/// remaining features are built out.
///
/// For now, `test/planner_budget_test.dart` covers real business logic
/// (pure Dart, no bootstrap needed) — that's the pattern to follow when
/// adding more tests.
void main() {
  testWidgets('sanity check: MaterialApp renders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Text('Travixa')),
      ),
    );
    expect(find.text('Travixa'), findsOneWidget);
  });
}
