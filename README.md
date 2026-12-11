# Waylaid Crate Cost

WoW Forever addon that adds the cheapest way to fill a **Waylaid Crate** to its tooltip, using [Auctionator](https://www.curseforge.com/wow/addons/auctionator) prices.

It reads the bundles listed in the crate's tooltip (e.g. "- 20 Soul Dust"), prices each as quantity × the cheaper of the item's AH price and the merchant price Auctionator has seen, and shows the cheapest bundle and its total to fill an empty crate. Hold **Shift** to list every bundle sorted by cost.

Optional extra lines:

- **Per Merchant's Favor**: the cost divided by the crate's Favor reward (5/10/15/20 for Apprentice/Journeyman/Expert/Artisan, doubled for green crates).
- **Crate price / Total**: adds the crate's own AH price to the total and the per-Favor cost. By default this only happens when you hover the crate in the Auction House window, since you already own crates in your bags.

## Commands

- `/wcc`: open a sortable table of every Waylaid Crate with its AH price, cheapest fill price and cost per Merchant's Favor (crate + fill), plus the time of the last Auctionator scan. Click a column header to sort; hover a row for the crate tooltip.
- `/wcc settings`: open options (also the Settings button in the table, or Options → AddOns): list every bundle, show cost per Merchant's Favor, and when to include the crate's AH price (never / only in the Auction House / always)
- `/wcc best`: print the 5 crates with the lowest cost per Merchant's Favor, counting the crate's AH price plus its cheapest bundle (also a button in options). Crates or bundles Auctionator has no price for are skipped.
- `/wcc dump`: print the last crate tooltip's raw lines and what was parsed from them
- `/wcc debug`: toggle debug output

If a crate shows "Couldn't read fill options", run `/wcc dump` while or after hovering it; usually it means a bundle item's name isn't in `Items.lua` and isn't in the client's item cache yet.

## Development

Mirror the addon into the game's AddOns folder and keep it synced while you edit:

```bash
powershell -ExecutionPolicy Bypass -File scripts/watch.ps1
```

Pass `-AddOnsPath "<path>\Interface\AddOns"` to target a different install. It deploys to `AddOns\WaylaidCrateCost`, skipping `scripts/` and dot-files.
