/// Warm-up 2 — the data layer behind an interface, so the model can be
/// tested and the demo can fail on demand.
abstract interface class ItemRepository {
  Future<List<String>> fetchAll();
}

class FakeItemRepository implements ItemRepository {
  FakeItemRepository({this.fail = false, this.items = _defaults});

  static const _defaults = ['Almaty', 'Astana', 'Shymkent', 'Aktobe'];

  /// Flip at runtime to show the error branch.
  bool fail;
  List<String> items;

  @override
  Future<List<String>> fetchAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (fail) throw Exception('Server is not available');
    return List.unmodifiable(items);
  }
}
