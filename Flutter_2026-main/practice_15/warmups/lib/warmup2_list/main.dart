// Warm-up 2 — list from a fake repository that fails on demand.
// Run: flutter run -t lib/warmup2_list/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'item_repository.dart';
import 'items_model.dart';

void main() {
  final repo = FakeItemRepository();
  runApp(
    MultiProvider(
      providers: [
        Provider<FakeItemRepository>.value(value: repo),
        ChangeNotifierProvider(create: (_) => ItemsModel(repo)..load()),
      ],
      child: const MaterialApp(home: ItemsScreen()),
    ),
  );
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ItemsModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cities'),
        actions: [
          IconButton(
            tooltip: 'Toggle failure',
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: () {
              final repo = context.read<FakeItemRepository>();
              repo.fail = !repo.fail;
              context.read<ItemsModel>().load();
            },
          ),
        ],
      ),
      body: switch (model.state) {
        ItemsLoading() => const Center(child: CircularProgressIndicator()),
        ItemsError(:final message) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message),
              const SizedBox(height: 12),
              FilledButton(onPressed: model.load, child: const Text('Retry')),
            ],
          ),
        ),
        ItemsEmpty() => const Center(child: Text('Nothing here yet')),
        ItemsData(:final items) => RefreshIndicator(
          onRefresh: model.load,
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) => ListTile(title: Text(items[i])),
          ),
        ),
      },
    );
  }
}
