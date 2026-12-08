# Client addons

Addons for the 1.12.1 game client. They change only what you see; the server is untouched.

## ForeverTalents

Shows all three talent trees side by side in one window, in place of the stock talent window. Open it with `N`, the
talent button or `/ft`. Click a talent to learn a rank, as in the stock window.

Install: copy `ForeverTalents` into the client's `Interface\AddOns` folder and restart the game (or `/reload`).
Remove: delete that folder to get the stock window back.

The column on the right adds up what your learned talents give, for example Aggression and Coup de Grace together as
`Eviscerate damage +30%`. Effects this server does not have yet are listed separately in grey. The numbers come from
`Bonuses.lua`, which `python -I tools/talents/bonuses.py` writes from `tools/talents/data/rogue-bonuses.json` and the
Forever rank text. Run it again after changing either file.
