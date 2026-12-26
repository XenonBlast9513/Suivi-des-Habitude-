import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../viewmodels/habits_view_model.dart';
import '../viewmodels/theme_view_model.dart';
import '../viewmodels/profile_view_model.dart';
import 'habits_page.dart';
import 'history_page.dart';
import 'statistics_page.dart';
import 'widgets/growth_illustration.dart';

class HomePage extends StatefulWidget {
  const HomePage(
      {super.key,
      required this.viewModel,
      required this.themeViewModel,
      required this.profileViewModel});
  final HabitsViewModel viewModel;
  final ThemeViewModel themeViewModel;
  final ProfileViewModel profileViewModel;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  bool _identityDialogShown = false;
  static const _titles = [
    'Aujourd’hui',
    'Mes habitudes',
    'Calendrier',
    'Progrès'
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_identityDialogShown && !widget.profileViewModel.hasName) {
      _identityDialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _askName());
    }
  }

  Future<void> _askName() async {
    final enteredName = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _NameDialog(initialName: widget.profileViewModel.name),
    );
    if (enteredName != null) {
      await widget.profileViewModel.saveName(enteredName);
    }
  }

  Future<void> _export() async {
    await Clipboard.setData(
        ClipboardData(text: await widget.viewModel.exportBackup()));
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Sauvegarde copiée. Colle-la dans une note pour la conserver.')));
  }

  Future<void> _restore() async {
    final controller = TextEditingController();
    final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text('Restaurer une sauvegarde'),
              content: TextField(
                  controller: controller,
                  maxLines: 7,
                  decoration: const InputDecoration(
                      hintText: 'Colle ici le texte JSON exporté',
                      border: OutlineInputBorder())),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Annuler')),
                FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Restaurer'))
              ],
            ));
    if (accepted == true) {
      final ok = await widget.viewModel.importBackup(controller.text);
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(ok
                ? 'Sauvegarde restaurée.'
                : 'Format de sauvegarde invalide.')));
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_tab]), actions: [
        PopupMenuButton<String>(
            tooltip: 'Options',
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'export') _export();
              if (value == 'restore') _restore();
              if (value == 'theme') widget.themeViewModel.toggle();
              if (value == 'identity') _askName();
            },
            itemBuilder: (_) => [
                  PopupMenuItem(
                      value: 'theme',
                      child: Row(children: [
                        Icon(widget.themeViewModel.isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined),
                        const SizedBox(width: 12),
                        Text(widget.themeViewModel.isDark
                            ? 'Mode clair'
                            : 'Mode sombre'),
                      ])),
                  const PopupMenuItem(
                      value: 'identity',
                      child: Row(children: [
                        Icon(Icons.person_outline),
                        SizedBox(width: 12),
                        Text('Modifier mon prénom')
                      ])),
                  const PopupMenuItem(
                      value: 'export', child: Text('Exporter ma sauvegarde')),
                  const PopupMenuItem(
                      value: 'restore', child: Text('Restaurer une sauvegarde'))
                ]),
      ]),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) => Column(children: [
          if (widget.viewModel.storageError != null)
            MaterialBanner(
              content: Text(widget.viewModel.storageError!),
              actions: [
                TextButton(onPressed: _restore, child: const Text('Restaurer')),
              ],
            ),
          if (widget.viewModel.reminderError != null)
            MaterialBanner(
              content: Text(widget.viewModel.reminderError!),
              actions: [
                TextButton(
                  onPressed: () => widget.viewModel.rescheduleReminders(),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          Expanded(
              child: ListenableBuilder(
                  listenable: widget.profileViewModel,
                  builder: (context, _) => IndexedStack(index: _tab, children: [
                        _todayPage(context),
                        HabitsPage(viewModel: widget.viewModel),
                        HistoryPage(viewModel: widget.viewModel),
                        StatisticsPage(viewModel: widget.viewModel),
                      ]))),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today),
                label: 'Aujourd’hui'),
            NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist),
                label: 'Habitudes'),
            NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Calendrier'),
            NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: 'Progrès'),
          ]),
    );
  }

  Widget _todayPage(BuildContext context) => SafeArea(
          child: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final habits = widget.viewModel.habits;
          final now = DateTime.now();
          final due =
              habits.where((habit) => habit.isScheduledOn(now)).toList();
          final complete =
              due.where((habit) => habit.isCompletedOn(now)).length;
          final progress = due.isEmpty ? 0.0 : complete / due.length;
          return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Row(children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('Bonjour ${widget.profileViewModel.name} 👋',
                            style: TextStyle(
                                fontSize: 25, fontWeight: FontWeight.w700)),
                        SizedBox(height: 5),
                        Text('Tes efforts comptent, même les petits.'),
                      ])),
                  const GrowthIllustration(size: 105)
                ]),
                const SizedBox(height: 14),
                Card(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Ta journée',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text('$complete / ${due.length}',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary)),
                                  ]),
                              const SizedBox(height: 12),
                              LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 9,
                                  borderRadius: BorderRadius.circular(8)),
                              const SizedBox(height: 7),
                              Text(due.isEmpty
                                  ? 'Aucune habitude prévue aujourd’hui. Profite de ta journée !'
                                  : '${(progress * 100).round()} % terminé'),
                            ]))),
                const SizedBox(height: 18),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('À faire aujourd’hui',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      TextButton(
                          onPressed: () => setState(() => _tab = 1),
                          child: const Text('Tout voir')),
                    ]),
                if (due.isEmpty)
                  Card(
                      child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                              habits.isEmpty
                                  ? 'Commence par ajouter une habitude qui te tient à cœur.'
                                  : 'Journée de repos ou habitudes en pause. Tu peux reprendre demain.',
                              textAlign: TextAlign.center))),
                ...due.map((habit) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: CheckboxListTile(
                      value: habit.isCompletedOn(now),
                      secondary: CircleAvatar(
                          backgroundColor:
                              Color(habit.colorValue).withValues(alpha: .14),
                          child: Icon(_categoryIcon(habit.category),
                              color: Color(habit.colorValue))),
                      title: Text(
                          '${_categoryEmoji(habit.category)}  ${habit.name}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          '${habit.category} · ${habit.currentStreak} jours de série'),
                      onChanged: (_) async {
                        final wasDone = habit.isCompletedOn(now);
                        await widget.viewModel.toggleToday(habit);
                        if (!wasDone && context.mounted) {
                          final message = habit.bestStreak >= 30
                              ? 'Un mois de constance, bravo ! 🎉'
                              : habit.currentStreak >= 7
                                  ? 'Une semaine de régularité ! 🌟'
                                  : 'Bien joué, chaque petit pas compte 🌱';
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(message)));
                        }
                      },
                    ))),
                if (habits.any((h) => h.paused))
                  Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                          '${habits.where((h) => h.paused).length} habitude(s) en pause — tes séries sont conservées.',
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center)),
              ]);
        },
      ));

  IconData _categoryIcon(String category) => switch (category) {
        'Santé' => Icons.favorite_outline,
        'Études' => Icons.menu_book_outlined,
        'Sport' => Icons.fitness_center,
        _ => Icons.spa_outlined,
      };

  String _categoryEmoji(String category) => switch (category) {
        'Santé' => '💚',
        'Études' => '📚',
        'Sport' => '🏃',
        _ => '🌱',
      };
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initialName});
  final String initialName;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        icon: const Icon(Icons.waving_hand_outlined),
        title: Text(
            widget.initialName.isEmpty ? 'Bienvenue !' : 'Modifier ton prénom'),
        content: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text(
                'Comment veux-tu qu’on t’appelle ? Tu peux saisir un prénom ou un pseudo. Il restera enregistré sur cet appareil.'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Prénom ou pseudo', border: OutlineInputBorder()),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Saisis un prénom ou un pseudo'
                  : null,
              onFieldSubmitted: (_) => _submit(),
            ),
          ]),
        ),
        actions: [
          FilledButton(onPressed: _submit, child: const Text('Continuer'))
        ],
      );
}
