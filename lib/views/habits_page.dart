import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../viewmodels/habits_view_model.dart';
import '../services/reminder_service.dart';

const _categories = <String, Color>{
  'Santé': Color(0xFF2E7D32),
  'Études': Color(0xFF1565C0),
  'Sport': Color(0xFFE65100),
  'Personnel': Color(0xFF6A1B9A),
};

const _categoryEmojis = <String, String>{
  'Santé': '💚',
  'Études': '📚',
  'Sport': '🏃',
  'Personnel': '🌱',
};

class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key, required this.viewModel});
  final HabitsViewModel viewModel;
  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _category;
  TimeOfDay? _reminder;
  bool _showScheduleErrors = false;
  final Set<int> _weekdays = {};
  static const _dayLabels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final fieldsValid = _formKey.currentState!.validate();
    if (!fieldsValid ||
        _weekdays.isEmpty ||
        _reminder == null ||
        _category == null) {
      setState(() => _showScheduleErrors = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Choisis une catégorie, au moins un jour et une heure de rappel.'),
      ));
      return;
    }
    try {
      final saved = await widget.viewModel.addHabitDetails(
          name: _controller.text,
          category: _category!,
          colorValue: _categories[_category]!.value,
          weeklyGoal: _weekdays.length,
          reminderHour: _reminder!.hour,
          reminderMinute: _reminder!.minute,
          activeWeekdays: _weekdays);
      if (!saved) {
        throw StateError('Les informations de l’habitude sont invalides.');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Impossible d’enregistrer cette habitude. Vérifie les champs et réessaie.')));
      }
      return;
    }
    if (!mounted) return;
    _controller.clear();
    setState(() {
      _category = null;
      _weekdays.clear();
      _reminder = null;
      _showScheduleErrors = false;
    });
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Belle initiative ! Habitude ajoutée 🌱')));
  }

  Future<void> _edit(Habit habit) async {
    final edited = await showDialog<_HabitEdit>(
      context: context,
      builder: (_) => _HabitEditDialog(habit: habit),
    );
    if (edited != null && mounted) {
      await widget.viewModel.updateHabit(habit,
          name: edited.name,
          category: edited.category,
          colorValue: _categories[edited.category]!.value,
          weeklyGoal: edited.weekdays.length,
          activeWeekdays: edited.weekdays,
          reminderHour: edited.reminderHour,
          reminderMinute: edited.reminderMinute);
    }
  }

  Future<void> _chooseReminder() async {
    final time = await showTimePicker(
        context: context, initialTime: _reminder ?? TimeOfDay.now());
    if (time != null) setState(() => _reminder = time);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListenableBuilder(
            listenable: widget.viewModel,
            builder: (context, _) => ListView(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                  children: [
                    Card(
                      child: ExpansionTile(
                        leading: const Icon(Icons.add_circle_outline),
                        title: const Text('Nouvelle habitude'),
                        subtitle: const Text('Nom, catégorie, jours et rappel'),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [
                          Form(
                            key: _formKey,
                            child: Column(children: [
                              TextFormField(
                                controller: _controller,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _add(),
                                decoration: const InputDecoration(
                                  labelText: 'Nom de l’habitude',
                                  hintText: 'Ex. Lire 20 minutes',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                        ? 'Saisis un nom pour cette habitude'
                                        : null,
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                initialValue: _category,
                                decoration: const InputDecoration(
                                    labelText: 'Catégorie obligatoire'),
                                items: _categories.keys
                                    .map((category) => DropdownMenuItem(
                                          value: category,
                                          child: Text(
                                              '${_categoryEmojis[category]}  $category'),
                                        ))
                                    .toList(),
                                onChanged: (value) =>
                                    setState(() => _category = value),
                                validator: (value) => value == null
                                    ? 'Choisis une catégorie'
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Jours de la semaine · ${_weekdays.length} choisi(s)',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Wrap(
                                  spacing: 4,
                                  children: List.generate(
                                    7,
                                    (index) => FilterChip(
                                      label: Text(_dayLabels[index]),
                                      selected: _weekdays.contains(index + 1),
                                      onSelected: (selected) => setState(() {
                                        if (selected) {
                                          _weekdays.add(index + 1);
                                        } else {
                                          _weekdays.remove(index + 1);
                                        }
                                      }),
                                    ),
                                  ),
                                ),
                              ),
                              if (_showScheduleErrors && _weekdays.isEmpty)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text('Choisis au moins un jour.',
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                          fontSize: 12)),
                                ),
                              const SizedBox(height: 8),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: _chooseReminder,
                                    icon: const Icon(
                                        Icons.notifications_active_outlined),
                                    label: Text(_reminder == null
                                        ? 'Choisir l’heure'
                                        : _reminder!.format(context)),
                                  ),
                                  Text('${_weekdays.length} jour(s) / semaine'),
                                  FilledButton.icon(
                                    onPressed: _add,
                                    icon: const Icon(Icons.add),
                                    label: const Text('Ajouter'),
                                  ),
                                ],
                              ),
                              if (_reminder == null)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                      'Une heure de rappel est obligatoire.',
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                          fontSize: 12)),
                                ),
                            ]),
                          ),
                        ],
                      ),
                    ),
                    if (widget.viewModel.habits.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('Ajoutez votre première habitude.'),
                        ),
                      ),
                    ...widget.viewModel.habits
                        .map((habit) => _habitCard(context, habit)),
                  ],
                )),
      );

  Widget _habitCard(BuildContext context, Habit habit) {
    final done = habit.isCompletedOn(DateTime.now());
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Checkbox(
            value: done,
            onChanged: (_) async {
              await widget.viewModel.toggleToday(habit);
              if (!done && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Bravo ! Un petit pas de plus 🌟')));
              }
            },
          ),
          CircleAvatar(
            radius: 19,
            backgroundColor: Color(habit.colorValue).withValues(alpha: .14),
            child: Text(_categoryEmojis[habit.category] ?? '🌱'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(habit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration: done ? TextDecoration.lineThrough : null)),
                const SizedBox(height: 3),
                Text(
                  '${habit.category} · ${habit.completionsThisWeek()}/${habit.scheduledThisWeek()} jours · série ${habit.currentStreak} j${habit.paused ? ' · en pause' : ''}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Options de l’habitude',
            onSelected: (action) async {
              switch (action) {
                case 'pause':
                  await widget.viewModel.setPaused(habit, !habit.paused);
                case 'rest':
                  await widget.viewModel.markRestToday(habit);
                case 'snooze':
                  try {
                    await ReminderService.snooze(habit.id.hashCode, habit.name);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Rappel reporté de 15 minutes.')));
                    }
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Impossible de reporter le rappel.')));
                    }
                  }
                case 'edit':
                  await _edit(habit);
                case 'delete':
                  await widget.viewModel.removeHabit(habit);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'pause',
                child: Text(habit.paused ? 'Reprendre' : 'Mettre en pause'),
              ),
              const PopupMenuItem(
                  value: 'rest', child: Text('Marquer repos aujourd’hui')),
              if (habit.reminderHour != null)
                const PopupMenuItem(
                    value: 'snooze', child: Text('Reporter de 15 min')),
              const PopupMenuItem(value: 'edit', child: Text('Modifier')),
              const PopupMenuItem(value: 'delete', child: Text('Supprimer')),
            ],
          ),
        ]),
      ),
    );
  }
}

class _HabitEdit {
  const _HabitEdit({
    required this.name,
    required this.category,
    required this.weekdays,
    required this.reminderHour,
    required this.reminderMinute,
  });

  final String name;
  final String category;
  final Set<int> weekdays;
  final int reminderHour;
  final int reminderMinute;
}

class _HabitEditDialog extends StatefulWidget {
  const _HabitEditDialog({required this.habit});

  final Habit habit;

  @override
  State<_HabitEditDialog> createState() => _HabitEditDialogState();
}

class _HabitEditDialogState extends State<_HabitEditDialog> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();
  late String _category;
  late Set<int> _weekdays;
  int? _reminderHour;
  int? _reminderMinute;

  static const _dayLabels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  static const _categories = {
    'Santé': Color(0xFF2E7D32),
    'Études': Color(0xFF1565C0),
    'Sport': Color(0xFFE65100),
    'Personnel': Color(0xFF6A1B9A),
  };

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit.name);
    _category = _categories.containsKey(widget.habit.category)
        ? widget.habit.category
        : 'Personnel';
    _weekdays = Set<int>.from(widget.habit.activeWeekdays);
    _reminderHour = widget.habit.reminderHour;
    _reminderMinute = widget.habit.reminderMinute;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Modifier l’habitude'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(
                controller: _controller,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Nom'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Saisis un nom'
                    : null,
              ),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Catégorie'),
                items: _categories.keys
                    .map((category) => DropdownMenuItem(
                        value: category, child: Text(category)))
                    .toList(),
                onChanged: (value) => setState(() {
                  if (value != null) _category = value;
                }),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 4,
                children: List.generate(
                    7,
                    (index) => FilterChip(
                          label: Text(_dayLabels[index]),
                          selected: _weekdays.contains(index + 1),
                          onSelected: (selected) => setState(() {
                            if (selected) {
                              _weekdays.add(index + 1);
                            } else {
                              _weekdays.remove(index + 1);
                            }
                          }),
                        )),
              ),
              TextButton.icon(
                onPressed: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _reminderHour == null
                        ? TimeOfDay.now()
                        : TimeOfDay(
                            hour: _reminderHour!, minute: _reminderMinute ?? 0),
                  );
                  if (picked != null && mounted) {
                    setState(() {
                      _reminderHour = picked.hour;
                      _reminderMinute = picked.minute;
                    });
                  }
                },
                icon: const Icon(Icons.notifications_active_outlined),
                label: Text(_reminderHour == null
                    ? 'Choisir un rappel'
                    : TimeOfDay(
                            hour: _reminderHour!, minute: _reminderMinute ?? 0)
                        .format(context)),
              ),
              if (_weekdays.isEmpty || _reminderHour == null)
                const Text('Choisis au moins un jour et une heure de rappel.'),
            ]),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () {
              if (!_formKey.currentState!.validate() ||
                  _weekdays.isEmpty ||
                  _reminderHour == null) return;
              Navigator.pop(
                context,
                _HabitEdit(
                  name: _controller.text.trim(),
                  category: _category,
                  weekdays: Set<int>.from(_weekdays),
                  reminderHour: _reminderHour!,
                  reminderMinute: _reminderMinute ?? 0,
                ),
              );
            },
            child: const Text('Enregistrer'),
          ),
        ],
      );
}
