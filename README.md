# Monster Farming

A 3D game group project

## Overview

**Monster Farming** is a first-person, single-player game where the player farms by day and fights monsters by night.

## Design and Concept

In medieval fantasy world, the player is a farmer by day and fights monsters by night. As the game progresses, the player can sell the crops they grow to defend against larger waves of monsters. The world is limited to the player moving around the farm. The game uses a first-person 3D perspective, and the player uses weapons such as swords and magic wands from this perspective.

## Techologies

Godot v4.7
Sky3D Asset Library v2.1.0
Terrain3D Asset Library v1.1.0

Everything is contained within the Godot ecosystem.

## Game Features and Architecture

**Day and Night Cycle:** The game starts during daytime where the player can plant and farm. Afterwards, the player must manually switch to night time. There is a switch on the left side on the house the player has to interact with to switch to night. Once switched to night time, the player cannot switch back to day time. The game automatically switches back to day time when the player defeats all the monsters and continues after the UI summary screen.

**State machines:** Both the player and the monsters move under the constraints of state machines. Currently, the player cannot do two movements at once, i.e. they cannot jump and attack simultaineously.

**AI-based wave system:** The system has 3 difficulty modes: Easy, Normal and Hard. Future implementation allows the player to choose between the modes. Currently, the default mode is Normal. The modes will scale the metrics exponentially for enemy health, enemy speed, enemy attack damage. The scale is capped at 1.5x of base metric for speed

**Health system:** The player has a health bar that renews (?) for each day. The player has 5 health points. Currently, the small monsters deal 1 base-damage and the big monsters deal 2 base-damage. The difficulty modes scales the attack damage. The player currently only deals 1 damage for every strike on every weapon.

**Weapon fighting system:** In the beginning, the player can choose between 3 weapons and 1 melee attack. The attack strategies have different range and playstyle.

**Interactable enviornment:** The player can interact objects in the enviornment. Currently, the player can plant and harvest, as well as switch from day to night with the light switch.

**Planting system:** The player can plant and harvest vegetables during daytime to obtain money. Each plant has their own cycle that counts the number of days to grow.

**Store and currency system:** Harvested plants will be converted to money. The player can choose to spend the money on either weapons or to buy more seeds

## Controls

_Keyboard and mouse controls for movement, combat, interaction, and farming._

| Action                                   | Control           |
| ---------------------------------------- | ----------------- |
| Move                                     | W / A / S / D     |
| Look                                     | Mouse             |
| Jump                                     | Space             |
| Sprint                                   | Shift             |
| Interact                                 | E                 |
| Attack / use equipped item               | Left mouse button |
| Equip fist / sword / wand / farming tool | 1 / 2 / 3 / 4     |
| Cycle seeds                              | F                 |
| Open or close store                      | B                 |

## Tutorial and demo

### To run the game

1. Clone the repository:
   ```bash
   git clone https://github.com/deepmatty/Game_project.git
   ```
   Or download the source code.
2. Open the project in Godot and Press play

Optionally, you can download the .exe file

### Demo video

Below is a demonstration of our game

<video controls src="Monster_farming_demo.mp4" title="Demo"></video>
