import 'package:flutter/material.dart';
import '../viewmodels/habits_view_model.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key, required this.viewModel});
  final HabitsViewModel viewModel;
  @override
  Widget build(BuildContext context) => Scaffold(
      body: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            final habits = viewModel.habits;
            final expected =
                habits.fold<int>(0, (sum, h) => sum + h.scheduledThisWeek());
            final completed =
                habits.fold<int>(0, (sum, h) => sum + h.completionsThisWeek());
            final percent = expected == 0
                ? 0
                : (completed * 100 / expected).round().clamp(0, 100);
            return ListView(padding: const EdgeInsets.all(16), children: [
              Card(
                  child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(children: [
                        Text('$percent%',
                            style: Theme.of(context).textTheme.displaySmall),
                        const Text('Objectif hebdomadaire atteint'),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(value: percent / 100),
                        Text(
                            '$completed / $expected jours réalisés cette semaine'),
                      ]))),
              const SizedBox(height: 8),
              ...habits.map((h) => Card(
                  child: ListTile(
                      leading: Icon(Icons.local_fire_department,
                          color: Color(h.colorValue)),
                      title: Text(h.name),
                      subtitle: Text(
                          'Cette semaine : ${h.completionsThisWeek()} / ${h.scheduledThisWeek()} jours prévus'),
                      trailing: Text('Record ${h.bestStreak} j')))),
            ]);
          }));
}
