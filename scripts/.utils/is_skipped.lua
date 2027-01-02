-- Is this chapter skipped? Shared by skipchapters and time_remaining.
-- The names and settings are in chapters_to_skip.lua.
local config = dofile(mp.command_native({'expand-path', '~/.config/mpv/scripts/.utils/chapters_to_skip.lua'}))

local function length(chapters, i, duration)
    local next_chapter = chapters[i + 1]
    return (next_chapter and next_chapter.time or duration) - chapters[i].time
end

-- "Chapter 2", "2", "00:01:30.000" or no name at all
local function is_numbered(title)
    title = title:lower():gsub('^chapter', ''):gsub('^chapitre', ''):gsub('^scene', ''):gsub('^%(unnamed%)', '')
    return title:match('^[%s%d:.]*$') ~= nil
end

-- For episodes where every chapter is only numbered, guess the opening and
-- ending: about 90 seconds long, near the start or end. At most one of each,
-- the one nearest the middle, since a cold open or epilogue that happens to be as
-- long sits further out.
local function guess(chapters, duration)
    local set = config.numbered
    if not set.enabled or #chapters < 2 then return end
    if duration < set.episode_min or duration > set.episode_max then return end
    local opening, ending
    for i, chapter in ipairs(chapters) do
        if not is_numbered(chapter.title or '') then return end
        local seconds = length(chapters, i, duration)
        if seconds >= set.shortest and seconds <= set.longest then
            if chapter.time < set.edge then
                opening = i
            elseif duration - chapter.time < set.edge then
                ending = ending or i
            end
        end
    end
    return opening, ending
end

local function matches(title, patterns)
    for _, pattern in ipairs(patterns) do
        if title:match(pattern) then return true end
    end
    return false
end

-- index counts from 0, like mpv's "chapter" property
-- returns whether it's skipped, plus its start and end
return function(index)
    local chapters = mp.get_property_native('chapter-list', {})
    local i = index + 1
    if not chapters[i] then return false end
    local title = chapters[i].title or ''
    local from = chapters[i].time
    local duration = mp.get_property_number('duration', from)
    local seconds = length(chapters, i, duration)
    local to = from + seconds
    -- chapters added with add-skip-chapter: exact names, whatever their length
    for _, name in ipairs(mp.get_property_native('user-data/skipchapters', {})) do
        if title == name then return true, from, to end
    end
    if matches(title, config.keep) then return false, from, to end
    if seconds <= config.max_length and matches(title, config.patterns) then return true, from, to end
    local opening, ending = guess(chapters, duration)
    return i == opening or i == ending, from, to
end
