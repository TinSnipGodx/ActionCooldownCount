# ActionCooldownCount

Shows a countdown number on your action bar buttons — time until that spell/item is ready again — to 1 decimal place once it's under a minute (e.g. `5.3`, `1.5`), and `Xm`/`Xh` above that.

## Why not just use OmniCC?

OmniCC overrides the shared global `CooldownFrame_SetTimer`, so it adds its number to *every* cooldown swipe in the game — including ones other addons create for their own purposes, like VanillaAuraDurations' target debuff swipes. That causes two overlapping numbers on the same icon. This addon instead only hooks `ActionButton_UpdateCooldown()`, the function vanilla's actual action bar code calls, so it's scoped strictly to action bar buttons and won't conflict with anything else.

## Install

Copy the `ActionCooldownCount` folder into `World of Warcraft\Interface\AddOns\`, so you end up with `Interface\AddOns\ActionCooldownCount\ActionCooldownCount.toc`. No dependencies, no SavedVariables.

## Commands

- `/acc size <value>` — font size (default 16)
- `/acc min <value>` — minimum cooldown duration (in seconds) that gets a number at all (default 1.6, set just above the ~1.5s global cooldown so it doesn't flash on every single cast)

## Known limitations

Covers Blizzard's stock action bars, and the many old action-bar-replacement addons from that era that are visual skins built on top of Blizzard's own `ActionButton.lua` functions (the common case back then). A fully custom action bar addon that reimplements its own cooldown logic from scratch wouldn't be covered — if your bars are like that and this doesn't show up, let me know what addon you're using for bars and it can be adapted.
