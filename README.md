# Wiremit

Bacebile Balufu · Mobile Developer (Flutter) · 16 December 2026

A Flutter app for Android and iOS. A customer can:
- check their balance and activity
- verify their identity with a document and a selfie check
- see their card's details
- add the card to Google Wallet or Apple Wallet

The backend and the face and document detection are mocked, as the brief allows.
Everything else runs on the phone for real.

## Running it

You need Flutter **3.50.3**, the version CI pins. No accounts, keys or network
access are needed: the data ships with the app.

```sh
flutter pub get
flutter run            # on an Android phone or emulator, or an iPhone or simulator
```

Checks, the same ones CI runs on every push:

```sh
dart format --output=none --set-exit-if-changed lib test packages/wm_ui/lib packages/wm_ui/test
flutter analyze
flutter test                          # the app
(cd packages/wm_ui && flutter test)   # the design system
```

To try it on an Android phone without building it, every CI run on GitHub keeps a
debug APK for 64-bit phones for 14 days: open the run, then **Artifacts**. It's a
debug build, so it's slower than a release build, and the debug switches on the
Profile tab can make each check pass or fail.

The design system's gallery opens from **Profile → Component gallery**, or on its
own from `packages/wm_ui/example`.

## What's real and what's mocked

| Part | Real or mocked |
| --- | --- |
| Camera, photos and camera permission | Real (`camera`, `permission_handler`) |
| Fingerprint, face or passcode before card details | Real, the phone's own check (`local_auth`) |
| Secure storage of settings and attempt counts | Real (`flutter_secure_storage`) |
| Blocking screenshots on Android | Real (`FLAG_SECURE`) |
| Backend: account, activity, card details, wallet answer, identity review | Mocked: `FakeApi` returns JSON after a short delay |
| Finding a document's corners | Simulated |
| Face detection in the selfie check | Simulated |
| Adding the card to Google Wallet or Apple Wallet | Mocked: marked as added on the phone only |

Each mock sits behind one interface (`FakeApi`, the corner scan, `FaceDetector`).
A real backend or a real detector, such as ML Kit on camera frames, would replace
it without changing the screens.

## Trying each path

Debug builds have switches under **Profile → Debug**:

- **Fake API:** normal, offline, or no activity.
- **Identity:**
  - corner cut off on the document
  - the selfie passes, times out or sees a second face
  - the review verifies, asks for more time, or rejects
  - "Verified", to unlock the card without verifying
- **Wallet:** the bank refuses the card.

Fixed test values:
- **`000000`** is always the wrong wallet code. Any other 6 digits work.
- **Sample card:** 4000 1234 5678 4417, expiry 08/29, CVV 731. Never a real card.

## How it's built

```
lib/
  core/        shared by features: fake API, attempt limiter, camera, storage, clock
  features/
    dashboard/ identity/ wallet/ profile/ send/
      <use case>/
        data/          repositories: JSON in, domain types out
        domain/        plain Dart: rules and types, no Flutter
        presentation/  screens, view models, state
  home_shell.dart      tabs, and the routes between features
packages/wm_ui/        the design system: tokens, components, gallery
```

- **Vertical slices.** Each use case keeps its own data, domain and presentation,
  and slices never import each other. The tab shell owns navigation, so a feature
  only says "verify" or "open card".
- **Riverpod 3 with hand-written providers.** It's checked at compile time and
  injects dependencies without a `BuildContext`. There's no code generation, to
  keep dependencies down.
- **Sealed state classes.** Each screen switches over every state, so a missing
  case is a compile error.
- **Rules live in plain classes with time passed in.** The attempt limiter and the
  selfie session take the time as a parameter, so tests set exact times.
- **`wm_ui` is a separate package.** Tokens and components are kept apart, and
  colours meet WCAG AA contrast.

The reasons behind each choice, and any change of mind, are in
[DECISIONS.md](DECISIONS.md).

## Packages

| Package | Why |
| --- | --- |
| `flutter_riverpod` | State and dependency injection, checked at compile time |
| `material_ui` | Flutter's own Material library, which now ships outside the SDK |
| `camera` | Document photos and the selfie, kept in memory |
| `permission_handler` | Asking for the camera, and sending a refusal to Settings |
| `file_selector` | Uploading a document, PDFs included. It's the Flutter team's own |
| `flutter_secure_storage` | Settings and attempt counts, in the Keystore and Keychain |
| `local_auth` | Fingerprint, face or passcode before card details. It's the Flutter team's own |
| `flutter_lints` (dev) | The standard lint set |

No analytics, crash reporting or network packages. Nothing is fetched at runtime,
including the Poppins font.

## Security and privacy

- **Photos are never written to storage.** The document and selfie stay in memory.
  The temporary copies the camera and file picker make are deleted at once.
- **The balance is hidden until the person taps to show it,** and that choice is
  remembered.
- **Card details need the phone's own check** (fingerprint, face or passcode). They
  hide after 30 seconds, when the app is left, and in the app switcher.
- **Android blocks screenshots and screen recording** for the whole app, because
  the balance is on screen too. Android backup is off.
- **Attempt limits:** three misses start a 15-minute wait, and a second failed
  round ends the day. Identity and the wallet code are counted separately. The
  counts are kept on the phone, so a real backend would also need to enforce
  them.
- **Unknown answers fail safe.** An unknown identity status keeps the card locked.
  An answer the app doesn't recognise is never counted as a miss.

## Accessibility

- Text scales to 200% without cutting off. Layouts stack or scroll instead.
- Every control has a screen-reader label.
- Prompts and errors are announced as they change.
- Colours meet WCAG AA contrast in light and dark themes.

Not yet checked with TalkBack or VoiceOver; the labels and announcements are
covered by widget tests.

## Testing

298 tests: 216 in the app and 82 in `wm_ui`. They cover:
- domain rules
- repositories against the fake API
- view models
- widget tests of each screen
- one golden sheet of four components in light and dark
- a test that walks the whole identity flow

CI runs format, analysis and both test suites on every push.

It has run on a Pixel 6a and an Android 16 emulator. It hasn't run on an iPhone
yet.

## Known gaps

- Send is a placeholder screen.
- Face and corner detection are simulated, so the selfie check doesn't look at
  real faces yet.
- The identity decision is kept for the session only, as the fake server would
  keep it. Restarting the app starts over.
- The wallet button uses a neutral icon until Apple's and Google's official
  artwork is added.
- Scrolling and startup haven't been measured in profile mode.

## What I'd do next

- Swap the simulated detectors for real ones: on-device face detection for the
  selfie and edge detection for the document.
- A real backend that keeps the identity decision and enforces the attempt limits,
  instead of the phone alone.
- The Send flow.
- Test on more phones, including an iPhone, and with TalkBack and VoiceOver.

## Use of AI

AI was used in building this app. What it did, and what was changed or rejected,
is in [AI_USAGE.md](AI_USAGE.md).
