# Waylaid Crate Cost

WoW Forever addon that adds the cheapest way to fill a **Waylaid Crate** to its tooltip, using [Auctionator](https://www.curseforge.com/wow/addons/auctionator) prices.

It reads the fill options listed in the crate's tooltip (e.g. "20 Copper Ore or 20 Tin Ore"), prices each as quantity × the cheaper of the item's AH price and the merchant price Auctionator has seen, and shows the cheapest option and its total. If the crate is partly filled and the tooltip shows how much is in it, only the remainder is priced. Hold **Shift** to list every option sorted by cost.

## Commands

- `/wcc all`: always list every option (not only while Shift is held)
- `/wcc dump`: print the last crate tooltip's raw lines and what was parsed from them
- `/wcc debug`: toggle debug output

If a crate shows "Couldn't read fill options", run `/wcc dump` while or after hovering it; the parser in `Crate.lua` accepts several layouts and may need adjusting to match the real tooltip text.

## Development

Mirror the addon into the game's AddOns folder and keep it synced while you edit:

```bash
powershell -ExecutionPolicy Bypass -File scripts/watch.ps1
```

Pass `-AddOnsPath "<path>\Interface\AddOns"` to target a different install. It deploys to `AddOns\WaylaidCrateCost`, skipping `scripts/` and dot-files.
