import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'package:taskflow/core/settings_screen.dart';
import 'package:taskflow/core/user_preferences.dart';

class MockUserPreferences extends Mock implements UserPreferences {}

void main() {
  late MockUserPreferences mockUserPreferences;

  setUp(() {
    mockUserPreferences = MockUserPreferences();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: Provider<UserPreferences>.value(
        value: mockUserPreferences,
        child: const SettingsScreen(),
      ),
    );
  }

  testWidgets('loads user name and shows in text field', (tester) async {
    when(() => mockUserPreferences.getUserName())
        .thenAnswer((_) async => 'MarÃƒÂ­a');
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('MarÃƒÂ­a'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('saving shows SnackBar', (tester) async {
    when(() => mockUserPreferences.getUserName())
        .thenAnswer((_) async => 'Estudiante');
    when(() => mockUserPreferences.setUserName('Carlos'))
        .thenAnswer((_) async {});

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Carlos');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Nombre guardado'), findsOneWidget);
  });
}
