fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Sobing4413'
description 'ExterFramework - Mosley Job'
version '2.0.0'

shared_scripts {
    'config.lua',
    'shared/bridge.lua'
}

server_scripts {
    'server/core.lua',
    'server/**.lua'
}

client_scripts {
    '@PolyZone/client.lua',
    '@PolyZone/BoxZone.lua',
    '@PolyZone/EntityZone.lua',
    '@PolyZone/CircleZone.lua',
    '@PolyZone/ComboZone.lua',
    'client/core.lua',
    'client/**.lua'
}
