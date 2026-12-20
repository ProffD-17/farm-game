# farm game

## Description
A classic obby mixed with a simulator. Complete the obby to collect the seeds and grow them into plants. Juice your plants in the juicer for some delicious juice. Fill the rocket with juice and launch it for rebirths. Upgrade your stages and buy boosts.

## How to play
Make your way to the end of the obby and run into the "seed" to collect it. You will then be teleported back to the start and your progress on the obby will reset but you have a seed to plant. Walk over to the plant pot and hold E or click on mobile to plant the seed. The seed will then grow into a plant which you can harvest. Collect 10 plants to fill up the juicer and collect your sweet juice. Use juice to fill the rocket and then launch it for a rebirth. Rebirths will multiply your plants and unlock new plants or can be used to buy a temporary boost. Respawn the rocket and continue launching to see how many rebirths you can get.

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
Me running a 2 player demo of week 8 in roblox studio: https://drive.google.com/file/d/1CYxRy53XeZvDKozvKqj1708uSlhe03Zi/view?usp=sharing
Week 9: https://drive.google.com/file/d/1foeH_YMW7tJvbagx1qblDLMsxbI3KWKU/view?usp=sharing

If the link says you are unable to view the video you will either need to install google drive or download the video to watch it.

## Features
- Deadly lasers
- Moving platforms and lasers
- Disappearing platforms
- Seed collection
- Plantable seeds
- Sunflower, Strawberry, Cabbage and Carrot plants
- Harvestable plants
- Plot allocation for each player
- Juice your plants for juice
- Fill up and launch a rockt
- Purchase stage upgrades
- Purchasable temporary boosts
- Cheat parts to make the testing easier
- Timer gui for boost timer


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
- How to organise code files and module scripts to stop getting cycle errors where modules rely on each other
- Some basic screen gui
- Using multiple threads to make things run simultainously
- How to make horrible looking models
- How to make a cone(why is this not in roblox studio)



### Datastores
I accidentally learned a bunch about datastores and how to structure them to make as little requests with the same key as possible.
To start I was using a datastore for each value I wanted to store which made things hard to organise and not very scalable, as well as sending alot of requests. The requests werent a problem yet because they were to different datastores though. Then I changed to store all the info in a table in one datastore like: 
```
Datastore {
    Player1Id: {
        Plants: 0,
        Seeds: 0,
        Checkpoint: 0,
        Juice: 0,
        AnythingElseIAdd: ...
    },
    Player2Id: {
        ...
    }
}
```
This made things more scalable but introduced the problem of sending alot of requests with the same key to the datastore which meant some requests were dropped. This was because I was sending a request to the datastore to load in and save each value. I fixed this by getting all the info in one request to load into the game and bundling all the info into one request to save.

## Next steps
I dont think I will continue this game because I'm feeling pretty burnt out but If I continue this project on next week I will:
- Add more stages to the obby
- Let players unlock stages
- Make more plants unlocked as stage is upgraded
- Make a global leaderboard
- Experiment with some more screen gui

## Screenshots
### The plot
![The plot](readme_images\Plot.png)


### Me doing the obby
![Me doing the obby](readme_images\obby_middle.png)


### Player filling up juicer
![Player filling up juicer](readme_images/PlayerFillingJuicer.png)


### Player launching rocket
![Rocket Launching](readme_images/RocketLaunching.png)


### View of all the stages from the start
![Stages](readme_images/Stages.png)


### The upgrade hut
![Upgrade hut](readme_images/UpgradeHut.png)


### Servers point of view of 2 players playing(right has more progress than left)
![Server POV of 2 player](readme_images/ServerPOV2Player.png)




## For reviewers
I put in some features for testing and decided to keep them in to make it easier to review. The green part gives +10 plants when touched which will let you make a juice. The brown part gives +1 seed when touched. The yellow part will give juice. The parts give at fast speeds though so you will probably end up with alot of both but that doesnt matter.

