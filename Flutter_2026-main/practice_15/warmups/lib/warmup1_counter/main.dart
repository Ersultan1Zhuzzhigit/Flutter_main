// Warm-up 1 — counter + ChangeNotifier + second screen.
// Run: flutter run -t lib/warmup1_counter/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'counter_model.dart';

void main() {
  runApp(
    // Provider ABOVE MaterialApp: every route pushed later can see it.
    ChangeNotifierProvider(
      create: (_) => CounterModel(),
      child: const CounterApp(),
    ),
  );
}

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warm-up 1',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const FirstScreen(),
    );
  }
}

class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterModel>().count; // watch in build
    return Scaffold(
      appBar: AppBar(title: const Text('First')),
      body: Center(
        child: Text('$count', style: Theme.of(context).textTheme.displayLarge),
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('first-inc'),
        onPressed: () => context.read<CounterModel>().increment(), // read
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SecondScreen()),
          ),
          child: const Text('Open second screen'),
        ),
      ),
    );
  }
}

class SecondScreen extends StatelessWidget {
  const SecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterModel>().count;
    return Scaffold(
      appBar: AppBar(title: const Text('Second')),
      body: Center(
        child: Text('$count', style: Theme.of(context).textTheme.displayLarge),
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('second-dec'),
        onPressed: () => context.read<CounterModel>().decrement(),
        child: const Icon(Icons.remove),
      ),
    );
  }
}
