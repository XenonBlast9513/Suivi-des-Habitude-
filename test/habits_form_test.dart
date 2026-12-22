import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suivi_habitudes/viewmodels/habits_view_model.dart';
import 'package:suivi_habitudes/views/habits_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<HabitsViewModel> createViewModel() async {
    SharedPreferences.setMockInitialValues({});
    return HabitsViewModel(await SharedPreferences.getInstance());
  }

  testWidgets('refuse une nouvelle habitude sans les champs obligatoires',
      (tester) async {
    final viewModel = await createViewModel();
    await tester
        .pumpWidget(MaterialApp(home: HabitsPage(viewModel: viewModel)));

    await tester.tap(find.text('Nouvelle habitude'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();

    expect(viewModel.habits, isEmpty);
    expect(find.text('Choisis une catégorie'), findsOneWidget);
    expect(find.text('Une heure de rappel est obligatoire.'), findsOneWidget);
    expect(find.text('Choisis au moins un jour.'), findsOneWidget);
  });

  testWidgets('Annuler une modification ne change pas l’habitude',
      (tester) async {
    final viewModel = await createViewModel();
    await viewModel.addHabit('Lire');
    await tester
        .pumpWidget(MaterialApp(home: HabitsPage(viewModel: viewModel)));

    await tester.tap(find.byTooltip('Options de l’habitude'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Nom changé');
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(viewModel.habits.single.name, 'Lire');
    expect(find.text('Nom changé'), findsNothing);
  });

  test('enregistre une habitude même si le plugin de rappel échoue', () async {
    final viewModel = await createViewModel();
    final selectedDays = {1, 3, 5};

    final saved = await viewModel.addHabitDetails(
      name: 'Lire',
      category: 'Études',
      colorValue: const Color(0xFF1565C0).toARGB32(),
      weeklyGoal: 3,
      reminderHour: 8,
      reminderMinute: 0,
      activeWeekdays: selectedDays,
    );
    selectedDays.clear();

    expect(saved, isTrue);
    expect(viewModel.habits.single.name, 'Lire');
    expect(viewModel.habits.single.activeWeekdays, {1, 3, 5});
  });
}
