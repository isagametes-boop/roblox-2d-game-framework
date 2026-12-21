# roblox-2d-game-framework

A modular Luau framework for single-lane 2D battles in Roblox. The included **Ember Pass** example runs a two-stage campaign with a stationary hero, approaching enemies and a boss that attacks faster at half health. It draws its own pixel art with Roblox GUI objects. No uploaded assets or runtime packages are required.

## Installation

1. Install Roblox Studio and the [Rojo CLI](https://rojo.space/docs/v7/getting-started/installation/).
2. From the repository root, run `rojo build default.project.json -o EmberPass.rbxlx`.
3. Open the resulting place in Studio. Use **Play** (F5) to start a client. If you already have the built place, start here.
4. Nova targets the closest enemy automatically. Click or tap **Burst** to damage every enemy, then wait four seconds to recharge. Save a burst for the boss. **Play Again** resets the campaign and rolls a new rarity.

For live editing, run `rojo serve` and connect the Rojo Studio plugin in a fresh place. To reuse only the library, map `src` to a folder named `Game2D` under ReplicatedStorage in your own project. The demo also needs `examples/Config.luau` as the ModuleScript `ReplicatedStorage.ArenaConfig` and `examples/Arena.client.luau` as a LocalScript in StarterPlayerScripts.

## Start a battle

This example uses the supplied configuration. Run it in a separate script when experimenting. It simulates a battle without a renderer.

```luau
local storage = game:GetService("ReplicatedStorage")
local modules = storage:WaitForChild("Game2D")
local Battle = require(modules:WaitForChild("Battle"))
local Rarity = require(modules:WaitForChild("Rarity"))
local config = require(storage:WaitForChild("ArenaConfig"))

local tier = Rarity.roll(config.tiers, 0.75) -- Rare
local battle = Battle.new(config.hero, tier, config.stages)
for frame = 1, 60 * 90 do
    battle:burst() -- returns false during recharge
    battle:step(1 / 60)
    if battle.status ~= "playing" then break end
end
print(battle.status, battle.hero.hp)
```

For real-time play, pass elapsed seconds into `battle:step(dt)` once per frame. The simulation runs at 60 ticks per second and processes at most 0.25 seconds per call. Read `hero`, `enemies`, `progress.stage`, `progress.wave`, `recharge` and `status` to draw the scene. Status is `playing`, `won` or `lost`. A burst applies damage immediately. The next tick removes defeated enemies and resolves wave transitions.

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

Run `luau tests/run.luau` with the [Luau CLI](https://github.com/luau-lang/luau/releases) from the repository root. Eight tests cover weighted selection, actor isolation, combat, boss behavior, animation timing and offsets, progression, victory and defeat. Active runs exercise all three tiers at simulated 30 and 120 FPS.

The initial local checks used Luau 0.751 and Rojo 7.8.1. All Luau files compiled, the CLI suite passed and the place built. These checks do not execute Roblox services.

**Untested in Studio** — run these checks before release.

- Play through both stages and check the boss label, HP bars, hit flashes, victory, defeat and restart.
- Try mouse and touch input at desktop and phone sizes. Check for clipping and readable labels.
- Test the optional ImageLabel adapter with a permitted asset. Check cell boundaries and playback speed.
- Check live sync if using the Rojo plugin. Device performance and long sessions have not been measured.

The demo keeps all state on each client. It provides no multiplayer synchronization, persistent inventory or trusted rewards. For competitive play or saved rewards, run the simulation and rarity selection on the server, validate player requests there and replicate display state to clients.

## License

[MIT](LICENSE).
