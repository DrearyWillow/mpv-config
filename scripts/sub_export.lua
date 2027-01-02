
local msg = require 'mp.msg'
local utils = require 'mp.utils'
local options = require "mp.options"

---- Script Options ----
local o = {
    --mkvextract or ffmpeg
    mode = "ffmpeg",
    ass2txt = true,
    ass2txt_dir = "~/.config/mpv/scripts/.utils/ass2txt.lua",
    incl_timestamps = true
}

options.read_options(o)
------------------------

local function file_exists(file)
    return utils.file_info(file) ~= nil
end

-- adds " (1)", " (2)"... until none of the files this export would create exist
local function unused_name(base, exts)
    local name, count = base, 0
    while true do
        local taken = false
        for _, ext in ipairs(exts) do
            if file_exists(name .. ext) then taken = true end
        end
        if not taken then return name end
        count = count + 1
        name = string.format("%s (%d)", base, count)
    end
end

local function export_selected_subtitles()

    local i = 0
    local tracks_count = mp.get_property_number("track-list/count")

    -- loop through all tracks
    while i < tracks_count do

        local track_type = mp.get_property(string.format("track-list/%d/type", i))
        local track_selected = mp.get_property(string.format("track-list/%d/selected", i))

        -- if you reach a track that is both a subtitle track and the currently selected track
        if track_type == "sub" and track_selected == "yes" then
            
            -- exit the program with an error if the selected subtitle track is external
            local track_external = mp.get_property(string.format("track-list/%d/external", i))
            if track_external == "yes" then
                msg.info("Error: external subtitles have been selected")
                mp.osd_message("Error: external subtitles have been selected", 2)
                return
            end

            -- figure out what codec the subtitle uses and set that as the extension
            local track_codec = mp.get_property(string.format("track-list/%d/codec", i))
            local subtitles_ext = ".srt"
            local created_exts = { ".srt" }
            local mode = o.mode
            if string.find(track_codec, "ass") ~= nil then
                subtitles_ext = ".ass"
                created_exts = { ".ass" }
                if o.ass2txt then table.insert(created_exts, ".txt") end
            elseif string.find(track_codec, "pgs") ~= nil then
                subtitles_ext = ".sup"
                created_exts = { ".sup" }
            elseif string.find(track_codec, "dvd") ~= nil then
                -- dvd subs are images. ffmpeg can't write them on their own, but mkvextract can (as .idx + .sub)
                subtitles_ext = ".idx"
                created_exts = { ".idx", ".sub" }
                mode = "mkvextract"
            end

            -- if the track has a language, append that to the extension
            local track_lang = mp.get_property(string.format("track-list/%d/lang", i))
            local lang_suffix = track_lang ~= nil and "." .. track_lang:gsub("/", "_") or ""

            -- get the file path, directory, and name
            -- set the subtitle file to the file directory + file name + extension
            local path = mp.get_property('path')
            if path:find('://') then
                mp.osd_message("Can't export subtitles from a stream", 3)
                return
            end
            -- the full path, so that ffmpeg can't read "-name" as an option or "Re:Zero" as a protocol
            path = utils.join_path(mp.get_property('working-directory', ''), path)
            local dir, path_filename = utils.split_path(path)
            local filename = mp.get_property("filename/no-ext")
            local subtitles_name = unused_name(dir .. filename .. lang_suffix, created_exts)
            local subtitles_file = subtitles_name .. subtitles_ext

            msg.info("PATH: "..path)
            msg.info("DIR: "..dir)
            msg.info("PATH_FILENAME: "..path_filename)

            msg.info("Exporting selected subtitles")
            mp.osd_message("Exporting selected subtitles...", 120)

            -- get the track index in ffmpeg acceptable form
            local track_index = mp.get_property_number(string.format("track-list/%d/ff-index", i))

            -- set the correct args for the mode
            local args
            if mode == 'ffmpeg' then
                local index = string.format("0:%d", track_index)
                args = {'ffmpeg', '-n', '-hide_banner', '-loglevel', 'error', '-i', path, "-map", index, subtitles_file}
                msg.info("ffmpeg mode")
            elseif mode == 'mkvextract' then
                local mkve_index = string.format("%d", track_index)
                args = {'mkvextract', 'tracks', path, mkve_index .. ":" .. subtitles_file}
                msg.info("mkvextract mode")
            else
                msg.info("Incorrectly set mode: " .. mode)
                mp.osd_message("Incorrectly set mode, check console for more info.")
                break
            end

            -- construct a table and set its contents to be the extract command
            local table = {}
            table.name = "subprocess"
            table.args = args
            -- keep exporting if the video ends partway through
            table.playback_only = false
            local res = mp.command_native(table)

            -- report if the command ran successfully or not
            -- (mkvextract exits with 1 for warnings, where the file is still written)
            if res.status == 0 or (mode == 'mkvextract' and res.status == 1) then
                msg.info("Finished exporting subtitles")
                local _, exported = utils.split_path(subtitles_file)
                mp.osd_message("Exported " .. exported, 3)
            else
                -- these names were unused before the export, so this only removes its own leftovers
                for _, ext in ipairs(created_exts) do os.remove(subtitles_name .. ext) end
                msg.info("Failed to export subtitles")
                mp.osd_message("Failed to export subtitles, check console for more info.", 3)
                return
            end

            if o.ass2txt and string.match(subtitles_file, "(.ass)$") then
                assert(loadfile(mp.command_native({'expand-path', o.ass2txt_dir})))(subtitles_file,o.incl_timestamps)
            end

            break
        end
        i = i + 1
    end
end

mp.register_script_message("export-selected-subtitles", export_selected_subtitles)