
local msg = require 'mp.msg'
local is_skipped = dofile(mp.command_native({'expand-path', '~/.config/mpv/scripts/.utils/is_skipped.lua'}))

local on_screen = false

local function format_time(seconds)
    local parts = {}
    parts.h = math.floor(seconds / 3600)
    parts.m = math.floor(seconds / 60) % 60
    parts.s = math.floor(seconds % 60)
    local ret = string.format("%02dm%02ds", parts.m, parts.s)
    if parts.h > 0 then ret = string.format('%dh%s', parts.h, ret) end
    return ret
end

local function skip_calc(duration,chapter_count)
    local skipped_time = 0
    local still_ahead = 0 -- skips the current episode hasn't reached yet
    local position = mp.get_property_number('time-pos', 0)
    for i=0,chapter_count-1 do
        local skipped, from, to = is_skipped(i)
        if skipped then
            skipped_time = skipped_time + (to - from)
            if from > position then still_ahead = still_ahead + (to - from) end
        end
    end
    ep_skip_info = format_time(skipped_time).." ("..(math.floor((skipped_time/duration)*10000)/100).."%)"
    duration = duration - skipped_time
    return duration, ep_skip_info, still_ahead
end

local function time_remaining(toggle)
    return function()
        if on_screen == true then 
            mp.commandv("set", "osd-msg1", "")
            msg.info("Turning off OSD...")
            on_screen = not on_screen
            return
        end
        -- // Get Properties // --
        local playlist_count = tonumber(mp.get_property('playlist-count'))
        local playlist_pos = tonumber(mp.get_property('playlist-pos-1'))
        local speed = tonumber(mp.get_property('speed'))
        local duration = tonumber(mp.get_property('duration'))
        local time_remaining = tonumber(mp.get_property('time-remaining'))
        local chapter_count = tonumber(mp.get_property('chapter-list/count'))
        if not duration or not time_remaining then
            mp.osd_message("Time remaining: unknown duration", 2)
            return
        end
        -- // Calculations // --
        local still_ahead
        duration, ep_skip_info, still_ahead = skip_calc(duration,chapter_count)
        time_remaining = time_remaining - still_ahead
        local remaining_files = playlist_count - playlist_pos
        local seconds = duration * remaining_files + time_remaining
        -- local seconds = (duration * (playlist_count - playlist_pos - 1)) + time_remaining
        local speed_seconds = seconds / speed
        local time = format_time(seconds)
        local speed_time = format_time(speed_seconds)
        -- // Output // --
        local printout = "Remaining: "..time.."\nWithSpeed: "..speed_time.."\nSkipPerEP: "..ep_skip_info
        if toggle == false then
            mp.osd_message(printout,5)
            msg.info(printout)
            return
        end
        mp.commandv("set", "osd-msg1", printout)
        msg.info(printout)
        on_screen = not on_screen
        return
    end
end

mp.add_key_binding('Alt+p', 'time-rem', time_remaining(false))
mp.add_key_binding('Alt+Shift+p', 'time-rem-toggle', time_remaining(true))
-- mp.register_script_message('time-rem', time_remaining(false))
-- mp.register_script_message('time-rem-toggle', time_remaining(true))