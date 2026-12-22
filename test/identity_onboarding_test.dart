import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suivi_habitudes/main.dart';
import 'package:suivi_habitudes/viewmodels/habits_view_model.dart';
import 'package:suivi_habitudes/viewmodels/profile_view_model.dart';
import 'package:suivi_habitudes/viewmodels/theme_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first launch asks for a name and shows it on the home screen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(HabitTrackerApp(
      viewModel: HabitsViewModel(preferences),
      themeViewModel: ThemeViewModel(preferences),
      profileViewModel: ProfileViewModel(preferences),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenue !'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Grace');
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour Grace 👋'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
