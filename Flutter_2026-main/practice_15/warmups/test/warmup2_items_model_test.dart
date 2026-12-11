import 'package:flutter_test/flutter_test.dart';
import 'package:warmups/warmup2_list/item_repository.dart';
import 'package:warmups/warmup2_list/items_model.dart';

void main() {
  test('data, empty and error branches', () async {
    final repo = FakeItemRepository();
    final model = ItemsModel(repo);
    expect(model.state, isA<ItemsLoading>());

    await model.load();
    expect(model.state, isA<ItemsData>());

    repo.items = const [];
    await model.load();
    expect(model.state, isA<ItemsEmpty>());

    repo.fail = true;
    await model.load();
    expect((model.state as ItemsError).message, 'Server is not available');
  });

  test('no notify after dispose', () async {
    final model = ItemsModel(FakeItemRepository());
    final pending = model.load();
    model.dispose();
    await pending; // would throw "used after being disposed" without the guard
  });
}
