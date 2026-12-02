---
title: "Planeswalker Party Index"
description: In which thousands of games of Magic are played, every Commander
  precon gets a score, and Christian ignores the data to pick a deck anyway.
subtitle: Benchmarking Every Commander Precon Deck
date: 2026-12-01T12:00:00-05:00
draft: false
tags: ["mtg", "commander", "forge", "benchmarking"]
---

Over Thanksgiving, I started thinking about which new Magic: The Gathering
Commander precons I might want to get. There's an offsite coming up at my latest
chocolate factory, and a group of us plan to get to know each other better over
a few games. It will be a casual experience, but all of my existing Commander
decks are long in the tooth, and I'd like to not completely embarrass myself.
But, how does one choose? As an engineer, I crave data to support such an
important decision, but empirical data of a deck of cards in a game as
complicated as MtG is hard to come by. In a perfect world, I'd be able to
playtest each possible deck to get a feel for it.

Naturally, I do not have the time or disposable income to play enough games with
each preconstructed Commander deck to generate statistically meaningful data.
But, during a long holiday weekend, I _do_ have enough time and disposable
income to instruct an AI agent to help me simulate it. As luck would have it, I
also already have a [SuperMicro][aviary] [ProxMox][proxmox] server
packed with idle Xeon cores and a ton of free RAM (purchased well before
that became unobtainable; sorry folks, it's just DDR4). All I needed was a plan.

Building an MtG rules engine from scratch was more than my time (or token
budget) allowed, so I did a quick survey of the candidates. There are a number
of upstarts that look promising:

- [phase.rs][phase-rs] implements a rules engine in Rust, but is still early in
  development, and lacks thousands of cards. I'll be keeping an eye on this one,
  though; it's going to be faster than Java, and the UI is beautiful.
- [Argentum Engine][argentum] implements a rules engine in Kotlin. It's quite
  far along, but it also lacks a large number of cards.
- [XMage][xmage] is a Java game engine with client / server play, has been in
  development for over a decade, and seems quite complete. There's a large
  community around it.
- [Forge][forge] is also a Java game engine which has been in development for
  many years, and has the most complete card library of all the projects I
  found.

I landed on [Forge][forge], based on the size of the card library, the amount of
activity on GitHub, and the fact that I've played a few games in this one
previously. Both Forge and XMage are fairly monolithic, so separating the engine
from the rest wasn't the most straightforward, but I didn't need this to be
pretty; I just needed it to work well enough to help me choose a deck. It's
also well known that Forge's AI isn't good with the more complex aspects of the
game (notably control and card combos), but my hope is that this is good enough
to serve as an approximation of a casual player. With that decided, I tasked
Claude with wrapping Forge in a harness for benchmarking MtG decks against one
another.

## The Planeswalker Party Index

While that cooked, I set off to identify the benchmark baseline. I needed an
"ideal" Commander precon deck against which to play all other precons. My
criteria for the baseline opponent were:
1. Must be reasonably challenging to beat
2. Must be new enough that the cards are all still legal
3. Must have a fun name

Scouring a few forums, I landed on [Planeswalker Party][pwp]. Commanded by
[Commodore Guff][guff], this deck was released in 2023 and quickly developed a
reputation for being a PITA to play against out of the box. As for the name: who
doesn't love an alliterative celebration?

My goal was to generate a single numerical value that could quickly indicate how
well a deck might do in the hands of a casual player. To that end, I propose the
**Planeswalker Party Index** (PPI), or the percentage of decided one-on-one
games a deck wins against Planeswalker Party with the same AI (in this initial
case, Forge) playing both sides. A draw counts as half a win.

## Friday Night Magic

With the baseline determined and the pile of [benchmarking code][bench] now
complete, I carved out a 48-core VM on ProxMox and let 'er rip:

```console
$ mise run mtgbench -- run -f commander --no-legality-check \
    -T precons/commander/cmm-planeswalker-party.txt \
    $(printf -- '-O %s ' precons/commander/*.txt) --target-ci 0.1
```

While the benchmark was heating my garage, I kept an eye on it with the
`mtgbench top` display. This provides an interactive, sortable, live view of how
all of the matches were going. If you can't play Magic this weekend, might I
recommend watching thousands of them?

```
mtgbench top - 04:03:42   run 20261128-000715-0408   finished
Target: cmm-planeswalker-party   gauntlet, commander, 178 opponents, adaptive ±10.0 pp, cap 118
Games: 18016 of 18016 planned so far (100.0%)   0.0/min
Overall: win 64.2% [63.4–64.9]   timeouts 7.0%   errors 0.0%   score 64.4 ± 0.7
Matchups: 0 playing, 0 queued, 178 done, 0 capped

   # OPPONENT                                  GAMES   PLAN        W-L-D  WIN%▼         95% CI  TIMEOUT  ERR  ROUNDS    STATE
  65 cmd-political-puppets                       100    100       84-2-0   97.7    [91.9–99.4]       14    0    13.0     done
  16 c13-evasive-maneuvers                       100    100       82-5-0   94.3    [87.2–97.5]       13    0    12.4     done
  20 c14-built-from-scratch                      100    100       89-6-0   93.7    [86.9–97.1]        5    0    13.2     done
  19 c13-power-hungry                            100    100       89-7-0   92.7    [85.7–96.4]        4    0    12.8     done
 125 ncc-maestros-massacre                       100    100       89-7-0   92.7    [85.7–96.4]        4    0    12.6     done
  64 cmd-mirror-mastery                          100    100       88-7-0   92.6    [85.6–96.4]        5    0    12.9     done
  61 cmd-counterpunch                            100    100       87-8-0   91.6    [84.3–95.7]        5    0    13.3     done
  11 blc-peace-offering                          100    100       85-8-0   91.4    [83.9–95.6]        7    0    13.2     done
  27 c15-seize-control                           100    100       84-9-0   90.3    [82.6–94.8]        7    0    12.5     done
  47 c20-arcane-maelstrom                        100    100      86-11-0   88.7    [80.8–93.5]        3    0    12.2     done
  25 c15-call-the-spirits                        100    100      83-11-0   88.3    [80.2–93.3]        6    0    12.8     done
  35 c17-arcane-wizardry                         100    100      83-11-0   88.3    [80.2–93.3]        6    0    13.2     done
  24 c14-sworn-to-darkness                       100    100      86-13-0   86.9    [78.8–92.2]        1    0    12.6     done
  17 c13-mind-seize                              100    100      85-13-0   86.7    [78.6–92.1]        2    0    12.4     done
 100 ltc-elven-council                           100    100      76-12-0   86.4    [77.7–92.0]       12    0    13.4     done
  34 c16-stalwart-unity                          100    100      81-13-0   86.2    [77.8–91.7]        6    0    12.7     done
rows 1-16 of 178   Sort: g games  w win%  r rounds  n name  o order  (again or R: reverse)   Scroll: j/k ↑/↓ PgUp/PgDn   q quit
```

The code is structured to test a target deck against any number of opponent
decks. From launch, a gauntlet of games is played one-on-one between the target
and each opponent, and statistics are gathered for each game. Games can be
_decided_ if there is a clear outcome (win, loss, or draw), can _time out_ if
they hit the round limit (20 rounds) or last longer than the time limit (in our
case, 10 minutes for each simulated game), or can end up in some other _error_
state if Forge or the harness hits an exception. Benchmarking also targets a
maximum width for each matchup's 95% _confidence interval_, instead of simply a
fixed number of games. The command above starts with the default 100 games
between the target and each opponent, then adds games, up to 118, to any matchup
whose interval is still wider than ±10 points, which mostly happens when too
many games went undecided. Consequently, the 17,800 minimum games (178 matchups
of 100 games each) turned into 18,016 actual simulated games. The full
benchmark run started just after 5PM local time, and ran for 6h17m.

You may also notice that the full run disables legality checks. This was done
because some of the older precon decks include cards which have since been
banned for various reasons, but I still wanted to represent every Commander
precon produced by Wizards.

## The Results

Before discussing the results, some serious expectation management. This data is
far from perfect. The simulations involve randomness, and matchups are not
repeatable. Also, to reiterate, this is actually a measure of how well the Forge
AI would play a deck, and only measures the performance of each deck in a
one-on-one play scenario. Additionally, each score is only good to about ±10.
With about 100 games per deck, a 68 and a 66 are effectively tied, so treat
neighboring ranks as ties. Runs also use every core, so a second run won't
produce the same games, or exactly the same scores. In the future, I'll evaluate
specific decks with far more games to get higher confidence in the results.

That said, after everything was done, I was excited to see that decks generally
considered "bad" did poorly, while decks generally considered "good" did well.
That's all it took to convince me to be willing to use these numbers to guide my
next deck selection. If you remain unconvinced, then you are wiser than I am.

Interpreting the PPI of a deck is easy: a higher number is better for the deck
being rated, with the maximum possible score being 100. Planeswalker Party
itself sits at just about 50. In the mirror match, the copy being rated won 49
of 104 finished games, which is as close to a coin flip as that many games can
show. A deck scoring above 50 beats Planeswalker Party more often than
Planeswalker Party beats itself.

### The Winner's Circle

The ~~five~~ six highest-PPI precons, in order, with a tie for fifth:

- **Calling All Angels** (Giada, Font of Hope; Foundations Commander): 76
- **Angels: They're Just Like Us but Cooler and with Wings** (Gisela, the Broken
   Blade; Secret Lair): 74
- **Urza's Iron Alliance** (Urza, Chief Artificer; The Brothers' War): 72
- **Reign of Dragons** (Lathliss, Dragon Queen; Foundations Commander): 68
- **Lorehold Spirit** (Quintorius, History Chaser; Secrets of Strixhaven): 66
- **Multiverse Reforged** (Jace, Multiverse Architect; Reality Fracture): 66


### Point and Laugh

The five lowest-PPI precons, in order of humiliation:

- **Power Hungry** (Prossh, Skyraider of Kher; Commander 2013): 7
- **Maestros Massacre** (Anhelo, the Painter; Streets of New Capenna): 7
- **Built from Scratch** (Daretti, Scrap Savant; Commander 2014): 6
- **Evasive Maneuvers** (Derevi, Empyrial Tactician; Commander 2013): 6
- **Political Puppets** (Zedruu the Greathearted; Commander 2011): 2

I recommend reading the [full report](/mtg-bench/), which includes a bunch of
additional detail about each matchup. Specifically, I find the disparity in win
rates based on who goes first ("play" vs "draw" in the report) fascinating. The
average number of rounds is also interesting, if you're keen on selecting a deck
that wins more quickly. Things like number of mulligans, commander damage wins /
losses (and number of times commander was cast), and statistics on game outcomes
are also included. Somewhat confusingly, the report is written from Planeswalker
Party's side of the table, so its numbers are the complement of the index.
Simply subtract the win percentage from 100 to get the PPI. For example, where
the report shows Planeswalker Party winning 24% against Calling All Angels,
Calling All Angels scores 76. Its headline "Score 64.4" is Planeswalker Party's
own average across all 178 matchups. I'll fix the reporting for any future runs.

So, which deck did I choose? I really wanted to snag Tramplesaurus Rex, which
has a PPI of 65 and an average number of rounds at 10.6. It was doing really
well for the first half of the simulation, as well. However, that deck is
unobtainable to me now that I've spent my disposable income on, you know, all of
this nonsense. I will probably assemble it from singles out of my collection and
from Mana Pool over time, but for the upcoming offsite, I'll be cracking open my
new copy of the [We Are the Borg][borg] deck. Turns out, PPI doesn't cover the
~~rule of cool~~ pure geek joy at the crossover between Star Trek and Magic: The
Gathering, but with a PPI of 56, I'm still hopeful I can assimilate at least one
round.

[argentum]: https://github.com/wingedsheep/argentum-engine
[aviary]: https://www.supermicro.com/en/products/system/2U/6028/SYS-6028U-TR4T_.php
[bench]: https://github.com/cfunkhouser/mtg-deck-bench
[borg]: https://magic.wizards.com/en/news/announcements/star-trek-commander-decklists#WeAretheBorg
[forge]: https://card-forge.github.io/forge/
[guff]: https://gatherer.wizards.com/CMM/en-us/706/commodore-guff
[phase-rs]: https://github.com/phase-rs/phase
[proxmox]: https://www.proxmox.com/en/products/proxmox-virtual-environment/overview
[pwp]: https://magic.wizards.com/en/news/announcements/commander-masters-commander-decklists
[xmage]: https://github.com/magefree/mage