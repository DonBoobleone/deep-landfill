# Deep Landfill

Vanilla **landfill** can no longer fill deep water. Craft **deep-landfill** for the deep stuff: refined-concrete surface, walking bonus included in the price. Still works on shallow water, if you enjoy paying extra.

## Recipe

Default (`landfill-cost-multiplier = 4`):

100 landfill + 20 refined concrete + 8 steel plate + 24 iron stick = 1 tile.

Rocket capacity: 50 (20 kg per tile, matching foundation).

## Settings

- **Deep landfill cost multiplier** (`landfill-cost-multiplier`, startup, integer `1`–`10`, default `4`): scales every ingredient proportionally. At `1`, the recipe is 25 landfill + 5 refined concrete + 2 steel plate + 6 iron stick; at `4` it is the default cost; at `10` it is 250 landfill + 50 refined concrete + 20 steel plate + 60 iron stick.

## Compatibility

- **Base 2.1**
- **Space Age:** wetlands stay cheap. The deep lake does not.
- **Alien Biomes / Space Exploration:** if the tile name has "deep" in it, it wants the expensive one.
- **Cargo Ships:** recommended. Paving the whole ocean is less tempting when you have actual boats.

Conflicts with Landfill Restriction (and the Smelly Factory fork).

## Credits

Based on [Landfill Restriction](https://mods.factorio.com/mod/LandfillRestriction) and the [Smelly Factory fork](https://mods.factorio.com/mod/LandfillRestriction-smellyfactory-fork). Their logic is in here, without the hard lock: deep water is expensive, not forbidden.
