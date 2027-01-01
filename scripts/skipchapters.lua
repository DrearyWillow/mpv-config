local is_skipped = dofile(mp.command_native({'expand-path', '~/.config/mpv/scripts/.utils/is_skipped.lua'}))

-- names added with add-skip-chapter, until mpv closes
local added = {}
local last_chapter = nil

local function add_skip_chapter()
    local chapter = mp.get_property("chapter-metadata/by-key/title")
    if chapter == nil or chapter == "(unnamed)" then
        mp.osd_message("This chapter has no name to skip by", 3)
        return
    end
    print("Adding skip chapter: " .. chapter)
    mp.osd_message("Adding skip chapter: " .. chapter, 3)
    table.insert(added, chapter)
    mp.set_property_native("user-data/skipchapters", added)
    mp.command("no-osd add chapter 1")
end

local function rm_skip_chapter()
    local chapter = table.remove(added)
    if chapter == nil then return end
    print("Removing skip chapter: " .. chapter)
    mp.osd_message("Removing skip chapter: " .. chapter, 3)
    mp.set_property_native("user-data/skipchapters", added)
end

local function check_chapter(_, chapter)
    if not chapter then return end
    -- rewinding into a chapter plays it, entering it any other way skips it
    local rewound = last_chapter and chapter < last_chapter
    last_chapter = chapter
    if rewound or chapter < 0 or not is_skipped(chapter) then return end
    print("Skipping chapter:", mp.get_property("chapter-metadata/by-key/title"))
    mp.command("no-osd add chapter 1")
end

mp.register_event("start-file", function() last_chapter = nil end)
mp.observe_property("chapter", "number", check_chapter)
mp.register_script_message('add-skip-chapter', add_skip_chapter)
mp.register_script_message('rm-skip-chapter', rm_skip_chapter)
