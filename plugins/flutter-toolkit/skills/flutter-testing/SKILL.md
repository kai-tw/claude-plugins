---
name: flutter-testing
description: >-
  `flutter-coverage` for Flutter/Dart projects: runs the given test command and reports
  which `lib/` lines were not executed; the project decides whether that blocks. Mutation testing is
  the engine's own command (`dart run dart_mutants`, `npx stryker run`).
  `<cmd> --help` for flags; `references/pr-checks.md` sets the checks up in CI.
  TRIGGER: run tests · coverage · mutation · Stryker · PR checks · CI runner
allowed-tools:
  - Bash
---

# Flutter testing

- `flutter-coverage -- <test command>` — per **line**, not per percent: lists each
  `lib/**.dart` line no test executed, every file in `lib/` by default (`flutter test`
  records nothing outside it), generated files aside. Exit 0 means no findings, 1 means findings, the
  same either way; whether that blocks anything is the project's call. Every `// coverage:ignore-*` pragma (and
  `// coverage-ignore:`, which exempts nothing) in a measured file is listed, since
  the lines it hides were not measured.
  Two exceptions are built in, and the report counts the lines each leaves out:
  drift table definitions (column getters of a class extending drift's `Table`),
  and const constructor declarations with no logic, whose line the VM records or
  not depending on what the run loads (one whose initializer list branches or
  asserts is still measured). Exceptions are added to the script only, never to
  project code.
  A file with no coverage record is NOT-LOADED unless the import-only
  test shows it has no executable line — NO-CODE. Runs with
  branch coverage, so a `throw const …` body no test entered is a gap; a `throw`
  inside `??` / `?:` is listed as unmeasurable; as a statement it is measured.
  `--diff <ref>` narrows it to the files changed since `<ref>` — a PR's base, in CI —
  and `--files` to the files named. It runs the test command only once a Dart file
  needs measuring; with none it exits 0 without running it.
  The test command, and the import-only test after it, queue for a machine-wide slot
  (`$TEST_QUEUE_SLOTS`, default by RAM) so concurrent sessions cannot exhaust memory.
  The slot is held while the test process lives and freed when it exits, however it
  exits. After `$TEST_QUEUE_WAIT` seconds (default 120) with none free it exits 75 with
  no verdict, naming each holder; narrow the scope or run again later.
- Mutation: Dart → `dart run dart_mutants` (flags in its `--help`; `--test-command` is
  required; needs `dart_mutants` in `dev_dependencies`), JS/TS → `npx stryker run`, each with its own reports.
  dart_mutants keeps its own machine-wide slots (`$DART_MUTANTS_SLOTS`,
  `$DART_MUTANTS_SLOT_DIR`). Start a long run
  with the Bash tool's `run_in_background: true` — never `&`, `nohup`, `disown` or
  `setsid`, which the harness cannot see — then end the turn: the session is woken
  when it exits. Never `Monitor`, `tail -f` or a blocking wait on it.

Coverage measures which lines a test executes; mutation measures whether the
tests assert what those lines do. Neither replaces the other.
