// Warm-up 2, second attempt (two days later, written without opening the
// first one). Same four branches; this time the state is an enum plus
// fields, which was faster to type under the timer.
// Run: flutter run -t lib/warmup2_list_second/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

abstract interface class NotesRepository {
  Future<List<String>> load();
}

class FakeNotesRepository implements NotesRepository {
  FakeNotesRepository({this.fail = false, this.notes = const ['Buy milk']});
  bool fail;
  List<String> notes;

  @override
  Future<List<String>> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (fail) throw Exception('offline');
    return notes;
  }
}

enum Status { loading, error, empty, data }

class NotesModel extends ChangeNotifier {
  NotesModel(this._repo);
  final NotesRepository _repo;

  Status status = Status.loading;
  List<String> notes = const [];
  String? error;

  Future<void> refresh() async {
    status = Status.loading;
    notifyListeners();
    try {
      notes = await _repo.load();
      status = notes.isEmpty ? Status.empty : Status.data;
    } on Exception catch (e) {
      error = '$e';
      status = Status.error;
    }
    notifyListeners();
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => NotesModel(FakeNotesRepository())..refresh(),
      child: const MaterialApp(home: NotesScreen()),
    ),
  );
}

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<NotesModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: switch (m.status) {
        Status.loading => const Center(child: CircularProgressIndicator()),
        Status.error => Center(
          child: TextButton(onPressed: m.refresh, child: const Text('Retry')),
        ),
        Status.empty => const Center(child: Text('No notes')),
        Status.data => ListView(
          children: [for (final n in m.notes) ListTile(title: Text(n))],
        ),
      },
    );
  }
}
