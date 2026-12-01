---
title: "Planeswalker Party Index"
description: In which 18,000 games of Magic are played by robots, every Commander
  precon gets a score, and Christian decides which one to buy.
date: 2026-12-01T12:00:00-05:00
draft: true
tags: ["mtg", "commander", "forge", "benchmarking"]
---

Over Thanksgiving, I started thinking about which new Magic: The Gathering
Commander precons I might want to get. There's a group of us playing at the
upcoming chocolate factory offsite. As an engineer, I wanted data to support my
decision, so I had a thought: what if I played every deck against a common
opponent, and used the win percentage as a guide?

## The setup

I picked [Planeswalker Party][pwp] (Commodore Guff, from Commander Masters) as
the common opponent, because it gets mad respect in various forums for being a
huge PITA to play against.

Nobody has time to play thousands of games of Commander by hand, so the games
are played by [Forge][forge], the open source MtG rules engine, on both sides of
the table. Forge's "AI" is bad at some things, like combos and control, but I
figure that makes it a decent approximation of a casual player.

I gave Claude the task of building the benchmarking framework:
[mtg-deck-bench][bench]. It embeds Forge, plays a target deck against a list of
opponents over and over with play and draw balanced exactly, and writes up a
report with confidence intervals. It also ships every Commander precon from
2011 onward, pulled from [MTGJSON][mtgjson], so "every deck" is one command:

```console
$ mise run mtgbench -- run -f commander --no-legality-check \
    -T precons/commander/cmm-planeswalker-party.txt \
    $(printf -- '-O %s ' precons/commander/*.txt) --target-ci 0.1
```

That's Planeswalker Party against all 178 precons, including itself. Each
matchup gets 100 games, plus up to 18 more when the result is too close to
call. I allocated 48 Xeon cores on my home server to it: 18,016 games of Magic
in a few hours. It also heated the garage!

**TODO:** wall-clock time, and a photo of the server if there is one.

## The index

Every deck gets one number:

> The **Planeswalker Party Index** is the percentage of finished one-on-one
> games a deck wins against Planeswalker Party, with Forge playing both sides.

Higher is better for the deck being rated. Planeswalker Party itself sits at
about 50: in the mirror match, the copy being rated won 49 of 104 finished
games, or 47, which is as close to a coin flip as that many games can show. So
50 is the line that matters. A deck above it beats Planeswalker Party more
often than Planeswalker Party beats itself.

## The results

The five highest-scoring precons:

1. **Calling All Angels** (Giada, Font of Hope; Foundations Commander): 76
2. **Angels: They're Just Like Us but Cooler and with Wings** (Gisela, the
   Broken Blade; Secret Lair): 74
3. **Urza's Iron Alliance** (Urza, Chief Artificer; The Brothers' War): 72
4. **Reign of Dragons** (Lathliss, Dragon Queen; Foundations Commander): 68
5. **Multiverse Reforged** (Jace, Multiverse Architect): 66

And the five lowest:

1. **Political Puppets** (Zedruu the Greathearted; Commander 2011): 2
2. **Evasive Maneuvers** (Derevi, Empyrial Tactician; Commander 2013): 6
3. **Built From Scratch** (Daretti, Scrap Savant; Commander 2014): 6
4. **Maestros Massacre** (Anhelo, the Painter; Streets of New Capenna): 7
5. **Power Hungry** (Prossh, Skyraider of Kher; Commander 2013): 7

The overall winner was [Calling All Angels][angels], from this fall's
Foundations Commander release, and two of the top four are angel decks.

The [full report](/mtg-bench/) has every matchup. It's written from
Planeswalker Party's side of the table, so its numbers are the inverse of the
index: where the report shows Planeswalker Party winning 24% against Calling
All Angels, Calling All Angels scores 76. Its headline "Score 64.4" is
Planeswalker Party's own average across all 178 matchups.

**TODO:** which deck(s) I'm actually getting, and how it went at the offsite.

## Caveats

I acknowledge this data is not perfect:

- **It measures Forge's AI, not people.** Both sides are played by Forge, so
  the index really measures how well Forge pilots each deck. Decks that win
  through combos or careful control are probably underrated. Forge even flags
  cards it knows it plays poorly, and Planeswalker Party has a few of them
  (Gideon Jura and The Chain Veil among them).
- **These are one-on-one games**, not four-player pods. Commander is a
  multiplayer format, and a deck that beats one opponent can still lose a pod
  where everyone gangs up on it. mtg-deck-bench has a pod mode for that, but
  this run didn't use it.
- **Some games didn't finish.** About 7% of games (1,255) hit the 20-round or
  10-minute limit and don't count toward the index.
- **Each score is only good to about ±10.** With about 100 games per deck, a 68
  and a 66 are effectively tied, so treat neighboring ranks as ties. Runs also
  use every core, so a second run won't produce the same games, or exactly the
  same scores.

Still, it's nice to see that the decks considered "bad" scored low, and the
decks considered "good" scored high.

[pwp]: https://magic.wizards.com/en/news/announcements/commander-masters-commander-decklists
[angels]: https://magic.wizards.com/en/news/announcements/foundations-commander-decklists
[forge]: https://github.com/Card-Forge/forge
[bench]: https://github.com/cfunkhouser/mtg-deck-bench
[mtgjson]: https://mtgjson.com/
