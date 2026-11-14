# Waylaid Crate Cost

WoW Forever addon that adds the cheapest way to fill a **Waylaid Crate** to its tooltip, using [Auctionator](https://www.curseforge.com/wow/addons/auctionator) prices.

It reads the bundles listed in the crate's tooltip (e.g. "- 20 Soul Dust"), prices each as quantity × the cheaper of the item's AH price and the merchant price Auctionator has seen, and shows the cheapest bundle and its total to fill an empty crate. Hold **Shift** to list every bundle sorted by cost.

## Commands

- `/wcc all`: always list every option (not only while Shift is held)
- `/wcc dump`: print the last crate tooltip's raw lines and what was parsed from them
- `/wcc debug`: toggle debug output

If a crate shows "Couldn't read fill options", run `/wcc dump` while or after hovering it; usually it means a bundle item's name isn't in `Items.lua` and isn't in the client's item cache yet.

## Development

Mirror the addon into the game's AddOns folder and keep it synced while you edit:

```bash
powershell -ExecutionPolicy Bypass -File scripts/watch.ps1
```

Pass `-AddOnsPath "<path>\Interface\AddOns"` to target a different install. It deploys to `AddOns\WaylaidCrateCost`, skipping `scripts/` and dot-files.
