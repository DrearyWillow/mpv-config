

-- Lua patterns. %f[%a] and %f[%A] are the start and end of a word, so that
-- "OP" and "NCOP1" match but "STOP" doesn't.
local patterns = {
    "%f[%a]N?C?OP%f[%A]", "OPENING", "Opening", "%f[%a]opening", "[Cc]redits",
    "%f[%a]N?C?ED%f[%A]", "ENDING", "Ending", "%f[%a]ending", "Closing", "Recap",
    "[Pp]review", "Next%f[%A]", "%f[%a]PV%f[%A]",
    "[Pp]romo%f[%A]",
    -- "[Ii]ntro",
    --Temporary
    -- "Fin", "FX", "Studio Logo", "Prologue",
    -- "Chapter 01", "Chapter 04", "Chapter 05",
    -- "Chapter 1", "Chapter 2", "Chapter 5", "Chapter 6",
}

-- Never skipped, even if a pattern above matches. Scenes, not credits.
local keep = {
    "[Pp]ost.?[Cc]redits", "[Mm]id.?[Cc]redits", "[Aa]fter.?[Cc]redits",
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

return { patterns = patterns, keep = keep, max_length = max_length, numbered = numbered }
