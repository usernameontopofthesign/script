# DDLC Phone (universal)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/usernameontopofthesign/script/main/ddlc-phone/main.lua"))()
```

- **P**: take out or put away a phone that plays a 60 FPS Doki Doki Literature Club video with sound
- **V**: inspect it and see the case
- **Up / Down** or the **mouse wheel**: change video (in RIVALS only the arrows, the wheel still switches weapons)
- Videos play in a random order, each one once before any repeats
- Touch devices get buttons
- Puts your held tool away and takes it back out when the phone closes
- In RIVALS it uses the game's own hotbar and hands
- Client-side: only you see and hear it
- Comes with 22 videos to scroll through. The phone works after the first 21 MB, and the other 21 videos (about 210 MB, from the `feed` folder) load while you play. Later runs use the saved files
- To skip the extra videos, run `getgenv().DDLC_PHONE_NO_FEED = true` before the script
- Needs `getcustomasset` and file functions. Tested in ScriptBlox
- Script executors break Roblox's rules and can get your account banned. Use at your own risk

## Add your own videos

1. Install ffmpeg: open a terminal and run `winget install ffmpeg`
2. Make a folder called `PhoneFeed` in your executor's `workspace` folder and put [add-video.bat](add-video.bat) in it
3. Drag your videos onto `add-video.bat`, then run the phone script again

The videos stay on your PC and only you see them. Short clips work best: about 1 MB per second. To remove one, delete its line in `PhoneFeed/feed.txt`.

Doki Doki video edit by REI. Doki Doki Literature Club by Team Salvato. The clips in `feed` belong to their original creators. Fan-made, not affiliated with any of them. If one is yours and you want it removed, open an issue.
