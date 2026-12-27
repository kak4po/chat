# Chat

A simple text chat for SixM servers. Press **T** to talk to everyone.

It is one of the resources every new SixM server starts with. When you click **Create server** in SudoSix, the newest version is downloaded from here.

## What it does

- Opens with **T**, or any key you choose
- Shows messages in the top left, then fades them out
- Tells everyone when someone joins or leaves
- Runs commands that start with `/`
- Stops players from sending too many messages at once
- Keeps your character still while you type

## Keys

| Key | What it does |
|---|---|
| **T** | Opens the chat |
| **Enter** | Sends your message |
| **Esc** | Closes the chat |
| **Up** / **Down** | Brings back messages you sent before |
| **Page Up** / **Page Down** | Scrolls through the chat |

Type `/clearchat` to empty your own chat. If a command answers with text, you'll see it in the F8 console.

## Install

New servers made with SudoSix already have it. To add it yourself:

1. Download this repository (**Code > Download ZIP**).
2. Put the files in your server's `resources` folder, in a folder called `chat`.
3. Add this line to your `server.cfg`:

```
ensure chat
```

It needs a version of SixM that lets resources take typed text (`SixM.StartTyping`).

## Settings

Everything is in `config.lua`. Save the file and the chat restarts by itself, even while you are playing.

| Setting | What it does | Default |
|---|---|---|
| `Config.Enabled` | Turns the chat on or off | `true` |
| `Config.Key` | The key that opens it | `'T'` |
| `Config.ShowFor` | Seconds a message stays on the screen | `10` |
| `Config.JoinMessages` | Tells everyone who joins and leaves | `true` |
| `Config.MaxLength` | The longest message, in letters | `200` |
| `Config.X`, `Config.Y` | Where it is on the screen (always 1080 high) | `28`, `28` |
| `Config.Width` | How wide it is | `620` |
| `Config.Lines` | The most lines on the screen at once | `10` |
| `Config.TextSize` | How big the text is | `20` |
| `Config.NameColor`, `Config.TextColor`, `Config.InfoColor` | Colours, as red, green, blue | cream and brown |

## For developers

**Add a line from a client script:**

```lua
TriggerEvent('chat:addMessage', { args = { 'Shop', 'Welcome!' }, color = { 255, 120, 120 } })
```

**Add a line from a server script.** `-1` is everyone, or use one player's ID:

```lua
TriggerClientEvent('chat:addMessage', -1, 'The server restarts in 5 minutes')
```

**Stop a message from being sent**, in a server script:

```lua
AddEventHandler('chatMessage', function(player, name, text)
    if text == 'something rude' then CancelEvent() end
end)
```

**Empty the chat for everyone**, from a server script:

```lua
TriggerClientEvent('chat:clear', -1)
```

## Files

| File | What it is |
|---|---|
| `fxmanifest.lua` | Tells the server what to load |
| `config.lua` | Your settings |
| `client.lua` | What each player sees and types |
| `server.lua` | Checks messages and sends them to everyone |

SixM is a fan-made project. It is not connected to Rockstar Games or Take-Two Interactive.
