# AgentPetBreak

[简体中文](README.md)

A working first version of the Layue Didi 40-minute break reminder. It is a separate macOS menu bar app: it does not modify Codex and does not pause any running Codex task.

## First-version behavior

- Triggers every 40 minutes by default.
- Runs in from the bottom of the current display, jumps, raises a paw, and shows a break prompt.
- Offers “Take a 5-minute break,” “Snooze 5 minutes,” “Quiet for today,” and close actions.
- Leaves automatically after 17.5 seconds with no interaction.
- The moving pet is click-through; only the visible reminder card accepts clicks.
- A reminder that became stale during a long sleep is skipped instead of firing repeatedly after wake.

The app requests no Accessibility, Screen Recording, or Input Monitoring permission. It does not move the pointer, inspect other applications, or simulate input.

## Build and run

Requires macOS 13 or later and Xcode Command Line Tools:

```bash
cd apps/AgentPetBreak
swift test
./script/build_and_run.sh --verify
```

The staged application is written to:

```text
apps/AgentPetBreak/dist/AgentPetBreak.app
```

After launch, use the paw icon in the menu bar. Choose “现在演示一次” to run the scene immediately. The menu also provides 20-, 40-, and 60-minute intervals, pause, and quiet-for-today actions.

## Current limitations

- The first version bundles the Layue Didi sprite sheet; it does not yet include a graphical pet picker.
- Launch at login is not configured automatically.
- Pause it from the menu bar before meetings or full-screen presentations.
- The build script stages an unsigned, unnotarized local app for development and personal testing. Public binary distribution requires Developer ID signing and notarization.

The generated Layue Didi art uses the CC BY-NC 4.0 license described at the repository root.
