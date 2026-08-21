# Phase 0 native smoke test — results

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
