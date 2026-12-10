import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/settings_screen.dart';
import 'package:task_flow/core/user_preferences.dart';

class _MemoryPreferences implements UserPreferenceStore {
  String? name;

  @override
  Future<String> readName() async => name ?? 'Estudiante';

  @override
  Future<void> saveName(String value) async {
    name = value.trim();
  }
}

void main() {
  testWidgets('carga y guarda el nombre de configuración', (tester) async {
    final preferences = _MemoryPreferences();

    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(preferences: preferences)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Configuración'), findsOneWidget);
    expect(find.text('Estudiante'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Melani  ');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(preferences.name, 'Melani');
    expect(find.text('Nombre guardado'), findsOneWidget);
  });
}
