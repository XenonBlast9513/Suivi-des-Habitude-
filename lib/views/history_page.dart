import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../viewmodels/habits_view_model.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.viewModel});
  final HabitsViewModel viewModel;
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListenableBuilder(
            listenable: widget.viewModel,
            builder: (context, _) => ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                              onPressed: () => setState(() => month =
                                  DateTime(month.year, month.month - 1)),
                              icon: const Icon(Icons.chevron_left)),
                          Text('${_monthName(month.month)} ${month.year}',
                              style: Theme.of(context).textTheme.titleLarge),
                          IconButton(
                              onPressed: () => setState(() => month =
                                  DateTime(month.year, month.month + 1)),
                              icon: const Icon(Icons.chevron_right)),
                        ]),
                    const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text('L'),
                          Text('M'),
                          Text('M'),
                          Text('J'),
                          Text('V'),
                          Text('S'),
                          Text('D')
                        ]),
                    const SizedBox(height: 8),
                    _calendar(widget.viewModel.habits),
                    const SizedBox(height: 16),
                    ...widget.viewModel.habits.map((h) => ListTile(
                        leading: Icon(Icons.circle,
                            color: Color(h.colorValue), size: 16),
                        title: Text(h.name),
                        subtitle: Text(
                            '${h.completedDates.length} jours cochés au total'))),
                  ],
                )),
      );

  Widget _calendar(List<Habit> habits) {
    final offset = month.weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
        itemCount: offset + days,
        itemBuilder: (context, i) {
          if (i < offset) return const SizedBox.shrink();
          final date = DateTime(month.year, month.month, i - offset + 1);
          final checked = habits.where((h) => h.isCompletedOn(date)).toList();
          return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('${date.day}'),
            if (checked.isNotEmpty)
              Wrap(
                  spacing: 1,
                  children: checked
                      .take(3)
                      .map((h) => Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                              color: Color(h.colorValue),
                              shape: BoxShape.circle)))
                      .toList())
          ]);
        });
  }

  String _monthName(int n) => const [
        'janvier',
        'février',
        'mars',
        'avril',
        'mai',
        'juin',
        'juillet',
        'août',
        'septembre',
        'octobre',
        'novembre',
        'décembre'
      ][n - 1];
}
