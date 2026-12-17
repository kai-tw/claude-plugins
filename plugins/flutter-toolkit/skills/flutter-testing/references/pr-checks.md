# PR checks — line coverage and mutation

How to run either check on PRs, on a self-hosted runner. Whether each runs on
every PR, on a schedule or by hand, and whether a gap fails the PR, is the
project's own standard: write it in its CLAUDE.md, and wire the workflow to match.

- **Line coverage.** `diff-coverage --diff <PR base>` reports each line the PR
  changed that no test executed, and exits 0. Add `--fail-on-gap` to fail the
  job on any gap. It queues the test run for a
  machine-wide slot (`TEST_QUEUE_SLOTS`), held while the test process lives and
  freed when it exits however it exits, and exits 75 if none frees within
  `TEST_QUEUE_WAIT` seconds, so a runner shared with local sessions can fail
  the job as busy. The job below sets `TEST_QUEUE_WAIT: 3600` in its `env`:
  CI has no 10-minute tool limit, so it can wait longer.
- **Mutation, scoped after Google's practice.** `dart run dart_mutants --diff
  <PR base> --test-command "flutter test"` mutates only the lines the PR
  changed, one mutant a line, and the job fails while any mutant survives on
  one of them; the survivors are in the engine's report in the job log.
  `--test-command` is required. A JS/TS package runs `npx stryker run`; its
  Stryker config's `thresholds.break` decides when a survivor fails the check
  (`100` for any survivor), and it needs no step in the workflow below.
  `dart_mutants` is a `dev_dependency` of the project and checks its version
  against github.com, so the runner needs network access to it. For mutation
  that reports without failing the PR, add `continue-on-error: true` to its job.

## The runner

A self-hosted runner with the label `flutter`, on a machine with the
toolchain, registered once per repo into its own directory under
`~/actions-runners/` (repo Settings → Actions → Runners → New self-hosted
runner, adding `--labels flutter` to `config.sh`).

Keep each repo's runner up in its own terminal tab with
`~/actions-runners/<dir>/run.sh`. While it's down, a PR's jobs wait queued on
GitHub. An idle runner takes about 60 MB of memory and no CPU. Only use the
runner on a private repo: a public repo's workflows can be made to run a
stranger's code on it.

## The workflow

As `.github/workflows/pr-checks.yml`. Replace the `Prepare` step with what
your build needs in a clean checkout, and the test command with the
narrowest one that still covers the code PRs change. The mutation job's
`timeout-minutes` is the only cap on a run.

```yaml
name: pr-checks
on:
  pull_request:
permissions:
  contents: read
concurrency:
  group: pr-checks-${{ github.event.pull_request.number }}
  cancel-in-progress: true
jobs:
  coverage:
    runs-on: [self-hosted, flutter]
    env:
      TEST_QUEUE_WAIT: 3600
    steps:
      - uses: actions/checkout@v4
        with:
          ref: ${{ github.event.pull_request.head.sha }}
          fetch-depth: 0
      - name: Tools
        run: |
          git clone --quiet --depth 1 https://github.com/kai-tw/claude-plugins "$RUNNER_TEMP/plugins"
          echo "$RUNNER_TEMP/plugins/plugins/flutter-toolkit/bin" >> "$GITHUB_PATH"
      - name: Prepare
        run: flutter pub get && dart run build_runner build --delete-conflicting-outputs
      - name: Line coverage
        # Add --fail-on-gap when the project's standard blocks a PR on a gap.
        run: diff-coverage --diff "origin/$GITHUB_BASE_REF" -- flutter test
  mutation:
    needs: coverage
    runs-on: [self-hosted, flutter]
    timeout-minutes: 120
    steps:
      - uses: actions/checkout@v4
        with:
          ref: ${{ github.event.pull_request.head.sha }}
          fetch-depth: 0
      - name: Prepare
        run: flutter pub get && dart run build_runner build --delete-conflicting-outputs
      - name: Mutants on changed lines
        run: dart run dart_mutants --diff "origin/$GITHUB_BASE_REF" --test-command "flutter test" --workers auto
```

The checkout is the PR's head, not GitHub's merge commit, so the lines the
engine reports are the lines of the PR's diff. A push to the PR cancels the run
still going for the previous one.

Mutation runs only once the coverage job succeeds. Don't add `if: always()` to
it: an `always()` step keeps running after the workflow is cancelled.

For a project that checks on a schedule instead of on every PR, replace
`pull_request:` with `schedule:` (a `cron:` line) and `workflow_dispatch:`, and
point `--diff` at the commit the previous check covered.
