fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Sobing4413'
description "ExterFramework"
version '1.0.3'

shared_scripts {
	'config.lua',
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'server/core.lua',
	'server/**.lua',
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

