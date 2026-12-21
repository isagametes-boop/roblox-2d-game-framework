# roblox-2d-game-framework

A modular Luau framework for single-lane 2D battles in Roblox. **Ember Pass** is a playable three-stage campaign with seven waves, two bosses and a choice of upgrades after each of the first two stages. The demo uses original procedural pixel art and requires no uploaded assets or runtime packages.

![Hero selection in Roblox Studio](Heroes.jpg)

## Thai Festival • เทศกาลเสน่ห์ไทย

![Thai Festival game selection in Roblox Studio](Festival.jpg)

Build the standalone Thai-language **Soft Power Thailand** game with `rojo build festival.project.json -o ThaiFestival.rbxlx`. Open that file in Roblox Studio and press **Play**. It is a separate mini-game collection with its own rules and UI. The default project still builds Ember Pass.

- **ครัวไทย / Thai kitchen** — pick three ingredients for each order. Each round with no mistakes earns a star. These are simplified ingredient puzzles, not full recipes.
- **มวยไทย / Muay Thai** — time six pad strikes as the marker crosses the green zone. Two successful strikes earn a star.
- **ระนาดเอก / Ranat ek** — repeat a growing three- to five-note sequence. Use the visual cues or the replay button. The pitches use a built-in Roblox sound as a placeholder, not a recording of a traditional instrument.

Earn at least one star in each booth to unlock the celebration. Only the best result per booth counts. Scores reset on a fresh session or when starting a new festival. Run `luau tests/festival.luau` for scoring, shuffled orders, timing, memory, retries and completion checks. Desktop Studio playtests covered all three booths. Mobile devices and audio fidelity remain untested.

## Installation

1. Install Roblox Studio and the [Rojo CLI](https://rojo.space/docs/v7/getting-started/installation/).
2. From the repository root, run `rojo build default.project.json -o EmberPass.rbxlx`.
3. Open the resulting place in Studio. Use **Play** (F5) to start a client. If you already have the built place, start here.
4. Choose a hero. Basic attacks automatically target the nearest enemy. Click the hero skill to hit all enemies and **Guard** when a meteor warning appears. Guard blocks damage for 1.5 seconds and recharges in five seconds.

| Hero | Base HP | Skill | Recharge |
| --- | ---: | --- | ---: |
| Nova | 105 | Pulse hits for twice her power | 4 s |
| Flint | 145 | Forge hits for 1.25× power and restores up to 10 HP | 4 s |
| Lyra | 84 | Flare hits for 2.5× power | 3 s |

Clear Dusk Pass, Ember Peak and Polar Rift. At camp, choose attack power, armor or healing with a permanent max HP increase for this run. Cinder and Eclipse charge a meteor for 1.2 seconds and speed up their basic attacks at half health. The pause menu and results screen let you switch heroes or replay the same rarity. Best time resets when the client closes.

![Cinder charging a meteor in Roblox Studio](Meteor.jpg)

For live editing, run `rojo serve` and connect the Rojo Studio plugin in a fresh place. To reuse only the library, map `src` to a folder named `Game2D` under ReplicatedStorage in your own project. The demo also needs `examples/Config.luau` as the ModuleScript `ReplicatedStorage.ArenaConfig` `examples/Menu.luau` as `ReplicatedStorage.ArenaMenu`, and `examples/Arena.client.luau` as a LocalScript in StarterPlayerScripts.

## Start a battle

This example uses the supplied configuration. Run it in a separate script when experimenting. It simulates a battle without a renderer.

```luau
local storage = game:GetService("ReplicatedStorage")
local modules = storage:WaitForChild("Game2D")
local Battle = require(modules:WaitForChild("Battle"))
local Rarity = require(modules:WaitForChild("Rarity"))
local config = require(storage:WaitForChild("ArenaConfig"))

local tier = Rarity.roll(config.tiers, 0.75) -- Rare
local battle = Battle.new(config.hero, tier, config.stages, {intermissions = true})
for frame = 1, 60 * 90 do
    if battle.status == "camp" then
        battle:choose(battle.progress.stage == 2 and "power" or "heal")
    end
    for _, enemy in battle.enemies do
        if enemy.windup > 0 then battle:guard() end
    end
    battle:burst() -- returns false during recharge
    battle:step(1 / 60)
    if battle.status == "won" or battle.status == "lost" then break end
end
print(battle.status, battle.hero.hp)
```

For real-time play, pass elapsed seconds into `battle:step(dt)` once per frame. The simulation runs at 60 ticks per second and processes at most 0.25 seconds per call. Read `hero`, `enemies`, `progress.stage`, `progress.wave`, `recharge` and `status` to draw the scene. Status is `playing`, `camp`, `won` or `lost`. A burst applies damage immediately. The next tick removes defeated enemies and resolves wave transitions.

With no fourth argument, battles advance automatically. Set `intermissions = true` to freeze simulation at stage boundaries until `battle:choose("power")`, `battle:choose("armor")` or `battle:choose("heal")` succeeds. To pause manually, stop calling step and block input. Read `battle.stats` for seconds, kills, damage, taken, bursts and guards. An optional synchronous `onHit(source, target, damage)` function in the fourth argument receives actual damage after armor and shield checks. Avoid yielding or mutating the battle inside the callback.

## Customize the game

Edit [the configuration](examples/Config.luau) for the demo. Treat definitions as immutable and create a fresh battle for each run.

| Module | Responsibility |
| --- | --- |
| Character | `new(def, team, x, multiplier?)` creates independent actor state. `tick(actor, dt)` updates cooldowns and hit flashes. |
| Rarity | `roll(tiers, sample)` selects a tier by relative positive weights. Supply a sample in [0, 1). A tier scales initial health and attack power. |
| Combat | `attack(source, target)` checks teams, life, range and cooldown. `damage(target, amount)` applies armor with a minimum hit of one. Both return HP removed. |
| Enemy | `new(def, x)` and `step(actor, hero, dt)` handle pursuit, attacks and the one-time boss phase change. |
| Waves | `new(stages)` starts at stage 1, wave 1. `current()` and `advance()` return a wave or nil after completion. |
| Battle | Connects the combat rules, skill, spawning and campaign progression. |
| Sprite and Atlas | Advance animation clips and apply sprite-sheet cells to ImageLabels. |

Each actor definition needs a name, positive health, power and attack interval in seconds, plus nonnegative speed in pixels per second and reach in pixels. Optionally add integer armor and `boss = true`. Each stage contains a name and a nonempty list of waves. Each wave lists one or more enemy definitions. For example, append this stage before creating the battle.

```luau
local bat = {
    name = "Bat", health = 35, power = 5,
    speed = 130, reach = 85, interval = 0.8,
}
table.insert(config.stages, {name = "Cavern", waves = {{bat}, {bat, bat}}})
```

The example uses a 960 × 540 canvas. Enemies spawn at x = 710 and then every 120 pixels to the right. Larger waves can enter from offscreen. Enemies with equal reach can overlap. The hero keeps remaining HP across stages.

## Animate a sprite sheet

The demo uses Sprite to animate procedural poses. To use a sheet, put this LocalScript under an ImageLabel with its Image set to an accessible sheet of four 32 × 32 cells in one row.

```luau
local modules = game:GetService("ReplicatedStorage"):WaitForChild("Game2D")
local Sprite = require(modules:WaitForChild("Sprite"))
local applyCell = require(modules:WaitForChild("Atlas"))
local clip = Sprite.new({frames = {0, 1, 2, 3}, fps = 8})
local label = script.Parent
local connection = game:GetService("RunService").PreRender:Connect(function(dt)
    applyCell(label, clip:step(dt), 4, 32, 32)
end)
label.Destroying:Connect(function() connection:Disconnect() end)
```

Cell numbers start at zero and run left to right, then top to bottom. Set `loop = false` to hold the last frame and set `clip.finished` after the clip duration. See [Roblox ImageLabel](https://create.roblox.com/docs/reference/engine/classes/ImageLabel) for the image rectangle properties.

## Tests and limits

Run `luau tests/run.luau` with the [Luau CLI](https://github.com/luau-lang/luau/releases) from the repository root. Thirteen tests cover weighted selection, character isolation, attacks, boss behavior, sprite timing and offsets, wave progression, victory, defeat, guard, all three heroes, camp upgrades and damage accounting. Nova runs at simulated 30 and 120 FPS across all three tiers. Each hero also has a Common-tier completion test at 60 FPS.

Verified with Luau 0.751 and Rojo 7.8.1. Desktop Studio checks included hero selection, attacks, skill and guard buttons, pause and resume, camp choices, meteor warning and a full Flint victory.

**Still untested** — physical touch devices, portrait layout, the optional ImageLabel adapter with a hosted asset, live Rojo plugin sync, long sessions and device performance. Nova and Lyra campaign completions were simulated in Luau, not played through in Studio.

The demo keeps all state on each client. It provides no multiplayer synchronization, persistent inventory or trusted rewards. For competitive play or saved rewards, run the simulation and rarity selection on the server, validate player requests there and replicate display state to clients.

## License

[MIT](LICENSE).
