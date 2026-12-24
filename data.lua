-- Deep Landfill
-- Copy landfill item + tile as the mechanical base, then overlay refined-concrete look/feel.

local landfill_item = data.raw.item.landfill
local landfill_tile = data.raw.tile.landfill
local refined_tile = data.raw.tile["refined-concrete"]
local refined_item = data.raw.item["refined-concrete"]

if not landfill_item or not landfill_tile then
  error("deep-landfill: vanilla landfill item/tile is missing")
end

-- Own subgroup so the item sits in Factoriopedia / inventory under "landfill", not "terrain".
local terrain_subgroup = data.raw["item-subgroup"]["terrain"]
if not data.raw["item-subgroup"]["landfill"] then
  data:extend(
  {
    {
      type = "item-subgroup",
      name = "landfill",
      group = terrain_subgroup and terrain_subgroup.group or "logistics",
      order = (terrain_subgroup and terrain_subgroup.order or "d") .. "-b[landfill]"
    }
  })
end

local item = table.deepcopy(landfill_item)
item.name = "deep-landfill"
item.localised_name = nil
item.localised_description = nil
item.icon = nil
item.icons =
{
  {icon = "__base__/graphics/icons/landfill.png", icon_size = 64},
  {icon = "__base__/graphics/icons/refined-concrete.png", icon_size = 64, scale = 0.4, shift = {8, 8}}
}
item.subgroup = "landfill"
item.order = "a[deep-landfill]"
item.weight = 20 * kg -- 50 per rocket (1000 kg / 20 kg)
item.place_as_tile = table.deepcopy(landfill_item.place_as_tile)
item.place_as_tile.result = "deep-landfill"
-- tile_condition is rewritten in data-final-fixes so Space Age / Alien Biomes extras exist.
-- Keep collision condition (blocks placing on ground tiles).
item.place_as_tile.condition = landfill_item.place_as_tile.condition or {layers = {ground_tile = true}}
item.place_as_tile.condition_size = landfill_item.place_as_tile.condition_size or 1
if refined_item and refined_item.random_tint_color then
  item.random_tint_color = refined_item.random_tint_color
end

local tile = table.deepcopy(landfill_tile)
tile.name = "deep-landfill"
tile.localised_name = nil
tile.localised_description = nil
tile.order = "a[artificial]-c[tier-3]-a[deep-landfill]"
tile.subgroup = refined_tile and refined_tile.subgroup or tile.subgroup
if tile.minable then
  tile.minable.result = "deep-landfill"
else
  tile.minable = {mining_time = 0.5, result = "deep-landfill"}
end
tile.placeable_by = {item = "deep-landfill", count = 1}

-- Sit at refined-concrete height. Not a foundation: covering it with another
-- pavement is redundant with current graphics, and mining that cover would
-- punch a hole through a 100-landfill tile. Flip is_foundation / allows_being_covered
-- back on if the surface art ever stops looking like refined concrete.
tile.is_foundation = false
tile.allows_being_covered = false

if refined_tile then
  if refined_tile.variants then
    tile.variants = table.deepcopy(refined_tile.variants)
  end
  -- Reference, do not deepcopy: vanilla colored concrete keeps these pointing at
  -- the global water_tile_type_names table so later inserts still apply.
  tile.transitions = refined_tile.transitions
  tile.transitions_between_transitions = refined_tile.transitions_between_transitions
  tile.layer = refined_tile.layer
  tile.layer_group = refined_tile.layer_group
  tile.transition_overlay_layer_offset = refined_tile.transition_overlay_layer_offset
  tile.decorative_removal_probability = refined_tile.decorative_removal_probability
  tile.walking_speed_modifier = refined_tile.walking_speed_modifier or 1.5
  tile.vehicle_friction_modifier = refined_tile.vehicle_friction_modifier
  tile.walking_sound = refined_tile.walking_sound
  tile.driving_sound = refined_tile.driving_sound
  tile.build_sound = refined_tile.build_sound or tile.build_sound
  tile.map_color = refined_tile.map_color or {49, 48, 45}
  if refined_tile.scorch_mark_color then
    tile.scorch_mark_color = refined_tile.scorch_mark_color
  end
else
  tile.walking_speed_modifier = 1.5
  tile.vehicle_friction_modifier = 0.8
  tile.map_color = {49, 48, 45}
end

local cost_mult = settings.startup["landfill-cost-multiplier"].value

data:extend(
{
  item,
  tile,
  {
    type = "recipe",
    name = "deep-landfill",
    enabled = false,
    allow_productivity = false,
    energy_required = 5,
    categories = {"crafting"},
    subgroup = item.subgroup,
    order = item.order,
    ingredients =
    {
      {type = "item", name = "landfill", amount = 25 * cost_mult},
      {type = "item", name = "refined-concrete", amount = 5 * cost_mult},
      {type = "item", name = "steel-plate", amount = 2 * cost_mult},
      {type = "item", name = "iron-stick", amount = 6 * cost_mult}
    },
    results = {{type = "item", name = "deep-landfill", amount = 1}}
  },
  {
    type = "technology",
    name = "deep-landfill",
    icons =
    {
      {icon = "__base__/graphics/technology/landfill.png", icon_size = 256},
      {icon = "__base__/graphics/technology/concrete.png", icon_size = 256, scale = 0.4, shift = {48, 48}}
    },
    prerequisites = {"landfill", "concrete"},
    unit =
    {
      count = 100,
      -- ResearchIngredient in 2.1 is still {ItemID, uint16}, matching vanilla landfill/concrete techs.
      ingredients =
      {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1}
      },
      time = 30
    },
    effects =
    {
      {type = "unlock-recipe", recipe = "deep-landfill"}
    },
    order = "b-d-b"
  }
})
