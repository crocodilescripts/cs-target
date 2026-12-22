-- CS Target by Crocodile Scripts (byCrocodile) - https://cs-script-s.tebex.store
-- Free to use and modify (CC BY-NC 4.0, see LICENSE). Keep this credit. Not for sale.
fx_version 'cerulean'                      -- FiveM manifest version
game 'gta5'                                -- GTA V only
lua54 'yes'                                -- Lua 5.4

author 'byCrocodile'                       -- author
license 'CC-BY-NC-4.0'
description 'CS Target'                    -- name shown in the server list
version '1.0.3'                            -- script version

provide 'qb-target'                        -- scripts that call exports['qb-target'] keep working
provide 'ox_target'                        -- scripts that call exports.ox_target keep working

shared_scripts {
    'config.lua',                          -- settings
    'locales/*.lua'                        -- English and Romanian texts
}

client_scripts {
    'zones.lua',                           -- zone checks
    'client.lua',                          -- targeting
    'config_targets.lua'                   -- your own target options
}

nui_callback_strict_mode 'true'
ui_page 'html/index.html'                  -- eye and option list

escrow_ignore {
    'config.lua',                          -- open for editing
    'config_targets.lua',                  -- open for editing
    'locales/*.lua'                        -- open for editing
}

files {
    'html/*',                              -- interface files
    'html/fa/css/*.css',                   -- icons (Font Awesome Free)
    'html/fa/webfonts/*.woff2'             -- icon fonts
}
