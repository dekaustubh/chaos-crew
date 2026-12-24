---
name: chaos
description: Tests whether an Android screen keeps its state after process death, using adb and an emulator. Use when asked to chaos test an Android screen or check process death or state restoration.
argument-hint: "[screen name]"
---

# Chaos test: process death

Screen to test: $ARGUMENTS

If no screen is named, ask which one to test.

## Rules

- Use an emulator. Use a physical device only if the user asks for it.
- Use a debug build and made-up test data. Never enter real credentials or
  submit real payments. If the screen needs a login, ask the user to sign in.
- Never use `adb shell am force-stop`. It discards the saved state, so it does
  not simulate process death.
- Never run `pm clear` or uninstall the app without asking.
- Do not change app code until the user approves the fix.

## Steps

1. Run `adb devices`. If no emulator is running, stop and say so. If there are
   several, pick one and pass `-s SERIAL` to every adb command.
2. Find the applicationId in the Gradle files, including any debug suffix or
   flavor.
3. Install the debug build (usually `./gradlew installDebug`) and open the app.
4. Navigate to the screen. Read the UI with this script, which prints one short
   line per element with the coordinates to tap:

   ```
   bash "${CLAUDE_SKILL_DIR}/scripts/dump-ui.sh" [SERIAL]
   ```

   Do not print the raw `uiautomator` XML; it is far longer. Tap and type with
   `adb shell input`. `empty` marks a text field with nothing in it.
5. Change everything a user could change: text, selections, tabs, scroll
   position, open dialogs. Then save the screen as BEFORE by adding
   `> /tmp/chaos-before.txt` to the script above, and read that file once.
6. Kill the process and reopen the app:

   ```
   bash "${CLAUDE_SKILL_DIR}/scripts/kill-and-reopen.sh" PACKAGE [SERIAL] [ACTIVITY]
   ```

   A non-zero exit means the test did not happen. Read the message, fix the
   cause and repeat from step 4. Never report a pass from a failed run.
7. Save the screen as AFTER in `/tmp/chaos-after.txt` the same way. Check
   `adb logcat -d -b crash` for a new crash in this app.
8. Run `diff /tmp/chaos-before.txt /tmp/chaos-after.txt`. Ignore changes in
   focus and small shifts in position. If the app reopened on another screen,
   report that as lost navigation state. Read the screen's code to explain each
   remaining difference.

If `dump-ui.sh` fails, read its message. Never treat a failed or empty dump as
a result.

## Report

For each problem give: what was lost, steps to reproduce, likely cause with
file and line, and a suggested fix. Common causes are `remember` instead of
`rememberSaveable`, ViewModel state kept outside `SavedStateHandle`, and data
held in a singleton.

Password fields and expired one-time codes may be cleared on purpose, so list
them separately. If nothing was lost, say so and list what was checked.

Then offer to write a failing test before fixing anything.
