# INTERVIEW.md — Practice 15

Every answer follows the same shape: **definition · where it lives in my code · one level deeper**, then stop.
File paths point into [practice_12](../practice_12) (the users app — my Lab 2 code) unless said otherwise.

Marks after checking against the slides:
- ⭐ — took more than 40 s in the pair drill or started with "it depends" → rehearse again tomorrow
- ✅ correct on the first try · ⚠️ vague / partly wrong (the correction is in *italics*)

---

## Twenty questions

### 1. StatelessWidget vs StatefulWidget ✅
A StatelessWidget is a pure description built only from its constructor fields; a StatefulWidget pairs an immutable widget with a long-lived `State` object that survives rebuilds. In my app `UserTile` is stateless, while `LoginScreen` is stateful because it owns two `TextEditingController`s and a `_busy` flag (`lib/features/auth/login_screen.dart`). The widget object itself is still thrown away on every rebuild — it is the `State` (held by the Element) that persists, which is why `widget.x` can change under a `State`.

### 2. The three trees: Widget, Element, RenderObject ⭐
Widgets are cheap immutable configuration, Elements are the mounted instances that hold position and state, RenderObjects do layout and painting. When `context.watch<UsersModel>()` in `UsersBody` (`lib/features/users/widgets/users_body.dart`) triggers a rebuild, new widgets are created but the existing Elements are reused if `runtimeType` and `key` match. That reuse is why rebuilding a whole screen is cheap: only RenderObjects whose properties actually changed are marked for layout or paint.

### 3. What is BuildContext? ✅
`BuildContext` is the Element of the widget — its handle on its position in the tree. I use it to look upward: `context.read<AuthModel>()` in `login_screen.dart`, `Theme.of(context)`, `Navigator.of(context)`. Lookups go to *ancestors only*, so a context from above a `Provider` cannot find that provider — the classic "ProviderNotFoundException" when you use the context of the widget that creates the provider.

### 4. What does setState actually do? ✅
It runs the closure synchronously and then marks the Element dirty so `build` runs on the next frame. In `LoginScreen._submit` I call `setState(() => _busy = true)` to swap the button for a spinner. It does not rebuild immediately and does not rebuild the parent — and calling it after `dispose` throws, which is why there is a `mounted` check after the `await`.

### 5. Keys — when do you need one? ⚠️
A key tells Flutter which old Element a new widget corresponds to when siblings of the same type move, appear or disappear. I use `GlobalKey<FormState>` in `login_screen.dart` to call `validate()`, and `Key('first-inc')` in the warm-up tests to find a button. *Slides: the main use case is reorderable/removable lists of stateful items — without a `ValueKey(id)` the state sticks to the position, not to the item.*

### 6. Why `const` constructors? ✅
A `const` widget is created once at compile time and is identical across rebuilds, so Flutter can skip rebuilding that subtree. Most leaves in my screens are const: `const Text('Sign in')`, `const Center(child: CircularProgressIndicator())` in `users_body.dart`. The lint `prefer_const_constructors` from `flutter_lints` finds the missing ones, and `identical()` returning true is what lets the Element short-circuit `update`.

### 7. State lifecycle ⭐
`createState → initState → didChangeDependencies → build → (didUpdateWidget / setState → build)* → deactivate → dispose`. My `LoginScreen` creates its controllers as field initialisers and frees them in `dispose()`. One level deeper: `context.dependOnInheritedWidgetOf` (which `Theme.of` uses) is not allowed in `initState` — that is what `didChangeDependencies` is for.

### 8. Future vs Stream, and async/await ✅
A Future is one value (or error) later, a Stream is zero or many values over time. `ApiClient.get` in `lib/core/api/api_client.dart` returns `Future<Object?>`; the countdown in `practice_10/lib/countdown_screen.dart` is a Stream. `await` does not block the thread — it schedules the rest of the function as a callback on the event loop, so the UI keeps drawing frames while the request is in flight.

### 9. FutureBuilder — why is the future a field? ✅
`FutureBuilder` shows the snapshot of a Future: waiting, data or error. In `lib/features/about/about_screen.dart` I keep `final Future<PackageInfo> _info = PackageInfo.fromPlatform();` as a field of the State. If I wrote `future: PackageInfo.fromPlatform()` inside `build`, every rebuild (theme change, keyboard opening) would start a new Future and the builder would flash back to "waiting".

### 10. `context.watch` / `context.read` / `context.select` ✅
`watch` subscribes the widget and rebuilds it on every `notifyListeners`; `read` gets the object once without subscribing; `select` subscribes to one derived value and rebuilds only when that value changes (`==`). `UsersBody.build` uses `watch<UsersModel>()`, `LoginScreen._submit` uses `read<AuthModel>()` inside a callback, and `App.build` could use `select<SettingsModel, bool>((s) => s.dark)`. `watch` outside `build` throws an assertion in debug — the rule is "watch in build, read in callbacks".

### 11. ChangeNotifier and notifyListeners ✅
A `ChangeNotifier` is a plain Dart object that keeps a list of listeners and calls them on `notifyListeners()`. `UsersModel.load()` (`lib/features/users/users_model.dart`) notifies twice: once with `loading = true`, once in `finally`. In `SettingsModel.setDark` I call `notifyListeners()` *before* `await _prefs.setBool(...)`, so the screen never waits for the disk.

### 12. `mounted` and setState after dispose ⭐
`mounted` is true while the State's Element is in the tree; after `dispose` calling `setState` throws "setState() called after dispose()". In `login_screen.dart` and `profile_screen.dart` there is `if (!mounted) return;` after every `await`. A ChangeNotifier has no `mounted`, so in warm-up 2 (`practice_15/warmups/lib/warmup2_list/items_model.dart`) I keep a `_disposed` flag and skip `notifyListeners()` — the lint `use_build_context_synchronously` catches the widget version but not the model version.

### 13. Navigation and returning a result ✅
`Navigator.push` puts a Route on a stack and returns a `Future<T?>` that completes with the value given to `pop`. In `screens_that_lead_of_screens/lib/edit_screen.dart` the edit screen pops the new name (`pop(_name)`), and `detail_screen.dart` pops the possibly renamed `Student` back to the list that awaited it. The result is `null` when the user presses system Back, so the caller must handle `null` — a non-nullable cast there crashes.

### 14. JSON: int vs double ✅
`jsonDecode` returns `int` for `1` and `double` for `1.0`, and Dart does not convert between them, so `j['price'] as double` throws `TypeError` when the server sends `5`. In my `Geo.fromJson` (`lib/features/users/geo.dart`) the API sends coordinates as strings, so I use `double.parse(j['lat'] as String)`; for real numbers the safe form is `(j['price'] as num).toDouble()`. On the web `jsonDecode('1.0')` gives a value that `is int` — because JS has one number type — so a test that passes on VM can behave differently in Chrome.

### 15. Handling HTTP errors ✅
I turn every failure into one sealed type, `ApiException` (`lib/core/api/api_exception.dart`): no connection, 401, 404, server error, bad response. `ApiClient._send` adds a 10-second timeout and maps `SocketException`/`ClientException`/`TimeoutException` to `NoConnectionException`; `_check` maps status codes. Because the class is `sealed`, a `switch` in the error view does not compile when I add a new subclass and forget to handle it.

### 16. Repository pattern and fakes ✅
A repository is an interface that hides where data comes from; the rest of the app depends on the interface. `UserRepository` (`lib/features/users/user_repository.dart`) has `HttpUserRepository` and `FakeUserRepository`; `main.dart` picks one with `Env.useFakes`. The model takes it through the constructor (`UsersModel(this._repo)`), so the widget test passes `FakeUserRepository(fail: true)` and checks the offline view without any network.

### 17. shared_preferences vs secure storage ⭐
`shared_preferences` is an unencrypted key-value file (XML/DataStore on Android, plist on iOS); `flutter_secure_storage` uses Keychain/Keystore. Settings (dark mode, city filter) go to `SettingsModel` via `SharedPreferencesAsync`; the token goes to `SecureStore` (`lib/core/storage/secure_store.dart`). Deeper: on Android the Keystore key can be invalidated when the lock screen changes, so `readToken()` catches the exception, deletes the dead entry and treats the user as signed out.

### 18. Unit vs widget vs integration tests ✅
Unit tests check a Dart function or class, widget tests pump a widget tree in a fake environment, integration tests run the whole app on a device. My users app has 10 tests: JSON parsing (`user_test.dart`), error mapping with a `MockClient` (`user_repository_test.dart`), the model (`users_model_test.dart`) and one widget test for the offline view (`users_screen_test.dart`). In widget tests time is fake — `pump()` moves one frame, `pumpAndSettle()` waits until no animations are scheduled, and a Future with a real `Duration` will hang `pumpAndSettle` if something animates forever.

### 19. Hot reload vs hot restart; debug / profile / release ⚠️
Hot reload injects new code and keeps State; hot restart rebuilds the app from `main()` and loses State; release is AOT-compiled and can't do either. In `about_screen.dart` I show `kReleaseMode / kProfileMode / debug`, and the developer-host override in `main.dart` exists only under `kDebugMode`. *Slides: hot reload does not re-run `main()` or `initState`, and does not re-evaluate `static final`/global initialisers — that is why a change in `main()` "does nothing" until a restart.*

### 20. pubspec carets, pubspec.lock and a signed release ✅
`http: ^1.2.0` means `>=1.2.0 <2.0.0`; `pubspec.lock` pins the exact versions resolved and is committed for an app so every build is the same. My release is version `1.0.1+2` in `practice_12/pubspec.yaml`, signed with my own keystore through `key.properties` that is in `.gitignore`. Deeper: the `+2` is the build number (`versionCode`) — Play refuses an upload whose versionCode is not higher than the last one, even if the name changed.

---

## Pair drill (10 rounds each, 40 s limit)

| Round | Q# asked | Time (s) | Over 40 s / "it depends"? |
|---|---|---|---|
| 1 | | | |
| 2 | | | |
| 3 | | | |
| 4 | | | |
| 5 | | | |
| 6 | | | |
| 7 | | | |
| 8 | | | |
| 9 | | | |
| 10 | | | |

> The ⭐ marks above (2, 7, 12, 17) are my prediction before the drill — update them with the real times.

---

## Three stories

### A bug in five beats — the developer host that never applied
1. **Symptom.** In a debug build I typed a local host in Settings → Developer host, restarted the app, and it still fetched from `jsonplaceholder.typicode.com`. The About screen confirmed: the old host.
2. **Wrong first guess.** I thought the write was lost — that `setString` on `SharedPreferencesAsync` had not finished before I killed the app — so I added an extra `await` and a log line. The log showed the value *was* saved.
3. **What actually found it.** I searched the whole project for the key string. It appeared in two spellings: `setDevHost` wrote `'devApiHost'`, but `main()` read `'devApiHostЯ'` — a stray Cyrillic letter from switching the keyboard layout. Visually almost identical, so reading the code never caught it; grep did.
4. **The fix.** One constant, `SettingsModel.devHostKey`, used by both the write in `settings_model.dart` and the read in `main.dart`. No string literal for a storage key anywhere else.
5. **The habit.** Every storage key is a named constant in one place, and when "saved but not loaded" happens I grep for the key before I debug the timing.

### A design decision — why the repository takes an `ApiClient` (and the client takes an `http.Client`)
`HttpUserRepository(this._api, [this._cache])` gets its dependencies through the constructor instead of creating `http.Client()` inside. The alternative was a repository that calls `http.get(...)` directly — less code on day one. Its cost: no test could check the 404 → `NotFoundException` mapping without a real server, and switching to `USE_FAKES` or to a staging host would mean editing the repository. With injection, `user_repository_test.dart` passes a `MockClient` that returns any status I want, and `main.dart` is the only place that knows which implementation is real.

### One thing I would do differently in Lab 2
I would write `FakeUserRepository` and the four screen states (loading, error, empty, data) **first**, and build every screen against the fake. The real API arrived early, so I built the list around jsonplaceholder's shape — coordinates as strings, phone with an `x` extension — and the offline and empty states were added late, after the screens already assumed data was always there. Building against the fake first would have made the error view a first-class screen from day one, and the widget test would have existed before the bug it now guards against.

---

## Recording (5 answers on the phone)
Questions recorded: \_\_, \_\_, \_\_, \_\_, \_\_
Two things to change after listening once:
1. 
2. 
