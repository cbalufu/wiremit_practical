# Decisions

A dated log: what was decided, why, and any change of mind.

**Where things stand:** the design system, the dashboard, identity and the wallet
are done. Send is a placeholder screen. Face and corner detection and the backend
are mocked; the README lists what is real.

## 16 Dec 2026

### Identity review

- **Step 3 shows the document and the selfie side by side before anything is
  sent.** The person can start again for new photos, or send.
- **The review is mocked in the fake API.** It decides at once: verified, in
  review, or rejected with a reason. A debug switch picks which. Only the
  document's kind and the photos' sizes are passed; nothing is kept.
- **The decision is kept for the session, as a server would keep it,** so Home and
  the Card tab show the new status once the flow closes. Restarting the app
  starts over, which the README says.
- **A rejection is a miss against the identity attempt limit;** a verified or
  in-review answer clears it. No answer isn't the person's doing, so it isn't a
  miss: the screen says so and offers to send again.
- **A rejection says why and what to do differently.** A third one says when to
  try again instead of offering a retry.
- **An answer the app doesn't know is treated as no answer,** never as a
  rejection, so it can't use up a try. An unknown reason is still a rejection,
  with general advice.
- **Closing the flow reloads the account,** so the card unlocks without a manual
  refresh. The flow doesn't open Home itself: the tab shell owns that.

### Balance

- **The balance is hidden until the person chooses to show it.** Before, it showed
  on first launch, so anyone holding the phone saw it. Phones are often shared,
  and the app has no lock of its own. Once shown, that choice is remembered, as
  hiding it already was; card details still need the phone's own check every time.

## 15 Dec 2026

### Selfie screen

- **Face detection is simulated, as the brief allows.** The simulated person looks
  ahead for a moment, then does each pose. It reports through a stream, like the
  corner scan, so a real detector reading camera frames could replace it without
  touching the screen.
- **The front camera, and the same permission steps as the document.** The
  explanation sheet, the reason the camera is off and the trip to settings are
  shared. The selfie's own wording leaves out uploading, which it can't offer.
- **The timer starts when the person taps Start, not when the camera opens.** A
  short "Get ready" view shows the preview and three tips first.
- **A held pose is acknowledged** with "That's it, hold still", so the person
  doesn't move on before the hold counts.
- **A timeout or a fail counts as a miss against the identity attempt limit.**
  Leaving the app mid-check, a camera that won't start or a photo that fails
  doesn't: none of those is the person's doing. A pass clears the count.
- **Each miss says what to do differently,** with the tries left: move sooner for
  a timeout, stay in the oval for a lost face, find a spot alone for a second
  face.
- **The selfie is taken after the last pose, kept in memory, and the camera's
  copy is deleted,** as for the document.
- **A debug switch** makes the check pass, time out or see a second face.

### Wallet

- **Only a verified customer can add the card.** The button stays visible with a
  lock, says why, and links to verification. While identity is in review it says
  that instead, with no link.
- **Wrong codes count against a "wallet" attempt limit,** the same rule as identity
  but counted separately. `000000` is the one wrong code. A call that gets no
  answer, or an answer the app doesn't know, never counts as a miss.
- **A wrong code sends a new one,** and the resend button waits 30 seconds after
  each code.
- **A card that isn't eligible ends the flow with no retry,** because trying again
  wouldn't help. The right code still clears the wrong-code count.
- **An added card is remembered** in secure storage, and the button becomes an
  "In Google Wallet" or "In Apple Wallet" chip, so it's never offered twice.
- **Card details need a fingerprint, a face or the phone's own passcode.**
  Biometrics aren't required: the passcode is just as strong and works for
  everyone. A phone with no screen lock can't show them.
- **Details hide after 30 seconds, when the app is left, and on every launch.**
  On iOS they also hide when the app goes inactive, so the app switcher never
  shows them. Nothing about them is saved.
- **Screenshots and screen recording are blocked on Android,** which also blanks the
  app in the switcher. It applies to the whole app, not just the card, because the
  balance is on screen too.
- **`local_auth` was added** for the fingerprint, face and passcode check. It is
  the Flutter team's own package and on the brief's list.
- **Two debug switches:** "Verified" unlocks the card without a verification, and
  "Not eligible" makes the bank refuse the card.

## 14 Dec 2026

### Selfie prompts

- **Four prompts: turn left and turn right every time, then one of look up or look
  down, and one of blink or smile, in a shuffled order.** Both sides of the face are
  always seen, and the order can't be learned in advance.
- **The picker takes an optional random source.** Tests pass a seeded one and check
  every rule over 200 orders, so a broken rule can't pass on one lucky draw.
- **Left and right are the person's own,** not the mirrored preview's.
- **Each prompt has 8 seconds, counted from when it's shown, and the pose must be
  held for 1 second.** A flick past the pose doesn't count, and breaking the pose
  starts the hold again. Running out of time is a timeout, not a fail.
- **A check fails for two things only: a second face in the frame, at once, or the
  face out of frame for more than 1.5 seconds.** The short grace covers a turn that
  goes a little too far. A wrong pose isn't a fail; it just doesn't count.
- **The session is a plain immutable class with time passed in.** Tests set exact
  times, and the screen feeds it the detector's readings.

### Attempt limiter

- **Three misses start a 15-minute wait, and a second failed round ends the day.**
  Only wrong answers count; a call that fails isn't the person's mistake.
- **A day is 24 hours from the end of the first round,** not midnight to midnight.
  That avoids time zones, and nobody gets fresh tries by waiting until 00:01.
- **Identity and wallet are counted separately.** Failing a face check shouldn't
  stop someone entering a card code.
- **Unreadable saved counts start fresh.** A locked-out customer couldn't repair
  them. The cost is that damaging the data resets the limit.
- **Moving the phone's clock back doesn't shorten a wait,** because time never runs
  earlier than the last miss. Moving it forward does, and only a server can catch
  that. A real backend should enforce the limit; this one is for the interface.

### Document capture

- **Photos and files stay in memory, and the plugins' copies are deleted at once.**
  Both the camera and the file picker write an unencrypted copy to the app's
  temporary folder. Checked on an emulator: nothing is left after a photo or an
  upload.
- **`camera`, `permission_handler` and `file_selector` were added.** The brief allows
  all three kinds. `file_selector` is the Flutter team's own and handles PDFs, which
  `image_picker` doesn't.
- **The camera is the only new permission.** The camera package also asks for the
  microphone and storage on Android; both are removed.
- **Files are judged by their contents, not their name.** A renamed file can't get
  past the check. 5 MB means 5 x 1024 x 1024 bytes.
- **Finding the corners is simulated,** as the brief allows. It reports through a
  stream, so a real detector could replace it without touching the screen.
- **No camera means a placeholder in debug builds only.** A release build offers the
  upload instead, because it should never make up a photo.
- **A refusal is never a dead end.** Upload stays available, and a final refusal
  links to the phone's settings and picks up from there on return.
- **Android is compiled against SDK 37,** which `permission_handler` needs. The
  Android versions supported don't change.

## 13 Dec 2026

### Project

- **Android and iOS only.** The brief rules out web and desktop builds, so those
  folders were removed.
- **Flutter 3.50.3.** The plan said 3.50.2; this is the latest stable patch.
- **Riverpod for state, with hand-written providers.** It is familiar, checked at
  compile time, and injects dependencies without a `BuildContext`. No codegen, to
  keep dependencies down.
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

### Dashboard

- **One fake API behind every repository.** It returns raw JSON after a delay, so
  it is the single place to swap for a real backend. `Failed` means no answer
  arrived; a refusal, such as a wrong code, will be an ordinary value.
- **Activity is generated from a seed, one page at a time.** Each of the 1,000
  items depends only on its index and the day, so there is no database and tests
  always see the same data.
- **Settings are read from secure storage before the first frame.** Reading them
  later would flash a hidden balance on screen at launch. The cost is a slightly
  longer start.
- **A failed refresh keeps the last account on screen,** marked with the time it
  was loaded. Only a failed first load shows the full error.
- **Unknown values from the API fail safe.** An unknown identity status keeps the
  card locked, and an unknown payment status shows as pending, never paid.
- **Android backup is off.** The Keystore key isn't backed up, so restored values
  couldn't be read.
- **Features don't open each other.** The tab shell owns the routes between them,
  so the dashboard only says "verify" or "open card".

### Testing

- **One golden, of a sheet of four components, in light and dark.** The balance,
  banner, card tile and button cover the palette, type scale and shapes in a single
  picture. The dashboard was the main alternative, but it will keep changing as
  identity and wallet are built, and widget tests already cover its content. The
  card tile alone never shows the primary green.
- **Goldens are made and checked on Linux,** because text renders differently on
  macOS.
- **CI checks formatting, analysis and tests on every push,** for the app and
  `wm_ui`, on Flutter 3.50.3. The version is pinned so a new release can't turn it
  red. Flutter is cloned from its own repository rather than through a third-party
  action. It doesn't build the app, to keep it quick.

### Still open

- The wallet button has a neutral icon until Apple's and Google's official artwork
  is added.
- The chip, banner and message state each repeat the same tone-to-colour mapping.
  It should move to one place.
- Run on an Android 16 emulator only: no physical phone and no iOS build yet.
- Scrolling and startup haven't been measured in profile mode.
