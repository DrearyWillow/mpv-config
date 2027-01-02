-- Saves screenshots in a folder per show: <save_dir>/<show>/<filename>
local options = require 'mp.options'
local utils = require 'mp.utils'
local titles = dofile(mp.command_native({'expand-path', '~/.config/mpv/scripts/.utils/title.lua'}))

-- Change these here or in script-opts/better_ss.conf
local o = {
    save_dir = "/mnt/library/pictures/screenshots/mpv",
    filetype = ".jpg",
    -- Put these in any order, with any text around them:
    --   {episode}  S01E02, or the video's name if it has no episode code
    --   {name}     the video's name
    --   {show}     the show's title
    --   {time}     12m34s567ms
    --   {type}     s (with subtitles), v (video only) or w (window)
    filename = "{episode}[{time}][{type}]",
    -- replaces the spaces in {episode}, {name} and {show}
    space = "",
    milliseconds = true,
    -- added when the file already exists, {n} counts up from 1
    duplicate = " ({n})",
}
options.read_options(o)
o.save_dir = mp.command_native({'expand-path', o.save_dir})
if not o.duplicate:find('{n}', 1, true) then o.duplicate = o.duplicate .. '{n}' end

local function fill(pattern, values)
    return (pattern:gsub('{(%w+)}', values))
end

local function format_time(seconds)
    local time = string.format('%02dm%02ds', math.floor(seconds / 60) % 60, math.floor(seconds % 60))
    if o.milliseconds then time = time .. string.format('%03dms', math.floor(seconds * 1000 % 1000)) end
    if seconds >= 3600 then time = string.format('%dh%s', math.floor(seconds / 3600), time) end
    return time
end

local function spaces(text)
    return (text:gsub('%s+', ' '):gsub('^ ', ''):gsub(' $', ''):gsub(' ', function() return o.space end))
end

-- without punctuation and (...) or [...] tags, unless the name is nothing but tags
local function clean(name)
    local function plain(text) return spaces(text:gsub('[%-_%[%]()]', ' '):gsub('[%c%p]', '')) end
    local untagged = plain(name:gsub('%b()', ''):gsub('%b[]', ''))
    return untagged ~= '' and untagged or plain(name)
end

-- a file name can only be 255 bytes long, and the time and type need room too
local function shorten(name)
    if #name <= 200 then return name end
    return (name:sub(1, 200):gsub('[\192-\255][\128-\191]*$', ''))
end

local function get_filename(mode, show)
    local video = mp.get_property('filename/no-ext', '')
    local name = shorten(clean(video))
    return fill(o.filename, {
        episode = video:match('[Ss]%d%d?[Ee]%d+') or video:match('[Ee][Pp]%d+') or name,
        name = name,
        show = spaces(show or ''),
        time = format_time(mp.get_property_number('time-pos', 0)),
        type = mode:sub(1, 1),
    })
end

-- the show's folder and title, or just save_dir if the title is unknown
local function get_folder()
    local title = mp.get_property('path') and titles.find()
    if not title then return o.save_dir end
    local show = titles.folder(o.save_dir, title)
    return utils.join_path(o.save_dir, show), show
end

local function screenshot(mode)
    return function()
        if not mp.get_property('path') then return end
        local folder, show = get_folder()
        if not utils.file_info(folder) then
            mp.command_native({ name = 'subprocess', playback_only = false, args = {'mkdir', '-p', '--', folder} })
        end
        local base = get_filename(mode, show)
        local filename, n = base .. o.filetype, 0
        while utils.file_info(utils.join_path(folder, filename)) do
            n = n + 1
            filename = base .. fill(o.duplicate, { n = n }) .. o.filetype
        end
        if mp.commandv('screenshot-to-file', utils.join_path(folder, filename), mode) then
            mp.osd_message('Screenshot: ' .. filename, 2)
        else
            mp.osd_message("Screenshot failed, couldn't save to " .. folder, 4)
        end
    end
end

local function open_folder()
    local folder = get_folder()
    if not utils.file_info(folder) then
        mp.osd_message('No screenshots of this show yet', 2)
        folder = o.save_dir
    end
    utils.subprocess_detached({ args = {'nemo', folder} })
end

mp.register_script_message('btr-ss-subs', screenshot('subtitles'))
mp.register_script_message('btr-ss-video', screenshot('video'))
mp.register_script_message('btr-ss-window', screenshot('window'))
mp.register_script_message('btr-ss-folder', open_folder)
