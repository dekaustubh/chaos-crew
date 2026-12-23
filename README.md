# Chaos Crew

A Claude Code plugin that finds Android screens that lose their state after
process death.

When Android needs memory, it kills apps in the background. If a screen doesn't
save its state, users come back to an empty form. Chaos Crew has Claude fill in
your screen on an emulator, kill the process, reopen the app and report what
was lost, with the likely cause in your code.

## Install

In Claude Code:

```
/plugin marketplace add dekaustubh/chaos-crew
/plugin install chaos-crew@chaos-crew
```

## Use

Start an emulator, open Claude Code in your Android project and run:

```
/chaos-crew:chaos checkout screen
```

Claude reports problems first and changes code only after you approve.

## Requirements

- Claude Code
- `adb` on your PATH and a running emulator
- Bash (on Windows, use Git Bash or WSL)

## Safety

Use a debug build with test data. The plugin installs your debug build, taps
through the app and kills its process.

## Roadmap

- [x] Process death
- [ ] Network loss
- [ ] Large font sizes
- [ ] Revoked permissions
- [ ] Doze mode

## Contributing

Issues and pull requests are welcome. To try local changes:

```
claude --plugin-dir ./chaos-crew
```

## License

MIT
