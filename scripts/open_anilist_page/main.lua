local msg = require 'mp.msg'
local utils = require 'mp.utils'
local titles = dofile(mp.command_native({'expand-path', '~/.config/mpv/scripts/.utils/title.lua'}))

local function try_woaf(path, script_dir)
    local table = {}
    table.name = "subprocess"
    table.args = {'sh', script_dir..'open-woaf.sh', path}
    local result, err = mp.command_native(table)
    if result.status == 0 then
        mp.osd_message("Launched browser for audio link", 1)
        return true
    else
        msg.info("Failed to find WOAF metadata. Querying AniList.")
        return false
    end
end

local function open_anilist(script_dir)
    local title, season = titles.find()
    if not title then
        mp.osd_message("Couldn't work out the title", 3)
        return
    end
    if season and season > 1 then title = title .. " " .. season end
    mp.osd_message("AniList: " .. title, 30)
    -- takes search words, opens the matching page (or the search page)
    local result = mp.command_native({
        name = "subprocess",
        playback_only = false,
        args = {"/usr/bin/python3", script_dir.."anilist.py", title}
    })
    if result.status == 0 then
        mp.osd_message("AniList: " .. title, 2)
    else
        mp.osd_message("AniList search failed: " .. title, 3)
    end
end

local function open_webpage()
    local script_dir = debug.getinfo(1).source:match("@?(.*/)")
    local path = mp.get_property('path')
    if not path then return end
    if not path:find('://') then path = utils.join_path(mp.get_property('working-directory', ''), path) end
    msg.info("PATH: "..path)
    mp.osd_message("Finding Audio URL...", 30)
    if not try_woaf(path, script_dir) then
        open_anilist(script_dir)
    end
end

mp.register_script_message("launch-anilist", open_webpage)
