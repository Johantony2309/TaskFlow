import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:taskflow/core/user_preferences.dart';

class MockSharedPreferencesAsync extends Mock
    implements SharedPreferencesAsync {}

void main() {
  late MockSharedPreferencesAsync mockPrefs;
  late UserPreferences userPreferences;

  setUp(() {
    mockPrefs = MockSharedPreferencesAsync();
    userPreferences = UserPreferences(mockPrefs);
  });

  test('getUserName returns default when no value stored', () async {
    when(() => mockPrefs.getString('user_name')).thenAnswer((_) async => null);
    final name = await userPreferences.getUserName();
    expect(name, 'Estudiante');
  });

  test('getUserName returns stored value', () async {
    when(() => mockPrefs.getString('user_name'))
        .thenAnswer((_) async => 'Juan');
    final name = await userPreferences.getUserName();
    expect(name, 'Juan');
  });

  test('setUserName calls setString with correct key and value', () async {
    when(() => mockPrefs.setString('user_name', 'Pedro'))
        .thenAnswer((_) async {});
    await userPreferences.setUserName('Pedro');
    verify(() => mockPrefs.setString('user_name', 'Pedro')).called(1);
  });
}
