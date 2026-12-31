local mp = require 'mp'

local o = {
    skips = {},
    pending_start = nil,
    active_skip = nil
}

local function format_time(sec)
    return mp.format_time(sec)
end

-- Toggle start/end marking using current playback time
local function add_skip_time()
    local t = mp.get_property_number("time-pos")
    if not t then return end

    -- First press: set start
    if not o.pending_start then
        o.pending_start = t
        mp.osd_message(
            "Skip start set at " .. format_time(t),
            3
        )
        return
    end

    -- Second press: set end
    if t <= o.pending_start then
        mp.osd_message("End time must be after start time", 3)
        return
    end

    table.insert(o.skips, {
        start = o.pending_start,
        ["end"] = t
    })

    mp.osd_message(
        "Added skip: "
            .. format_time(o.pending_start)
            .. " → "
            .. format_time(t),
        3
    )

    o.pending_start = nil
end

-- Remove last skip range
local function rm_skip_time()
    local s = table.remove(o.skips)
    if not s then
        mp.osd_message("No skip ranges to remove", 2)
        return
    end

    mp.osd_message(
        "Removed skip: "
            .. format_time(s.start)
            .. " → "
            .. format_time(s["end"]),
        3
    )
end

-- Time watcher
local function check_time(_, time_pos)
    if not time_pos then return end

    -- Clear active skip once we're past it
    if o.active_skip then
        if time_pos >= o.active_skip["end"] then
            o.active_skip = nil
        end
        return
    end

    for _, skip in ipairs(o.skips) do
        if time_pos >= skip.start and time_pos < skip["end"] then
            o.active_skip = skip
            mp.commandv("seek", skip["end"], "absolute", "exact")
            return
        end
    end
end

mp.observe_property("time-pos", "number", check_time)

mp.register_script_message("add-skip-time", add_skip_time)
mp.register_script_message("rm-skip-time", rm_skip_time)
