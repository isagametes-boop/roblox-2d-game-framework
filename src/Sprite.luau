--!strict
-- Zero-based row-major atlas cells. A clip can also drive procedural art.
local Sprite = {}
Sprite.__index = Sprite
type Clip = { frames: {number}, fps: number, loop: boolean? }
type State = { clip: Clip, elapsed: number, finished: boolean }
export type Player = typeof(setmetatable({} :: State, Sprite))

function Sprite.new(clip: Clip): Player
    assert(#clip.frames > 0 and clip.fps > 0)
    for _, cell in clip.frames do
        assert(cell >= 0 and cell % 1 == 0)
    end
    return setmetatable({clip = clip, elapsed = 0, finished = false}, Sprite)
end

function Sprite.step(self: Player, dt: number): number
    assert(dt >= 0)
    local clip = self.clip
    self.elapsed += dt
    local index = math.floor(self.elapsed * clip.fps)
    if clip.loop ~= false then
        index %= #clip.frames
    elseif index >= #clip.frames then
        self.finished = true
        index = #clip.frames - 1
    end
    return clip.frames[index + 1]
end

function Sprite.offset(cell: number, columns: number, width: number, height: number): (number, number)
    assert(columns >= 1 and columns % 1 == 0 and width > 0 and height > 0)
    return cell % columns * width, math.floor(cell / columns) * height
end

return Sprite
