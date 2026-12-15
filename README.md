# Your Guide

A calm phone assistant with a living orb, a photo picker that stacks your picks behind the chat box, and inline cards for calendars, flights and notes. Built in Flutter, light theme.

![Your Guide](docs/hero.png)

## Demo

![Photo stack demo](docs/demo.gif)

The full walkthrough video is at [docs/demo_square.mp4](docs/demo_square.mp4).

## Features

- **Living orb.** A fragment shader (`shaders/orb.frag`) that breathes when idle and reacts while it listens, thinks and speaks.
- **Photo stack.** Picked photos fan out behind the input bar. Swipe, or long-press and drag, to spin through them; a spring settles the stack on a card. Tap it to open the full-screen viewer.
- **Attach menu.** Photos, Files and a "Think harder" toggle.
- **Inline cards.** Day picker, date-range calendar, move-meeting, boarding pass and note cards appear inside the chat.
- **Voice.** Replies are read aloud with text-to-speech.
- **Works offline.** Without an API key the app gives built-in demo replies.

## Screenshots

| Home | Attach menu | Photo picker | Viewer |
|---|---|---|---|
| ![](docs/screenshots/01_home.png) | ![](docs/screenshots/02_attach_menu.png) | ![](docs/screenshots/03_photo_picker.png) | ![](docs/screenshots/04_viewer.png) |

| Chat | Calendar | Date range |
|---|---|---|
| ![](docs/screenshots/05_chat.png) | ![](docs/screenshots/06_calendar.png) | ![](docs/screenshots/07_date_range.png) |

## Run it

You need Flutter 3.44 or newer.

```bash
flutter pub get
flutter run
```

That runs the app with demo replies. For live replies from Claude, pass your own key when you build:

```bash
flutter run --dart-define=ANTHROPIC_API_KEY=your-key
```

Never commit a key. A key built into an app can be pulled out of it, so this is fine for a local demo only; a shipped app should call its own backend instead.

To show tap circles for screen recordings:

```bash
flutter run --dart-define=SHOW_TOUCHES=true
```

## Project layout

```
lib/
  main.dart              app entry, theme, tap overlay for recordings
  theme.dart             colours and text styles
  orb/                   orb shader view and its state controller
  state/                 app state, replies (Claude or demo), voice, sample photos
  ui/home_screen.dart    main screen
  ui/attach/             photo panel, thumbnails, full-screen viewer
  ui/cards/              inline chat cards
  ui/widgets/            input bar with the photo stack, chat thread, top bar
shaders/orb.frag         orb shader
assets/photos/           sample photos for the picker
```

The photo stack lives in `lib/ui/widgets/input_bar.dart`.
