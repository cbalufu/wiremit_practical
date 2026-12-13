# Decisions

A dated log: what was decided, why, and any change of mind.

**Where things stand:** the design system (`packages/wm_ui`) and its gallery are
done. The app is a shell that opens the gallery. The dashboard is next.

## 13 Dec 2026

### Project

- **Android and iOS only.** The brief rules out web and desktop builds, so those
  folders were removed.
- **Flutter 3.50.3.** The plan said 3.50.2; this is the latest stable patch.
- **Riverpod for state, with hand-written providers.** It is familiar, checked at
  compile time, and injects dependencies without a `BuildContext`. No codegen, to
  keep dependencies down. Only the `ProviderScope` is in place so far.
- **`material_ui` is a dependency** because Material now ships outside the Flutter
  SDK. It is Flutter's own Material library, not a third-party UI kit.

### Design system

- **One `wm_ui` package with separate `tokens.dart` and `components.dart`.**
  Components read tokens, never the reverse. That is a convention, not something
  the compiler enforces.
- **Brand colours live in a `ThemeExtension`.** Material's `ColorScheme` has no
  slots for success, warning or card art.
- **The light theme's green is darker than the brand's.** White text on `#4DB34A`
  only reaches 2.7:1. Light mode uses `#2E7A2B` (5.3:1); dark mode keeps
  `#4DB34A` with dark text (7.2:1).
- **Control edges have their own `outline` colour.** The border colour is about
  1.5:1 against a surface: fine for dividers, too faint for inputs, which need 3:1.
- **Poppins is bundled.** The brief allows nothing to be fetched at runtime.

### Components

- **The code input is one text field drawn as six boxes,** not six fields, so
  paste, SMS autofill and screen readers treat it as a normal field.
- **A locked wallet button stays visible, with a lock.** Hiding it would leave
  people wondering where the feature went.
- **Changed: the segmented control stacks when its labels don't fit.** The first
  version split words at 200% text ("Passp-ort").
- **The gallery opens inside the app as well as on its own.** The brief asks for an
  in-app gallery, so the samples live in `wm_ui` and both apps use them.

### Still open

- The wallet button has a neutral icon until Apple's and Google's official artwork
  is added.
- The chip, banner and message state each repeat the same tone-to-colour mapping.
  It should move to one place.
- Nothing has run on a device or emulator yet, and there is no iOS build.
