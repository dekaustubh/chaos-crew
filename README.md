# Chaos Crew

A Claude Code plugin that finds Android bugs you rarely see on your own phone.

- **chaos** kills your app the way Android does when memory runs low, reopens
  it and reports what the user would have lost.
- **grandma** doubles the font size and reports cut-off text, overlapping
  elements and buttons that can't be reached.

Both run on an emulator and point to the likely cause in your code.

## Install

In Claude Code:

```
/plugin marketplace add dekaustubh/chaos-crew
/plugin install chaos-crew@chaos-crew
```

## Use

Start an emulator, open Claude Code in your Android project and run:

```
/chaos-crew:chaos CheckoutScreen
/chaos-crew:grandma CheckoutScreen
```

Use a composable, activity or fragment name, or just describe the screen.
Claude reports problems first and changes code only after you approve.

## Requirements

- Claude Code
- `adb` on your PATH and a running emulator
- Bash (on Windows, use Git Bash or WSL)

## Safety

Use a debug build with test data. The plugin installs your debug build, taps
through the app, kills its process and changes the emulator's font size.

`grandma` restores the font size when it finishes. If you stop it early, reset
the size yourself:

```
adb shell settings put system font_scale 1.0
```

## Roadmap

- [x] Process death
- [ ] Network loss
- [x] Large font sizes (`grandma`)
- [ ] Revoked permissions
- [ ] Doze mode

## Contributing

Issues and pull requests are welcome. To try local changes:

```
claude --plugin-dir ./chaos-crew
```

## License

MIT
