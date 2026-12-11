import 'package:flutter/foundation.dart';

import 'item_repository.dart';

/// The four states the screen must cover. Sealed: the switch in the screen
/// does not compile if a branch is missing.
sealed class ItemsState {
  const ItemsState();
}

final class ItemsLoading extends ItemsState {
  const ItemsLoading();
}

final class ItemsError extends ItemsState {
  const ItemsError(this.message);
  final String message;
}

final class ItemsEmpty extends ItemsState {
  const ItemsEmpty();
}

final class ItemsData extends ItemsState {
  const ItemsData(this.items);
  final List<String> items;
}

/// No BuildContext and no `mounted` here: the model outlives any one
/// screen, and a ChangeNotifier only needs to know whether it is disposed.
class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo); // repository through the constructor

  final ItemRepository _repo;
  ItemsState _state = const ItemsLoading();
  bool _disposed = false;

  ItemsState get state => _state;

  Future<void> load() async {
    _set(const ItemsLoading());
    try {
      final items = await _repo.fetchAll();
      _set(items.isEmpty ? const ItemsEmpty() : ItemsData(items));
    } on Exception catch (e) {
      _set(ItemsError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  void _set(ItemsState s) {
    if (_disposed) return;
    _state = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
