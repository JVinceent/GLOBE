# aCICStance Android Release Plan

**Goal:** a signed, real-data APK that officers can pilot, then members can install.

**Approach:** sign with one org keystore, build with one script that refuses unsafe builds,
share the APK from the public `JVinceent/acicstance-site` GitHub Releases page, and use the
existing `app_config` row to tell old installs to update.

**Tech:** Flutter, Gradle (Kotlin DSL), Supabase (project ACICST), Google Cloud OAuth.

**Basis:** [BACKEND.md](../BACKEND.md) §7.4 (releases) and B1 (auth).

## Where things stand

| Item | State |
|---|---|
| Database migrations 0001–0011 | All on hosted. BACKEND.md B1 still says 0008–0009 are pending |
| Email confirmation | Required on hosted |
| Custom email sender | Not confirmed. Check the dashboard |
| Release signing | Done: signed with the org key |
| Release keystore | Created. Back it up (Task 1, step 3) |
| App icon and name | Done: custom launcher icon, shows as aCICStance |
| `env/dev.json` | Points at the only hosted project, which the CLI lists as production |
| Google sign-in | Only the debug SHA-1 is registered |
| Sentry | Off (no DSN) |
| "Forgot password?" | Tells students to ask an officer, but officers have no screen to reset one |

## Rules for this release

- Application ID is `com.acicstance.acicstance_flutter`. It cannot change after students install.
- One keystore for the life of the app. It never goes into git.
- Every release raises the version name (`1.0.0` → `1.0.1`) **and** the build number.
  The update prompt compares only the version name.
- Release builds use `env/prod.json`. `env/*.json` stays out of git.
- `flutter analyze` is clean and `flutter test` passes before every release.
- Database changes are additive only.

## Problems to avoid

1. A phone with the demo APK cannot install the real one over it. Testers must uninstall the demo first.
2. Per-phone-type APKs get inflated build numbers (2001 and so on), which blocks switching
   formats later. Task 3 forces the plain build number and checks it.
3. A build without the env file is a demo build. Task 3 refuses to build without it.
4. A student who forgets their password has no way back in. Task 4 fixes the message.
5. Sign-up emails that never arrive, or link to `localhost`. Task 7 tests a real sign-up.

---

## Phase 0 — Decide (you, 15 min)

- [ ] **Keystore:** confirm with the council that no aCICStance keystore already exists.
- [ ] **Hosted project:** use the current project as production for the pilot (recommended).
      A separate dev project can come later.

## Phase 1 — Signing key (you, 20 min)

### Task 1: Create and back up the keystore

- [ ] **Step 1:** Run this yourself and choose a strong password:

  ```powershell
  New-Item -ItemType Directory -Force "$HOME\acicstance-keys"
  keytool -genkeypair -v -keystore "$HOME\acicstance-keys\acicstance-release.jks" -alias acicstance -keyalg RSA -keysize 4096 -validity 10000
  ```
- [ ] **Step 2:** Create `acicstance_flutter/android/key.properties` (already gitignored). Use forward slashes:

  ```properties
  storeFile=C:/Users/<you>/acicstance-keys/acicstance-release.jks
  storePassword=<password>
  keyAlias=acicstance
  keyPassword=<password>
  ```
- [ ] **Step 3:** Put the keystore and password in the org password vault, plus one offline copy.
- [ ] **Step 4:** Print the fingerprint and keep the **SHA1** line for Task 6:

  ```powershell
  keytool -list -v -keystore "$HOME\acicstance-keys\acicstance-release.jks" -alias acicstance
  ```

## Phase 2 — Code (developer, 1–2 hours)

Branch: `build/android-release` from `staging`.

### Task 2: Release signing

**Files:** modify `acicstance_flutter/android/app/build.gradle.kts` and
`android/app/src/main/AndroidManifest.xml`.

**Produces:** release builds signed from `android/key.properties`; debug-signed if the file is
absent, so everyday `flutter run --release` and CI still work.

- [ ] **Step 1:** Load the properties file and use it for release builds:

  ```kotlin
  // top of file
  import java.util.Properties

  val keyPropsFile = rootProject.file("key.properties")
  val keyProps = Properties().apply { if (keyPropsFile.exists()) keyPropsFile.inputStream().use { load(it) } }

  // inside android { }, before buildTypes
  signingConfigs {
      if (keyPropsFile.exists()) create("release") {
          storeFile = file(keyProps.getProperty("storeFile"))
          storePassword = keyProps.getProperty("storePassword")
          keyAlias = keyProps.getProperty("keyAlias")
          keyPassword = keyProps.getProperty("keyPassword")
      }
  }

  // buildTypes.release
  signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
  ```
- [ ] **Step 2:** Add `<uses-permission android:name="android.permission.INTERNET"/>` to the main
      manifest. Release builds currently get it only because a plugin adds it.
- [ ] **Step 3:** Run `flutter build apk --release`, then
      `C:\Android\Sdk\build-tools\36.0.0\apksigner.bat verify --print-certs build\app\outputs\flutter-apk\app-release.apk`.
      Expected: the certificate is yours, not `CN=Android Debug`.
- [ ] **Step 4:** Commit `build(android): sign release builds with the org keystore`.

### Task 3: One-command release build

**Files:** create `acicstance_flutter/scripts/build-release.ps1`.

**Produces:** `.\scripts\build-release.ps1 [-EnvFile env/prod.json]` writing
`build\release\aCICStance-<version>-arm64-v8a.apk` and `-armeabi-v7a.apk`.

- [ ] **Step 1:** The script stops with a clear message if the env file is missing, its
      `BACKEND` is not `supabase`, or `android/key.properties` is missing.
- [ ] **Step 2:** It runs `flutter analyze` and `flutter test`, stopping on failure, then:

  ```powershell
  flutter build apk --release --split-per-abi --dart-define-from-file=$EnvFile -P force-version-code-ignoring-abi=true
  ```
- [ ] **Step 3:** For each APK it checks with `apksigner` that the signer is not `Android Debug`,
      and with `aapt dump badging` that `versionCode` equals the build number in `pubspec.yaml`.
- [ ] **Step 4:** Try it without `env/prod.json` (expected: stops), then with it (expected: two
      APKs, `versionCode='1'`).
- [ ] **Step 5:** Commit `build: add release build script`.

### Task 4: Fix the "Forgot password?" message

**Files:** modify `lib/screens/auth/login_form.dart`; test in `test/google_sign_in_test.dart`.

- [ ] **Step 1:** Add a failing test: with a Google-enabled `FixtureAuthRepository`, tapping
      "Forgot password?" shows
      `Use Continue with Google with your school account. It signs in to the same account.`
- [ ] **Step 2:** Show that text when `AuthStore.supportsGoogle` is true; keep the current text otherwise.
- [ ] **Step 3:** Run `flutter test test/google_sign_in_test.dart` (expected: pass) and commit
      `fix(auth): point forgotten passwords to Google sign-in`.

A full email password reset is a separate, later task.

### Task 5: Version and release notes

**Files:** create `CHANGELOG.md`; modify `BACKEND.md` (B1 status).

- [ ] **Step 1:** Keep `version: 1.0.0+1` for the first release. Add a `CHANGELOG.md` entry for 1.0.0.
- [ ] **Step 2:** Correct the B1 "Open" list in `BACKEND.md`, commit
      `docs: add 1.0.0 release notes`, and open a pull request into `staging`.

## Phase 3 — Services (you, 1 hour)

### Task 6: Google sign-in for the release key

- [ ] Google Cloud → project aCICStance → Clients → Create client → **Android**, package
      `com.acicstance.acicstance_flutter`, SHA-1 from Task 1. Keep the debug client.

### Task 7: Sign-up email

- [ ] Supabase → Authentication → SMTP: use the Corner's Gmail with an app password
      (`smtp.gmail.com`, port 587). Gmail limits daily sending, so watch it during sign-up week.
- [ ] Authentication → URL Configuration: set Site URL to
      `https://jvinceent.github.io/acicstance-site/`, not `localhost`.
- [ ] Authentication → Rate Limits: raise the hourly email limit enough for a sign-up drive.
- [ ] Test: sign up with an SR Code, receive the email, confirm, log in.

### Task 8: Production data

- [ ] Copy `env/dev.json` to `env/prod.json` and set `SENTRY_ENVIRONMENT` to `prod`.
- [ ] Back up first: `npx supabase db dump --remote --data-only -f "$HOME\acicstance-keys\backup.sql"`.
- [ ] In Studio and the officer console, review and remove test data; set real stock, print
      slots, events and FAQs.
- [ ] Add council emails to `role_grants`.
- [ ] Optional: create a Sentry project and put its DSN in `env/prod.json`.

## Phase 4 — Officer pilot (you and officers, 1 week)

### Task 9: Build, test, share

- [ ] Run `.\scripts\build-release.ps1`.
- [ ] On a real phone, after uninstalling the demo:

  | Check | Expected |
  |---|---|
  | Continue with Google, school account | Signs in |
  | Personal Gmail | Refused |
  | SR Code sign-up | Email arrives, then log in works |
  | Google and SR Code, same address | One account |
  | Print request with a file | Appears in the officer queue; status updates on the phone |
  | Item request | Appears for officers |
  | Close and reopen | Still signed in |

- [ ] Create a release `v1.0.0` on `JVinceent/acicstance-site` and attach both APKs.
- [ ] In the Supabase SQL editor:

  ```sql
  update public.app_config
  set latest_version = '1.0.0', min_supported_version = '1.0.0',
      download_url = 'https://github.com/JVinceent/acicstance-site/releases/latest';
  ```
- [ ] Officers use it for a week and report problems. Fix them as `1.0.1+2` and confirm the
      update prompt appears on `1.0.0`.

## Phase 5 — Members rollout

**Start when:** the pilot week has no blocking problems.

- [ ] Add Terms of Use to the site (acceptable use, print content rules, points have no cash value).
- [ ] Inform BatStateU's Data Privacy Office and name an officer as data protection contact.
- [ ] Mark points, rewards and referrals as "coming soon" in the announcement.
- [ ] Announce the download link with install steps (Android 8.0+, allow installs from this source;
      most phones use the `arm64-v8a` file).
- [ ] Move the Supabase, Google Cloud and site accounts to org ownership with two officer admins.

Google Play, iOS, the officer web build, and phases B6–B8 are outside this plan.
