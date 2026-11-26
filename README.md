# DibsUI-Stacked

A plugin for [DibsUI](https://github.com/DibsCodes/DibsUI-forever) on World of Warcraft: Forever. It puts the player and target bars on the same side of the orb, one above the other, instead of the player on the left and the target on the right.

By Machine.

## What it does

- **Both on the left** or **Both on the right** of the orb.
- **Target on top** or **Player on top**. The top frame sits where DibsUI's bars always do, on the orb's top half. The bottom one is turned upside down onto the orb's bottom half, its art flipped so the curved end still wraps the ring, with its name, level and buffs or debuffs under it.
- On the right, the player bar's texts, rest and PvP icons, and the auras attached to it move over to match.
- **Player left, target right** brings back DibsUI's usual layout without turning the addon off.

DibsUI does the drawing, so themes, opacity, widths, heal prediction and everything else in DibsUI keep working. Each profile has its own arrangement. Changing it takes a UI reload, which the settings page offers.

## Settings

The **Stacked Bars** tab in the DibsUI settings window. Type `/dui stacked` to open it, or open the window with `/dui` or the minimap button.

## Dependencies

- **[DibsUI](https://github.com/DibsCodes/DibsUI-forever)** 0.3.12 or newer (required). DibsUI lists this addon as an optional dependency so that it loads first and can tell DibsUI the arrangement before the bars are built.
- **[DibsUI-Options](https://github.com/DibsCodes/dibsui-options)** (required): the settings window and profiles.

## Install

Copy the `DibsUI-Stacked`, `DibsUI` and `DibsUI-Options` folders into `World of Warcraft/_forever_/Interface/AddOns/`.

## How it talks to DibsUI

DibsUI has an arrangement hook (version 1, documented in DibsUI's `Position.lua`):

```lua
DibsUI_Hooks = DibsUI_Hooks or {}
DibsUI_Hooks.GetArrangement = function() return barSides, stackOrder end
-- barSides: "split", "left" or "right"; stackOrder: "targetTop" or "playerTop"
```

DibsUI asks once while it loads, then sets `DibsUI_Hooks.version` and `DibsUI_Hooks.applied`. This addon sets the hook from its settings and compares `applied` with them to know when a reload is needed.

## License

MIT
