
local msg = require 'mp.msg'
local utils = require 'mp.utils'

local function open_folder()
    local path, path_filename = utils.split_path(mp.get_property('path'))
    local cmd
    if string.sub(path,1,4) == "http" then
        cmd = { "xdg-open", path }
    else
        -- deprecated sww for devilspie2
        cmd = { 'nemo', path }
        msg.info("Command: " .. table.concat(cmd, " "))
    end
    utils.subprocess_detached({ args = cmd })
end

--mp.add_key_binding("Ctrl+e", "open-folder", open_folder)
mp.register_script_message("open-folder", open_folder)
