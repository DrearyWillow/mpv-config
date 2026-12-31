

local patterns = {
    "OP","[Oo]pening", "[Cc]redits",
    "ED","[Ee]nding", "Closing", "Recap",
    "[Pp]review", "Next Prev.", "Next", "PV",
    "[Pp]romo",
    -- "[Ii]ntro",
    --Temporary
    -- "Fin", "FX", "Studio Logo", "Prologue",
    -- "Chapter 01", "Chapter 04", "Chapter 05",
    -- "Chapter 1", "Chapter 2", "Chapter 5", "Chapter 6",
}

-- Never skip a listed pattern longer than this (seconds).
local max_length = 600

-- When every chapter is only numbered ("Chapter 2"), guess the opening and
-- ending by length. All in seconds.
local numbered = {
    enabled = true,
    shortest = 85,       -- how long an opening or ending can be
    longest = 95,
    edge = 360,          -- how near the start or end of the episode it must begin
    episode_min = 1200,  -- leave shorter and longer videos alone
    episode_max = 1800,
}

return { patterns = patterns, max_length = max_length, numbered = numbered }
