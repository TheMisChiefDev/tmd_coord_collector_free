--[[ TMD Coord Collector (Free) - config | The_Og_Rat_King of The MisChief Dev ]]
Config = {}

-- Permissions for /pointdev (checked on the server)
Config.AdminOnly  = true                 -- false = anyone can use /pointdev
Config.Ace        = 'command.pointdev'   -- ace that allows use (add_ace group.admin command.pointdev allow)
Config.QbxGroups  = { 'admin', 'god' }   -- qbx_core permission groups that also allow use ({} to disable)

-- Keys (players can rebind these in Settings > Key Bindings > FiveM)
Config.StopKey    = 'BACK'               -- stop + save session (Backspace)
Config.MouseKey   = 'LMENU'              -- toggle mouse cursor so you can click the X buttons (Left ALT)

Config.MinDistance = 0.3                 -- ignore points closer than this to the last one
Config.MaxPoints   = 500                 -- server rejects bigger saves
