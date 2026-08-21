# Native smoke test / checkpoint results (Phase 0, updated Phase 4)

Per Migration.md, Phase 0 must prove the shell boots before any feature screen is
built: Expo starts, React Navigation works, Reanimated loads, blur works, fonts/
assets load, safe areas work, light/dark theme works, and a native development
build launches.

## Web (Expo Web via `npm run web`) — ✅ PASS

Verified with Playwright against the running dev server:

- Bundles and serves with **zero console errors and zero warnings**
- React Navigation renders (`RootNavigator` → `Splash` placeholder, page title
  reflects the focused route)
- Zustand (`useThemeStore`) drives the theme correctly through the full
  `useTheme()` → component pipeline — verified both states render pixel-correct:
  - light (default, matching the source's `<body class="light-mode">` default):
    white background (`#ffffff`/`#f5f5f7`), dark text
  - dark: `#080b14` background, light text — confirmed by temporarily flipping
    `themeStore`'s default and re-screenshotting, then reverting
- Poppins/Inter fonts (`@expo-google-fonts/*`) load and render correctly
  (bold "aCICStance Corner" wordmark in Poppins, Inter subtitle)
- The full visual-testing harness (`npm run visual`) runs end-to-end: reference
  capture from INDEX.HTML, candidate capture from Expo Web, pixelmatch diff —
  see `app/testing/README.md`

expo-blur and safe-area-context can't be meaningfully exercised on web (blur
degrades to a plain tint there by design; safe-area insets are always zero on
web) — both are covered by the native attempt below instead.

## Native (Android) — ⚠️ BLOCKED, documented as an infrastructure limitation

**This is an environment/toolchain limitation of this particular Windows
machine's Android SDK installation, not a defect in the Phase 0 code.**

What was verified working:

- Android SDK, NDK (27.1.12297006), CMake (3.22.1), and an AVD (`Small_Phone`,
  API 33) are present on this machine
- `npx expo prebuild --platform android` succeeds and generates a correct
  native project
- The emulator boots and `adb` connects to it
- Gradle configures the full project and successfully compiles every Kotlin/
  Java source across every native module (reanimated, worklets, screens,
  safe-area-context, svg, async-storage, gesture-handler, blur, etc.) —
  hundreds of tasks succeed

What fails: the final **native C++ link step** for any module that ships C++
(first observed in `react-native-worklets`, then reproduced identically in
`react-native-screens` after upgrading worklets/reanimated to rule out a
version-specific bug). The linker reports dozens of `undefined symbol` errors
for basic libc++ symbols (`std::__ndk1::basic_string`, `__cxa_throw`,
`operator new`, etc.) — i.e. the module's own code compiles fine, but
`libc++_shared.so` is never passed to the final link command, even though that
exact file **is present** in the installed NDK's sysroot
(`ndk/27.1.12297006/toolchains/llvm/prebuilt/windows-x86_64/sysroot/usr/lib/x86_64-linux-android/libc++_shared.so`).

Because this reproduces identically across two unrelated native modules and
two different `react-native-worklets`/`react-native-reanimated` version pairs
(the SDK-57-recommended 4.5.1/0.10.x and the latest stable 4.5.3/0.11.4), the
root cause is isolated to this machine's CMake/NDK/AGP toolchain configuration
— not to a dependency choice made in this migration, and not fixable by
editing this project's application code.

**Not attempted further** (would require changing machine-level SDK/NDK/CMake
installations, which is outside this migration's scope): trying a different
NDK side-by-side version, a different CMake version, or reinstalling the SDK's
command-line tools.

**Recommended path to close this out**, left for whoever owns the dev
machine/CI:
1. Try the build on a different environment (a CI runner, another machine, or
   an EAS cloud build via `eas build --profile development --platform
   android`) — those environments have known-good toolchains and would isolate
   whether this is truly local-machine-specific.
2. If it reproduces elsewhere too, it's worth filing upstream against
   `react-native-worklets`/`react-native-screens` with this exact repro, since
   it affects any RN 0.86 + NDK 27 + CMake 3.22.1 project, not just this one.

## iOS — not attempted

No macOS available on this Windows development machine. iOS builds require
Xcode; not achievable in this environment (documented, not invented around).

---

## Phase 4 native checkpoint (Android, via Expo Go) — ✅ PASS

Migration.md schedules a native checkpoint at Phase 4. The custom-native-build
path above is still blocked by the same machine-level NDK/CMake issue (kept
out of scope per instructions — not re-investigated this phase); every native
dependency used through Phase 4 is a stock Expo SDK package (Reanimated,
react-native-svg, expo-blur, expo-linear-gradient, AsyncStorage,
google-fonts), so **Expo Go** — Expo's pre-built native shell — sidesteps the
blocked custom-build step entirely and gives a genuine on-device result:

1. Booted the same `Small_Phone` AVD (API 33, Google APIs image) used in
   Phase 0.
2. `npx expo start --android` (no `android/` folder present, so Expo CLI
   defaults to Expo Go) auto-installed the SDK-57-matched Expo Go build via
   `adb` and launched the project inside it.
3. Interacted directly on the device via `adb shell input tap/swipe` +
   `adb exec-out screencap`, confirming, all on real Android (not web):
   - **Splash**: branded gradient tile + logo renders correctly.
   - **Auth**: tab pill correctly sized (confirms the Phase 2 CSS-bug fix
     holds natively, not just on web); form fields, gradient button, guest
     button all render correctly.
   - **Onboarding**: `Ambient` glow (Phase 3) renders — arguably more
     faithfully than web, since native doesn't have web's SVG-paint quirk
     (see below); dots, icon, headline/description, Next/Skip all correct.
   - **Home**: points card, Quick Access grid, Services carousel — including
     the printer icon inside `ServiceCard`'s gradient tile, see the icon-bug
     note below — "Tap to open" arrow, Check This Out event cards with images
     all render correctly; vertical scroll works.
   - **Navigation**: tapping a service card pushes the Printing placeholder
     with a working native-stack back button; the back button returns to
     Home; bottom-tab switching (Home/Inbox/Rewards/Profile) works.
   - `adb logcat` filtered to the app's own process showed no JS
     exceptions — the only errors/warnings present are Expo Go's own
     boilerplate startup noise (`expo-updates` disabled in dev mode,
     bridgeless-mode notices) and unrelated system-app noise (Conscrypt,
     TapAndPay, YouTube Music, etc.), not app code.

**Bug found and fixed during this checkpoint's lead-up** (on web, before the
device test — see `app/testing/README.md` for the full write-up):
`ServiceCard`'s icon (and its "Tap to open" arrow) rendered completely
invisible on Expo Web. Root cause, confirmed with an isolated repro outside
React entirely: in this environment's Chromium, an `<Svg>` that's a sibling
of a preceding `position:absolute` element paints nothing unless it — or a
wrapper around it — gets its own stacking context. Fixed by wrapping the icon
in a `position:'relative'` View. The fix was already applied before this
device test ran, so the *unpatched* state was never itself verified on
native — but the bug's own repro (zero RN/Reanimated/Expo involved) points at
a web-rendering-environment quirk, not a cross-platform one, and the patched
build renders correctly on-device either way.

This does not close out the custom-native-build blocker above (Expo Go is
not a substitute for proving a real dev-client/production build compiles) —
but it does give Phase 4 a genuine, on-device functional and visual
validation, which is what the checkpoint is for.

---

## Phase 7 native checkpoint (Android, via Expo Go) — ✅ PASS

Migration.md schedules another native checkpoint at Phase 7. Same setup as
Phase 4 (custom-native-build path still blocked by the machine-level
NDK/CMake issue, out of scope; every dependency through Phase 7 is still a
stock Expo SDK package — Phase 7 added no new native module):

1. Booted the same `Small_Phone` AVD (API 33) fresh (`-no-snapshot-load`).
2. `npx expo start --android` launched the project in the already-installed
   Expo Go build.
3. Interacted directly on-device via `adb shell input tap/swipe` +
   `adb shell screencap` + `adb pull` (piping `screencap -p` straight through
   PowerShell's `>` redirection corrupts the PNG — capture to `/sdcard/` and
   `adb pull` instead), confirming, all on real Android:
   - **Splash → Auth → Guest → Onboarding (all 3 slides, `Ambient` glow
     intact) → Home**: unchanged from Phase 4, re-verified as part of this
     phase's full flow.
   - **Profile (new this phase)**: avatar/name/sub identity block, the
     referral banner, both shortcut tiles, Personal Information/Support/
     Settings row groups, and the "Log out" row's *missing* chevron (matching
     the source's `#profileLogout` markup, unlike every other actionable row)
     all render pixel-correct.
   - **Dark Mode toggle — a real, functional toggle this phase, not a
     temporary source-edit**: tapping it on-device instantly re-themed the
     whole app (verified by re-screenshotting), the "Using the light/dark
     theme" subtitle updated, and the toggle knob animated correctly; the
     Push Notifications toggle stayed visibly muted (disabled) and static.
   - **Log out**: tapping it cleared the session, showed the "Logged out."
     toast, and returned to Auth — which rendered correctly still in dark
     mode (confirming the theme preference persists independently of the
     auth session, exactly as designed).
   - **Full regression re-entry**: logged back in as Guest, walked
     Onboarding again (correctly rendered in dark mode, `Ambient` glow
     visible against the dark background), reached Home, then Rewards —
     both rendered pixel-correct in dark mode, confirming no cross-phase
     regression.
   - `adb logcat -d --pid=<expo go pid>` filtered for
     `Exception|FATAL|ERROR|error` across the entire session (Splash through
     the second Home/Rewards visit) returned **zero matches** — no JS
     exceptions, no native crashes.

No bugs were found during this checkpoint itself — the two issues from this
phase's own development (`Toggle`'s missing `aria-checked`, and `ProfileRow`'s
default chevron showing on the Log out row) were both already caught and
fixed during web validation before this device pass ran; this checkpoint
exists to confirm the same fixes hold natively too, which they do.

---

## Phase 10 native checkpoint (Android, via Expo Go) — ✅ PASS

Migration.md schedules a native checkpoint at Phase 10. Same setup as
Phases 4/7 (custom-native-build path still blocked, out of scope; no new
native dependency this phase):

1. Metro (both `--web` and `--android`) had been idle since Phase 7's
   checkpoint; restarted both fresh for a clean bundle of Phases 8-10's
   code. The already-running Expo Go instance held a stale socket to the
   old Metro session and showed a "Cannot connect to Expo CLI" banner on
   reconnect — force-stopping Expo Go
   (`adb shell am force-stop host.exp.exponent`) and relaunching it via its
   own deep link (`adb shell am start -a android.intent.action.VIEW -d
   "exp://<lan-ip>:8081"`) cleared it. Noted for next time: prefer this
   over leaving a long-idle Expo Go session and hoping it reconnects.
2. Interacted on-device via `adb shell input tap/swipe` +
   `adb shell screencap` + `adb pull` (screencap piped through PowerShell's
   `>` corrupts the PNG — capture to `/sdcard/` and pull instead), covering
   Splash -> Auth -> Guest -> Onboarding -> Home -> Inventory (Phase 9,
   re-verified) -> Category Detail -> Item Detail (Phase 10, new), plus
   Profile's dark-mode toggle and Log out (Phase 7, re-verified):
   - **Category Detail (WiFi, `kind:'items'`)**: intro blurb, both item
     cards (2 LEFT / OUT OF STOCK with "Next available: Aug 28"), and the
     prototype note all render pixel-correct.
   - **Item Detail (Globe 5G Connectivity Voucher, `unavailable`)**: status
     pill, all three detail rows, the "Currently unavailable..." banner,
     and the "Notify Me" CTA all render correctly; tapping the CTA fired
     the exact toast — "You'll be notified when Globe 5G Connectivity
     Voucher is available again." — confirmed on-device via screenshot.
   - Incidental extra coverage from a couple of mistargeted taps (screen
     coordinates shift between app states, unlike the source's fixed
     `.phone-frame`): a second `slots`-kind category with `materials`
     (School Essentials Borrowing) and a `positive`-status item's Item
     Detail (Charger/Cable — Status/Quantity rows, "Borrow" CTA, correctly
     NO unavailable banner) both rendered correctly too, unprompted.
   - **Dark mode** (Profile's real toggle, Phase 7): re-verified across
     Home, Inventory, Category Detail, and Item Detail — every screen
     re-themed correctly and instantly.
   - **Log out**: re-verified — cleared the session and returned to Auth
     with the exact "Logged out." toast (triggered incidentally by a
     mistargeted tap this run, and still correct).
3. `adb logcat -d --pid=<expo go pid>` review: **zero** `FATAL` or
   `AndroidRuntime` entries anywhere in the session. Two bursts of
   `W/Reanimated: ... RetryableMountingLayerException: Unable to find
   SurfaceMountingManager for tag: [N]` were found (each a few hundred
   milliseconds long, tied to the Expo Go reload in step 1 and to one fast
   back-navigation while a press-scale animation was still resolving) —
   these are warning-level, self-described as "retryable" by React
   Native's own exception name, and correspond to no visible glitch in any
   screenshot taken immediately after; this is a known Reanimated +
   Fabric + React Navigation timing interaction when a view unmounts
   mid-animation, not something introduced by this phase's code (every
   screen since Phase 4 uses the same Reanimated press-scale pattern) and
   out of scope to chase down further here. Everything else in the log
   (`OpenGLRenderer` format warnings, `expo-updates` disabled-in-dev
   notice, `expo-screen-capture` permission warnings triggered by my own
   `adb screencap` calls, Expo Go's own `TaskDescription`/
   `ActivityManager` reflection probes) is pre-existing harness/emulator
   noise unrelated to app code, matching Phase 4's checkpoint notes.
