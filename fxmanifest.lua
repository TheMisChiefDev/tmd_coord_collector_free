fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'tmd_coord_collector'
author 'The_Og_Rat_King of The MisChief Dev'
version '1.0.2'
description 'TMD Coord Collector (Free) - collect vector3 coords in-game with a live NUI list and save them to collected_coords.txt'

shared_script 'config.lua'
client_script 'client/main.lua'
server_script 'server/main.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}
