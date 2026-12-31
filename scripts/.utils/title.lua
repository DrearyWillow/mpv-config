-- Shared by open_anilist_page, better_ss and videoclip. Load with dofile().
local utils = require 'mp.utils'
local M = {}
local cache = {}

-- Title and season number of the current file (nil if unknown).
function M.find()
    local path = mp.get_property('path', '')
    if path:find('://') then
        path = mp.get_property('media-title', ''):gsub('/', '⧸')
    else
        path = utils.join_path(mp.get_property('working-directory', ''), path)
    end
    if not cache[path] then
        local result = mp.command_native({
            name = 'subprocess',
            playback_only = false,
            capture_stdout = true,
            -- guessit is installed for the system python only
            args = { '/usr/bin/python3', mp.command_native({ 'expand-path', '~/.config/mpv/scripts/.utils/find-title.py' }), path },
        })
        if result.status ~= 0 then return nil end
        local title, season = result.stdout:match('^(.-)\n(.-)\n')
        cache[path] = { title, tonumber(season) }
    end
    return cache[path][1], cache[path][2]
end

-- Name of the title's folder inside parent. Reuses a folder that only differs
-- in capitals, spaces or punctuation, so a show doesn't end up with two.
function M.folder(parent, title)
    local function plain(name) return name:lower():gsub('[%p%s]', '') end
    title = title:gsub('^[%s%.]+', ''):gsub('%s+$', '')
    for _, name in ipairs(utils.readdir(parent, 'dirs') or {}) do
        if plain(name) == plain(title) and plain(title) ~= '' then return name end
    end
    return title
end

return M
