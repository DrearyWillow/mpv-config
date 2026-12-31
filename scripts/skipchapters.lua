
local o = {
    skip_chapter_list = dofile('/home/willow/.config/mpv/scripts/.utils/chapters_to_skip.lua'),
    temp_skip_chapter_list = {}
}

local function add_skip_chapter()
    local chapter = mp.get_property("chapter-metadata/by-key/title")
    if chapter == nil then return end
    print("Adding skip chapter: " .. chapter)
    mp.osd_message("Adding skip chapter: " .. chapter, 3)
    table.insert(o.temp_skip_chapter_list, chapter)
    mp.command("no-osd add chapter 1")
end

local function rm_skip_chapter()
    local chapter = o.temp_skip_chapter_list[#o.temp_skip_chapter_list]
    if chapter == nil then return end
    print("Removing skip chapter: " .. chapter)
    mp.osd_message("Removing skip chapter: " .. chapter, 3)
    table.remove(o.temp_skip_chapter_list)
end

local function check_chapter(_, chapter)
    if not chapter then return end
    for _, p in pairs(o.skip_chapter_list) do
        if string.match(chapter, p) then
            print("Skipping chapter:", chapter)
            mp.command("no-osd add chapter 1")
            return
        end
    end
    for _, p in pairs(o.temp_skip_chapter_list) do
        if string.match(chapter, p) then
            print("Skipping chapter:", chapter)
            mp.command("no-osd add chapter 1")
            return
        end
    end
end

mp.observe_property("chapter-metadata/by-key/title", "string", check_chapter)
mp.register_script_message('add-skip-chapter', add_skip_chapter)
mp.register_script_message('rm-skip-chapter', rm_skip_chapter)

--------------------------------------------------------------
------------------- legacy ----------------
--------------------------------------------------------------


-- local options = require 'mp.options'

-- local o = {
--     skip_chapter_list = dofile('/home/willow/.config/mpv/scripts/.utils/chapters_to_skip.lua'),
-- }
-- options.read_options(o)

-- local function check_chapter(_, chapter)
--     if not chapter then return end
--     for _, p in pairs(o.skip_chapter_list) do
--         if string.match(chapter, p) then
--             print("Skipping chapter:", chapter)
--             mp.command("no-osd add chapter 1")
--             return
--         end
--     end
-- end

-- mp.observe_property("chapter-metadata/by-key/title", "string", check_chapter)

--------------------------------------------------------------
------------------- keep longest two chapters ----------------
--------------------------------------------------------------

-- local longest_chapters = {}

-- function update_chapters()
--     local chapters = mp.get_property_native("chapter-list")
--     if not chapters then
--         return
--     end

--     local chapter_durations = {}
--     for i = 1, #chapters do
--         local start_time = chapters[i].time
--         local end_time = (i < #chapters) and chapters[i + 1].time or mp.get_property_number("duration", 0)
--         local duration = end_time - start_time
--         table.insert(chapter_durations, { index = i - 1, duration = duration })
--     end

--     table.sort(chapter_durations, function(a, b) return a.duration > b.duration end)

--     longest_chapters = {
--         chapter_durations[1] and chapter_durations[1].index,
--         chapter_durations[2] and chapter_durations[2].index
--     }

--     print(string.format(
--         "Longest chapters: %s %s",
--         longest_chapters[1] and (longest_chapters[1] + 1) or "none",
--         longest_chapters[2] and (longest_chapters[2] + 1) or "none"
--     ))
-- end

-- function check_chapter(_, chapter_index)
--     if chapter_index == nil then
--         return
--     end

--     for _, idx in ipairs(longest_chapters) do
--         if chapter_index == idx then return end
--     end

--     print("Skipping chapter:", chapter_index + 1)
--     mp.command("no-osd add chapter 1")
-- end

-- mp.observe_property("chapter", "native", check_chapter)
-- mp.register_event("file-loaded", update_chapters)





----------------------------------------------------------
-- local options = require 'mp.options'

-- local o = {
--     skip_chapters = {1, 4, 5}
-- }

-- options.read_options(o)

-- Convert skip list to 0-based indices for mpv's "chapter" property
-- local skip_chapter_indices = {}
-- for _, chapter_num in ipairs(o.skip_chapters) do
--     skip_chapter_indices[chapter_num - 1] = true
-- end

-- function check_chapter(_, chapter_index)
--     if chapter_index == nil then
--         return
--     end
--     print(chapter_index)
--     if skip_chapter_indices[chapter_index] then
--         print("Skipping chapter:", chapter_index + 1)
--         mp.command("no-osd add chapter 1")
--     end
-- end

-- mp.observe_property("chapter", "native", check_chapter)