# mpv-config

`~/.config/mpv/scripts/`

Scripts that came from, or are based on, other people's projects:
* `autoload.lua`: [mpv-player/mpv](https://github.com/mpv-player/mpv/blob/master/TOOLS/lua/autoload.lua)
* `command_palette.lua`: [stax76/mpv-scripts](https://github.com/stax76/mpv-scripts)
* `extended-menu.lua` (in `script-modules`): [Seme4eg/mpv-scripts](https://github.com/Seme4eg/mpv-scripts)
* `open_anilist_page`: [ehoneyse/mpv-open-anilist-page](https://github.com/ehoneyse/mpv-open-anilist-page) (modified)
* `persist-properties.lua`: [d87/mpv-persist-properties](https://github.com/d87/mpv-persist-properties)
* `ss2clip.lua`: based on `clipshot.lua` from [ObserverOfTime/mpv-scripts](https://github.com/ObserverOfTime/mpv-scripts)
* `sub_export.lua`, `sub_export_clipboard.lua`: based on [kelciour/mpv-scripts](https://github.com/kelciour/mpv-scripts/blob/master/sub-export.lua) and [dyphire/mpv-scripts](https://github.com/dyphire/mpv-scripts/blob/main/sub_export.lua)
* `videoclip-master`: [Ajatt-Tools/videoclip](https://github.com/Ajatt-Tools/videoclip) (modified)

Dependencies:
* `open_folder.lua`, `open_folder_on_quit.lua`, `better_ss.lua`: nemo.
* `open_anilist_page`, `better_ss.lua`, `videoclip-master`: python3 with guessit, to work out the show's title (`.utils/find-title.py`)
* `open_anilist_page`: python3 with requests, plus mediainfo, jq and xdg-open. Its `anilist.py` also works on its own: `python3 anilist.py some show`
* `sub_export.lua`: ffmpeg (or mkvextract)
* `sub_export_clipboard.lua`: xclip, gnome-terminal, and ffmpeg (or mkvextract)
* `ss2clip.lua`, `subs2clip.lua`: xclip
* `command_palette.lua`: `extended-menu.lua` in `script-modules`, and mediainfo
* `videoclip-master`: curl, and xclip or wl-copy

Quite a few scripts rely on x11, and I'll have to address that when I move to Wayland.

Some scripts are very specific to my directory peculiarities, although I try to make modifiable config options.
