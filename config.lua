-- Change anything here and save. SudoSix restarts the chat by itself, even while you are playing.

Config = {}

Config.Enabled = true        -- true turns the chat on, false turns it off

Config.Key = 'T'             -- the key that opens the chat
Config.ShowFor = 10          -- seconds a message stays on the screen
Config.JoinMessages = true   -- tell everyone who joins and leaves
Config.MaxLength = 200       -- the longest message, in letters

-- Where it is on the screen, which is always 1080 high here
Config.X = 28
Config.Y = 28
Config.Width = 620
Config.Lines = 10            -- the most lines on the screen at once
Config.TextSize = 20

-- Red, green, blue
Config.NameColor = { 214, 160, 116 }
Config.TextColor = { 241, 230, 210 }
Config.InfoColor = { 185, 174, 156 }
