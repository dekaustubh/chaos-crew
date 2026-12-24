---
name: grandma
description: Tests whether an Android screen stays readable and usable at large font sizes, using adb and an emulator. Finds cut-off text, overlapping elements and buttons that can't be reached. Use when asked to grandma test a screen, or to check large text, font scale or text size accessibility.
argument-hint: "[screen name]"
---

# grandma test: Large font sizes

Screen to test: $ARGUMENTS

If no screen is named, ask which one to test.

## Rules

- Use an emulator. Use a physical device only if the user asks for it.
- Use a debug build and made-up test data. Never enter real credentials or
  submit real payments. If the screen needs a login, ask the user to sign in.
- Never run `pm clear` or uninstall the app without asking.
- Read the current font size before changing it. Always restore it at the end,
  even if the test fails or stops early. If it reads `null`, restore it to 1.0.
- Report only problems visible in a screenshot or the screen dump. Do not guess.
- Do not change app code until the user approves the fix.

## Steps

1. Run `adb devices`. If no emulator is running, stop and say so. If there are
   several, pick one and pass `-s SERIAL` to every adb command.
2. Find the applicationId in the Gradle files, including any debug suffix or
   flavor.
3. Install the debug build (usually `./gradlew installDebug`) and open the app.
4. Navigate to the screen and record two things
   - The current font size: `adb shell settings get system font_scale`
   - How the screen looks now. Take a screenshot and read the elements:
       `adb exec-out screencap -p > /tmp/grandma-before.png`
       `bash "${CLAUDE_SKILL_DIR}/../chaos/scripts/dump-ui.sh"`
5. Double the font size: `adb shell settings put system font_scale 2.0` 
and Wait 2 seconds for the screen to redraw.
6. Check if you are still on the same screen and capture again.
7. If the screen scrolls, scroll down about half a screen at a time:
   `adb shell input swipe 500 1500 500 700`
   Adjust the numbers to the emulator's screen size. After each scroll, take a
   new numbered screenshot and read the elements. Stop when a scroll no longer
   changes the elements, or after 10 scrolls.
8. Compare the before and after captures. Look for:
   - Cut-off text: the dump has the full text, but the after screenshot shows
     only part of it or ends in "…". Before reporting it, check:
      - If the dump text also ends in "…" or "...", it is part of the text. Not
        a bug.
      - If it was already cut off in the before screenshot, do not count it as a
        font size bug. List it under "Already cut off at normal size".
   - Overlap: in the screenshot, text or buttons cover each other.
   - Unreachable buttons: a button was there before, but can't be found now,
     even after scrolling.
     Text that wraps onto a new line, or content that moved down but can still
     be scrolled to, is not a bug.
9. Restore the font size recorded in step 4, or 1.0 if it was `null`:
   `adb shell settings put system font_scale ORIGINAL`
   Read it again to confirm it was restored.

## Report

Start with one line: the screen tested, the font size used and how many
problems were found.

For each problem give:

- What is wrong, and which text or button it affects
- Type: cut-off text, overlap or unreachable button
- The screenshot that shows it
- Steps to reproduce, including the font size
- Likely cause with file and line, and a suggested fix

List unreachable buttons first, because they can stop someone from using the
app at all. Common causes are a fixed `height` around text, `maxLines = 1`, text
sizes in `dp` instead of `sp`, and a screen that doesn't scroll.

If nothing is wrong, say so and list what was checked. Confirm that the
original font size was restored.

Then offer to fix the problems, and wait for approval.