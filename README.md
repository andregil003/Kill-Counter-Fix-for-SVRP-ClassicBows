# Kill Counter Fix for [SVRP] ClassicBows (unofficial)

A small, dependency-free Lua mod for **Project Zomboid Build 42.22.2** (singleplayer and multiplayer) that fixes the vanilla `Zombies Killed` stat: projectile kills (arrows / crossbow bolts) are credited to the player who fired, the total survives server restarts, and the character screen updates immediately.

> Unofficial fix. Not made by, endorsed by, or affiliated with SVRP. No files or code from other mods are included.

## Links

- Steam Workshop: https://steamcommunity.com/sharedfiles/filedetails/?id=3849950638
- Workshop ID: `3849950638` · Mod ID: `PuckKillCounter`

## What it does

- Hooks `Events.OnZombieDead` and credits the kill to the actual shooter.
- Melee hits: reads `IsoZombie.lastPlayerHit`.
- Arrow / crossbow hits: reads `shooterOnlineID` from the `HitZombie` client command sent by [SVRP] ClassicBows, so the kill goes to the shooter, never to a nearby player.
- Keeps the authoritative total in player `ModData`; writes it back into the vanilla stat.
- Sends a server-to-client command so the vanilla character screen refreshes instantly, without rejoining.

## Install

### As a Steam subscriber
Subscribe to the Workshop item, enable `PuckKillCounter` in the Mods menu, and fully restart Project Zomboid.

### From this repo (local development)
Copy `Contents/mods/PuckKillCounter` into `C:\Users\andre\Zomboid\Workshop\<YourItem>\Contents\mods\PuckKillCounter` (or into `Zomboid/mods/` for local testing), keep `workshop.txt` and `preview.png` at the item root, then enable the mod in the Mods menu and restart PZ.

### Server config

```ini
Mods=...;PuckKillCounter
WorkshopItems=...;3849950638
```

Safe to add or remove mid-game: the mod creates no items, tiles or map data. A full PZ restart is required after enabling it.

## Compatibility

- Made and tested on Build 42.22.2, singleplayer, co-op host and dedicated servers.
- No hard dependencies, no Java loaders, no assets.
- Optional: [SVRP] ClassicBows for precise arrow attribution. Without it, direct-hit kills still count.

## Credits

- Inspired by [Zombie Kill Counter Fix (B42)](https://steamcommunity.com/sharedfiles/filedetails/?id=3745449186) by Rick Grimes — concept only, no code or assets reused.
- Arrow attribution uses the network command from [SVRP ClassicBows](https://steamcommunity.com/sharedfiles/filedetails/?id=3776949545) — no files or code reused.

## Publish / update

Files live in `Zomboid/Workshop/PuckKillCounter/`. `workshop.txt` already contains `id=3849950638`, so the in-game uploader updates the same item:
**Main menu → Workshop → Create and update items → Puck Kill Counter → Next → Upload to Steam Workshop now!**

## License

MIT — see `LICENSE`.

## Author

Jorge Andre Gil Leonardo — [GitHub profile](https://github.com/andregil003).
