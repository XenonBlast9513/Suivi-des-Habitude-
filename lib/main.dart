import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'viewmodels/habits_view_model.dart';
import 'services/reminder_service.dart';
import 'views/home_page.dart';
import 'viewmodels/theme_view_model.dart';
import 'viewmodels/profile_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final viewModel = HabitsViewModel(preferences);
  try {
    await ReminderService.initialize();
    await viewModel.rescheduleReminders();
  } catch (_) {
    viewModel.reminderError =
        'Les rappels sont indisponibles. Vérifie les autorisations de notification.';
  }
  runApp(HabitTrackerApp(
    viewModel: viewModel,
    themeViewModel: ThemeViewModel(preferences),
    profileViewModel: ProfileViewModel(preferences),
  ));
}

class HabitTrackerApp extends StatelessWidget {
  const HabitTrackerApp(
      {super.key,
      required this.viewModel,
      required this.themeViewModel,
      required this.profileViewModel});

  final HabitsViewModel viewModel;
  final ThemeViewModel themeViewModel;
  final ProfileViewModel profileViewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: themeViewModel,
      builder: (context, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Mes habitudes',
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF145C4A),
                primary: const Color(0xFF145C4A),
                secondary: const Color(0xFF6F9B7E),
                tertiary: const Color(0xFFF28C78),
                surface: const Color(0xFFF7F5EF),
              ),
              scaffoldBackgroundColor: const Color(0xFFF7F5EF),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFFF7F5EF),
                foregroundColor: Color(0xFF24332C),
                centerTitle: true,
              ),
              cardTheme: CardThemeData(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              snackBarTheme: const SnackBarThemeData(
                backgroundColor: Color(0xFF145C4A),
                contentTextStyle: TextStyle(color: Colors.white),
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF6F9B7E),
                  brightness: Brightness.dark,
                  primary: const Color(0xFFA8C3B0),
                  secondary: const Color(0xFF8EAF98),
                  tertiary: const Color(0xFFF28C78)),
              scaffoldBackgroundColor: const Color(0xFF151C18),
              appBarTheme: const AppBarTheme(
                  backgroundColor: Color(0xFF151C18),
                  foregroundColor: Color(0xFFE6EEE8),
                  centerTitle: true),
              cardTheme: CardThemeData(
                  color: const Color(0xFF202A24),
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20))),
            ),
            themeMode: themeViewModel.isDark ? ThemeMode.dark : ThemeMode.light,
            home: HomePage(
                viewModel: viewModel,
                themeViewModel: themeViewModel,
                profileViewModel: profileViewModel),
          ));
}
