# Contributing to aCICStance

How we branch, commit and open pull requests. Setup and run instructions are in the
[README](README.md).

## Branches

| Branch | What it holds | How changes get in |
|---|---|---|
| `main` | Stable, releasable code | Pull request from `staging` (or an urgent `hotfix/…`) |
| `staging` | Finished work being tested together | Pull request from your branch |
| your branch | One task | Your commits |

**Never push directly to `main` or `staging`.**

Name your branch `<type>/<short-description>`, lowercase with hyphens:

```
feat/printing-color-preview
fix/android-min-sdk
docs/setup-guide
backend/b6-rewards          (backend phases from BACKEND.md)
```

## Everyday workflow

```bash
# 1. Start from the latest staging
git switch staging
git pull
git switch -c fix/android-min-sdk

# 2. Work, then check what changed
git status
git diff

# 3. Stage files by name, then commit
git add acicstance_flutter/android/app/build.gradle.kts
git commit -m "build(android): raise minimum SDK to 26"

# 4. Push your branch and open a pull request into staging
git push -u origin fix/android-min-sdk
```

Avoid `git add .`. Building the app rewrites some generated files; commit those only if
you added or removed a package.

If `staging` moved while you were working, bring it into your branch:

```bash
git fetch origin
git merge origin/staging
```

## Commit messages

We use [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <summary>

<body: why the change was needed, optional>

<footer: "Closes #12" or "BREAKING CHANGE: …", optional>
```

**Types**

| Type | Use it for |
|---|---|
| `feat` | A new feature |
| `fix` | A bug fix |
| `docs` | Documentation only |
| `style` | Formatting only, no change in behaviour or appearance |
| `refactor` | Restructuring code without changing behaviour |
| `test` | Adding or fixing tests |
| `build` | Build setup or dependencies |
| `ci` | GitHub Actions checks |
| `chore` | Other upkeep |

**Scopes** (optional) name the part you touched: `auth`, `home`, `printing`, `inventory`,
`requests`, `officer`, `rewards`, `inbox`, `profile`, `events`, `drrm`, `feedback`,
`android`, `web`, `db`, `deps`.

**Summary line**

- Write it as a command: "add", not "added" or "adds".
- Start lowercase, no period at the end.
- Aim for 50 characters, never more than 72.
- One commit does one thing.

| Weak | Better |
|---|---|
| `inventory` | `feat(inventory): add item request cart` |
| `fix bug` | `fix(printing): correct total for color pages` |
| `updates` | `docs: explain how to run against supabase` |

**With a body**

```
build(android): raise minimum SDK to 26

sentry_flutter requires API 26, so Android builds failed with the
default of 24. Phones on Android 7.x can no longer install the app.
```

Commits carry their author's name only: no `Co-Authored-By` lines or tool credits.

## Pull requests

### Title

Same format as a commit summary. It becomes the commit message on `staging`.

```
feat(printing): preview total before submitting
```

### Description

GitHub fills in [our template](.github/pull_request_template.md). Complete every section,
and tick only the checks you actually ran.

```markdown
## Summary
Raises the Android minimum SDK from 24 to 26. sentry_flutter requires API 26,
so the Android build failed on a fresh clone.

## How it was tested
- [x] `flutter analyze` reports no issues
- [x] `flutter test` passes locally (includes goldens, which CI skips)
- [x] Android build succeeds (`flutter build apk --debug`)
- [x] Tried it in the app (fixture and/or Supabase mode): fixture, Android 14 emulator

## Database
- [x] No database changes

## Screenshots
No visual change.
```

(The ticks above show the format. Tick your own only after running each check.)

### Size

Keep pull requests small, ideally under about 400 changed lines. Split larger work.

## Review and merge

1. All GitHub checks must pass.
2. At least one teammate approves. You cannot approve your own pull request.
3. Resolve every review comment before merging.
4. The maintainer (`@JVinceent`) merges and decides when.
5. Use **Squash and merge** into `staging`, then delete your branch.

Reviewers: be specific and kind, and say whether a comment must be fixed or is a suggestion.

## Releasing to main

When `staging` is tested and ready, the maintainer opens a pull request from `staging`
into `main` and uses **Create a merge commit** (not squash, so the two branches stay in step).

For a release, bump `version` and build number in `acicstance_flutter/pubspec.yaml`, sign
with the org keystore only, and add an entry to `CHANGELOG.md`, creating it on the first
release (BACKEND.md §7.4).

**Urgent fix to a released app:** branch `hotfix/…` from `main`, open a pull request into
`main`, then merge `main` back into `staging`.

## Never commit

- `env/*.json` (except `env/example.json`), passwords, API keys or service-role keys
- Signing keystores
- Real student data: names, SR Codes, emails, uploaded files
- Build output or downloaded tools (`build/`, `node_modules/`)

If a secret gets pushed, tell the maintainer right away. Deleting the file is not enough;
the key has to be replaced.

## Database changes

Add a new file under `supabase/migrations/`. Never edit a migration that has been applied,
and only make additive changes: older app versions still call the old functions.

## Before you push

- [ ] My branch is not `main` or `staging`
- [ ] `flutter analyze` is clean and `flutter test` passes
- [ ] Android build works, if I changed Android files or packages
- [ ] I checked `git diff --staged`: no secrets and no unrelated files
- [ ] My commit messages follow the format above
