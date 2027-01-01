--local msg = require 'mp.msg'

-- prev_speed needs to be set every time a new mpv process is launched, so it will be nil on first input no matter what
-- current behavior: when prev_speed is nil, run the command, and set prev_speed = cur_speed
-- if persist properties has set the cur_speed, cur_speed *should* still apply, but I haven't verified this

-- this works because prev_speed is a global variable (*CORRECTION*: actually i just local it outside the function)
-- a fallback alternative solution to do this:
--  use a file in /tmp/ to track prev_speed, overwriting it each time
--  would behave differently, as prev_speed would maintain between processes and would only reset on OS restart
--  I like how the current version works better so we're keeping this

local prev_speed

local function set_speed(command, value)
    return function() --still don't understand how this works with input parameters
        local cur_speed = tonumber(mp.get_property("speed")) --can also omit tonumber and set the input values to "1.000000" strings, but this seems more consistent and durable
        local set_value = value -- have to use an intermediary variable otherwise when value gets updated it persists weirdly and doesn't reset with new key input
        --msg.info("CURRENT SPEED TYPE: ".. type(cur_speed)) -- command to get the type of a variable (string vs number)
        if (command == "set") and (cur_speed == set_value) and (prev_speed ~= nil) then
            set_value = prev_speed
        end
        -- commandv works, but doesn't give osd, also some weirdness with non-set commands interacting with prev_speed
        --mp.commandv(command, "speed", set_value)
        mp.command( command .. " speed " .. set_value )
        prev_speed = cur_speed
    end
end

mp.register_script_message('r-speed', set_speed('set', 1))
mp.register_script_message('g-speed', set_speed('set', 2))
mp.register_script_message('h-speed', set_speed('set', 3))

mp.register_script_message('d-speed', set_speed('add', .5))
mp.register_script_message('s-speed', set_speed('add', -.5))
mp.register_script_message('c-speed', set_speed('add', .25))
mp.register_script_message('x-speed', set_speed('add', -.25))
