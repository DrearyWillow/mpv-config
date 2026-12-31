local msg = require 'mp.msg'
local utils = require 'mp.utils'

local path
--can't get path property during shutdown or end-file,
-- so we need to set `path` when the file is loaded
mp.register_event("file-loaded", function()
    path = mp.get_property('path')
    path = utils.split_path(path)
end)

--end-file also works
mp.register_event("shutdown", function()
    local playlist_count = tonumber(mp.get_property('playlist-count'))
    local playlist_pos = mp.get_property('playlist-pos')

    if playlist_pos == "-1"
        and playlist_count > 6
        and path
        and string.find(path, "/mnt/media/", 1, true)
    then
        local cmd = { 'nemo', path }
        utils.subprocess_detached({ args = cmd })
    end
end)