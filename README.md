# farm game
## Description
A classic obby mixed with a simulator. Complete the obby to collect the seeds and grow them into plants. Juice your plants in the juicer for some delicious juice that tastes of victory.

## How to play
Make your way to the end of the obby and run into the "seed" to collect it. You will then be teleported back to the start and your progress on the obby will reset but you have a seed to plant. Walk over to the plant pot and hold E or click on mobile to plant the seed. The seed will then grow into a plant which you can harvest. Collect 10 plants to fill up the juicer and collect your sweet juice.

### Play on roblox

You can play on roblox at https://ro.blox.com/Ebh5?af_dp=roblox%3A%2F%2Fnavigation%2Fgame_details%3FgameId%3D10780084014&af_web_dp=https%3A%2F%2Fwww.roblox.com%2Fgames%2F80120687601920

### Build localy
#### Requirements
- Roblox studio
- rojo

#### Build
```bash
rojo build -o "farm game.rbxlx"
```

#### Start server
Next, open `farm game.rbxlx` in Roblox Studio and start the Rojo server:

```bash
rojo serve
```

## Demo video
Here is a demo video of me showcasing the main features of the game:

Week 7: https://drive.google.com/file/d/1E-3tdEBb2d3E7xhkNmNQNyTdusdPeWAm/view
Week 8: https://drive.google.com/file/d/1hudF8YzLvffYKO1wYGLarh2hC8przDoS/view?usp=sharing

If the link says you are unable to view the video you will either need to install google drive or download the video to watch it.

## Features
- Deadly lasers
- Moving platforms and lasers
- Disappearing platforms
- Seed collection
- Plantable seeds
- Sunflower growing animation
- Strawberry growing animation
- Harvestable plants
- Plot allocation for each player
- Juice your plants for juice


## What I learned
Building a roblox game was a new experience for me so here are all the things I learned:
- How to navigate roblox studio
- How to connect VSCode, github and roblox studio with rojo and roblox LSP
- How to use event handlers for parts like touched, player joined or activated
- How to use the leaderboard using leaderstats
- How to permenantly store data using data stores
- How to make your datastore so you send as little requests as possible
- The different types of script(server, client and module) and how to use them together
- How to change the properties of a part in a script
- How to make things look like they are animated
- How to manage multiplayer through a plot system
- How to make functions work for all plots

## Next steps
If I continue this project on next week I will:
- Add more stages to the obby
- Let players sell juice
- Let players unlock stages

## Screenshots
The start of the obby
![The start of the obby](readme_images/obby_start.png)
Me doing the obby
![Me doing the obby](readme_images/obby_middle.png)
A grown sunflower ready to be harvested
![A grown sunflower ready to be harvested](readme_images/sunflower.png)
The servers view of 2 players joined
![The servers view of 2 players joined](readme_images/Server2Players.png)



## For reviewers
I put in some features for testing and decided to keep them in to make it easier to review. The yellow part gives +10 plants when touched which will let you make a juice. The blue part gives +1 seed when touched. Both parts give at fast speeds though so you will probably end up with alot of both but that doesnt matter.

