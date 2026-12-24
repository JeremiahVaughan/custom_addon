# Mount and Camera

A small World of Warcraft Retail addon for mount selection and camera zoom. The TOC targets Retail 12.1.7 (interface `120107`).

## Install and bind

1. Put the `MountAndCamera` folder directly in `World of Warcraft/_retail_/Interface/AddOns/`. The TOC should be at `AddOns/MountAndCamera/MountAndCamera.toc`.
2. Run `/reload` and make sure **Mount and Camera** is enabled in the AddOns list.
3. In **Options → Keybindings**, find **Mount and Camera → Mount / Camera** and assign a base key. Hold the modifier until the key is released. Choose a key whose Ctrl, Shift, and Alt combinations are free. An existing binding on a modified chord can take precedence.
4. Use the new binding in place of the old macro. The old macro contains an unconditional dismount command.

## Behavior

| Keys | Camera | Action |
| --- | --- | --- |
| Ctrl | Out if close | Dismount if mounted |
| Shift | Out if close, except on the bear | Grizzly Hills Packmaster if inactive |
| Alt | In if far | Highland Drake if inactive |
| No modifier, unmounted | In if far | Wildseed Cradle |
| No modifier, mounted | No adjustment | Skyward Ascent when Skyriding is available, except on the bear |

Ctrl takes priority over Shift, then Alt. Mount Journal IDs are 2237 (bear), 1563 (drake), and 1397 (cradle). Skyward Ascent uses spell ID 372610. Mounts must be collected. Grounded mount swaps use the normal mount spell and depend on whether WoW allows that cast.

Edit `ZOOM_THRESHOLD`, `ZOOM_IN_STEPS`, and `ZOOM_OUT_STEPS` at the top of `MountAndCamera.lua`, then run `/reload`. A distance at or below the threshold counts as close. The defaults are a threshold of 12, 8 in, and 7 out. Each direction requests one relative zoom step; the same request will not stack if zoom is still moving or if one step does not cross the threshold. An opposite zoom request or manual zoom through the camera zoom functions lets you request that direction again. Tune the threshold and increments for your camera range.

## Retail restrictions

- The keybinding clicks a secure button. Outside combat, its pre-click script selects a short native action using the current mount and modifier state. The secure button executes it on that same input. There is no direct Lua cast or summon, and no event casts anything.
- In combat, the button cannot update its secure action from Lua. Each prepared cast includes `nocombat` so it cannot fire from stale mount state. Camera adjustments and the native Ctrl dismount remain available. Skyward Ascent and mount selection through this binding resume after combat.
- Shift and Alt still apply their camera rules, but mount casts are suppressed while flying, gliding, or falling. Ctrl is the only path to an explicit dismount, including in flight. The Skyward Ascent spell can be used while mounted and has no dismount step.
- Use the native keybinding for this addon. Retail prevents an action-bar macro from using `/click` to run another macro on a secure button.

References: [Blizzard secure button implementation](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_FrameXML/SecureTemplates.lua), [Retail macro restrictions](https://warcraft.wiki.gg/wiki/Patch_11.0.2/API_changes), [native macro conditionals](https://warcraft.wiki.gg/wiki/Macro_conditionals), [Skyward Ascent spell data](https://www.wowhead.com/spell=372610/skyward-ascent).
