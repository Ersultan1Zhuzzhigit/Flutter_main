# NOTES.md — Practice 15: Interview Day

> Lines marked **[FILL]** can only be written after doing the thing out loud
> (timer, classmate, recording). Everything else was checked against the repository.

## Level 1 — Ninety seconds on my GitHub

### Repository checks (done)
- **Tree:** the Lab 2 code is [practice_12](../practice_12) — `lib/features/`, `lib/core/`, `test/` are at the top of the app folder.
- **Secrets in history:** `git log --all --diff-filter=A --name-only --format= | grep -iE "key\.properties|\.jks|\.keystore|/build/"` → **no output**. No keystore, no `key.properties`, no `build/` was ever added. Both `.gitignore` files list `key.properties` and `*.jks`.
- **What a reviewer would not like:** `.idea/` folders are committed (root and `practice_12/.idea`), the repository name `Flutter_main` with a nested `Flutter_2026-main/` does not say what is inside, and the history is two commits (`first commit`, `flutterprojects`) — one upload, not a plan.
- **Contribution graph:** if the last two months show one green square, a reviewer concludes *"the work was copied in at the end, I can't see how it was built"*. I can't rewrite that history now, so (1) this practice is committed in several commits, as I go, and (2) the README of the users app now has a **Decisions** section that tells the plan the history doesn't.
- **README:** [practice_12/README.md](../practice_12/README.md) rewritten in the starter's order — what it is, screenshots, run lines incl. `USE_FAKES`, architecture in five lines, test count (10 — the broken `flutter create` counter test in `test/widget_test.dart` was removed: it referenced a `MyApp` that no longer exists, so `flutter test` failed to load), team table, decisions.

### To do on github.com (cannot be done from git)
- [ ] Profile: real name, photo, bio `Flutter developer · KBTU · 2026`
- [ ] Rename the repository to something descriptive (e.g. `flutter-users-app` / `flutter-course-2026`), description in one sentence, topics `flutter`, `dart`, `provider`, public
- [ ] Pin this repository + one more (practice_10 or practice_09 cleaned)
- [ ] Release `v1.0.1 (1.0.1+2)` with `app-arm64-v8a-release.apk` attached
- [ ] Take the two screenshots (list, offline) into `practice_12/docs/list.png` and `practice_12/docs/offline.png`

### 90-second look at my own profile (private window, timer) [FILL]
- Saw:
- Did not see:

### 90-second look at a classmate's profile [FILL]
- Classmate:
- What I saw:
- Three sentences I told them — what I would ask first:

## Level 2 — CV
CV: [docs/cv.pdf](docs/cv.pdf) (one page), source [docs/cv.md](docs/cv.md). Skills follow the course outcomes in the syllabus; every "Keep" item points to a file in practice_09/10/12 or study_meet.

"What would you ask me first?" [FILL]
- Someone who hires developers:
- Someone who does not:

## Level 3 — Recording notes
See the end of [INTERVIEW.md](INTERVIEW.md). [FILL]

## Level 4 — Warm-ups (20 minutes each)
Code: [warmups/](warmups/) — one Flutter package, one folder per warm-up, `flutter test` → **5 tests, all passed**.

| Warm-up | Folder | How far in 20 min | Where I stalled | What I'd say at minute 18 |
|---|---|---|---|---|
| 1 Counter + ChangeNotifier + 2nd screen | `lib/warmup1_counter/` | done + widget test **[FILL time]** | | "Next I'd add `select` so the AppBar only rebuilds on the count — want me to?" |
| 2 List from failing fake repo | `lib/warmup2_list/` | 4 branches in a sealed switch, Retry, model test **[FILL time]** | | "I'd move the failure toggle out of the AppBar into the repo test and add a widget test for Retry — start?" |
| 3 Form with two fields | `lib/warmup3_form/` | validators as plain functions + unit test **[FILL time]** | | "I'd extract the submit into a ChangeNotifier and test it — want me to start?" |
| 2 again, two days later | `lib/warmup2_list_second/` | enum + fields instead of sealed classes **[FILL time]** | | |

**Warm-up 2 difference:** first attempt \_\_ min, second attempt \_\_ min → **\_\_ min faster** [FILL]

Run any of them:
```
cd practice_15/warmups
flutter create --platforms=android .     # only once, generates the platform folder
flutter run -t lib/warmup1_counter/main.dart
flutter test
```

## Level 5 — Stories
Written in [INTERVIEW.md → Three stories](INTERVIEW.md#three-stories). The bug story is real and the fix is in this commit: `practice_12/lib/main.dart` read the key `'devApiHostЯ'` (stray Cyrillic letter) while `settings_model.dart` wrote `'devApiHost'`; now both use `SettingsModel.devHostKey`.

Told to the group: story \_\_\_, time \_\_ s (limit 90 s) [FILL]
