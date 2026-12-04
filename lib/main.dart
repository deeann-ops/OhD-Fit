import 'package:flutter/material.dart';

import 'theme.dart';

final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.dark);

void main() => runApp(const WorkoutTrackerApp());

class WorkoutTrackerApp extends StatelessWidget {
  const WorkoutTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'ohDFit',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: mode,
          home: const WorkoutPage(),
        );
      },
    );
  }
}

class Workout {
  final String exercise;
  final int sets;
  final int reps;
  final double weight;
  final DateTime date;

  Workout({
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.weight,
    required this.date,
  });
}

class WorkoutPage extends StatefulWidget {
  const WorkoutPage({super.key});

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  final List<Workout> _workouts = [];
  final _exerciseController = TextEditingController();
  final _setsController = TextEditingController();
  final _repsController = TextEditingController();
  final _weightController = TextEditingController();

  void _addWorkout() {
    final exercise = _exerciseController.text.trim();
    final sets = int.tryParse(_setsController.text);
    final reps = int.tryParse(_repsController.text);
    final weight = double.tryParse(_weightController.text);

    if (exercise.isEmpty || sets == null || reps == null || weight == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    setState(() {
      _workouts.insert(
        0,
        Workout(
          exercise: exercise,
          sets: sets,
          reps: reps,
          weight: weight,
          date: DateTime.now(),
        ),
      );
    });

    _exerciseController.clear();
    _setsController.clear();
    _repsController.clear();
    _weightController.clear();
  }

  @override
  void dispose() {
    _exerciseController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OhD Fit')),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _exerciseController,
                  decoration: const InputDecoration(
                    labelText: 'Exercise',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _setsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Sets',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _repsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Reps',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _weightController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Weight (lb)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _addWorkout,
                    child: const Text('Log Workout'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _workouts.isEmpty
                ? const Center(child: Text('No workouts logged yet'))
                : ListView.builder(
                    itemCount: _workouts.length,
                    itemBuilder: (context, index) {
                      final w = _workouts[index];
                      return ListTile(
                        leading: const Icon(Icons.fitness_center),
                        title: Text(w.exercise),
                        subtitle: Text(
                          '${w.sets} sets x ${w.reps} reps @ ${w.weight} lb',
                        ),
                        trailing: Text('${w.date.month}/${w.date.day}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
