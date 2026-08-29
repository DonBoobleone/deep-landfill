-- Restrict vanilla landfill to non-deep water; let deep-landfill cover shallow + deep.
-- Runs in data-final-fixes so Space Age wetlands, gleba-deep-lake, Alien Biomes, and SE tiles exist.
--
-- Algorithm:
-- 1. Start from landfill.place_as_tile.tile_condition (copy). Space Age already appended
--    wetland-* and gleba-deep-lake during its data-stage base-data-updates.
-- 2. Also consider every tile whose default_cover_tile is still "landfill".
-- 3. Split by whether the tile name contains "deep".
-- 4. landfill.tile_condition = non-deep names (keeps wetlands, drops deepwater / gleba-deep-lake).
-- 5. deep-landfill.tile_condition = non-deep + deep (everything considered).
-- 6. For tiles whose name contains "deep" AND default_cover_tile == "landfill", retarget
--    default_cover_tile to "deep-landfill". Do not invent default_cover on tiles that never had it.
-- 7. Keep place_as_tile.condition = {layers={ground_tile=true}} on both items.

local landfill_item = data.raw.item.landfill
local deep_item = data.raw.item["deep-landfill"]

if not landfill_item or not landfill_item.place_as_tile then
  return
end
if not deep_item or not deep_item.place_as_tile then
  return
end

local seen = {}
local considered = {}

local function consider(name)
  if type(name) == "string" and name ~= "" and not seen[name] then
    seen[name] = true
    table.insert(considered, name)
  end
end

-- 1. Existing landfill tile_condition (includes SA wetlands / gleba-deep-lake if present).
local original = landfill_item.place_as_tile.tile_condition
if original then
  for _, name in ipairs(original) do
    consider(name)
  end
end

-- 2. Every tile that still uses landfill as default cover (Alien Biomes / SE extras).
for name, tile in pairs(data.raw.tile) do
  if tile.default_cover_tile == "landfill" then
    consider(name)
  end
end

-- 3. Split by "deep" substring (plain find, so gleba-deep-lake counts).
local shallow = {}
local deep_names = {}
for _, name in ipairs(considered) do
  if string.find(name, "deep", 1, true) then
    table.insert(deep_names, name)
  else
    table.insert(shallow, name)
  end
end

-- 7. Do not break the collision mask that blocks placing on ground tiles.
local ground_condition = landfill_item.place_as_tile.condition or {layers = {ground_tile = true}}
local condition_size = landfill_item.place_as_tile.condition_size or 1

-- 4. Landfill: non-deep only. If it had no tile_condition yet, set it now.
landfill_item.place_as_tile.condition = ground_condition
landfill_item.place_as_tile.condition_size = condition_size
if original or #shallow > 0 then
  landfill_item.place_as_tile.tile_condition = shallow
end

-- 5. Deep-landfill: shallow + deep.
local all = {}
for _, name in ipairs(shallow) do
  table.insert(all, name)
end
for _, name in ipairs(deep_names) do
  table.insert(all, name)
end
deep_item.place_as_tile.result = "deep-landfill"
deep_item.place_as_tile.condition = ground_condition
deep_item.place_as_tile.condition_size = condition_size
deep_item.place_as_tile.tile_condition = all

-- 6. Retarget default cover on deep tiles that already used landfill. Never invent it.
for _, name in ipairs(deep_names) do
  local tile = data.raw.tile[name]
  if tile and tile.default_cover_tile == "landfill" then
    tile.default_cover_tile = "deep-landfill"
  end
end
