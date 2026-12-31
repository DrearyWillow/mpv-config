#!/usr/bin/python3
"""Print the show title for a video path, then its season number (blank if unknown).

Looks at the filename first, then each folder above it, and takes the first
name that says more than "Season 1" or "Extras". No network, no library layout.
"""
import os
import re
import sys

from guessit import guessit

# A name made only of these words and numbers isn't a title, so it's skipped.
SKIP = re.compile(r"""(
    season | series | s | part | cour | vol | volume | dis[ck] | cd | dvd | bd | complete
  | extras? | specials? | sp | bonus | featurettes? | samples? | menus? | commercials? | trailers? | pv | cm
  | ovas? | oads? | onas? | movies? | films? | tv | main | episodes? | ep
  | nc | ncop | nced | op | ed | openings? | endings? | clean | creditless | full | audio
  | anime | shows | sub | dub | media | mnt | home | videos? | downloads? | unsorted | seeding
  | [ivx]+ | \d+(st|nd|rd|th|[a-z])? | \W | _
)*""", re.I | re.X)

# "Title 2", "Title S2", "Title Season 2", "Title 2nd Season"
SEASON = re.compile(r"[\s-]+(?:s|season )?0?([2-9])(?:(?:nd|rd|th) season)?$", re.I)

# "Title OP", "Title Creditless ED", "Title NCOP2"
THEME = re.compile(r"[\s-]+(?:creditless |clean )?(?:nc ?)?(?:op|ed|nc)\d*[a-z]?$", re.I)


def first(value):
    return value[0] if isinstance(value, list) else value


def read(name):
    """Return (title or None, season or None) for one file or folder name."""
    found = guessit(name, {"advanced": True, "excludes": ["country"]})
    title, season, episode = (first(found.get(k)) for k in ("title", "season", "episode"))
    number = season.value if season and season.value < 20 else None  # not a year
    markers = [m.start for m in (season, episode) if m]
    # text after the episode number is the episode's name, not the show's
    if not title or (markers and title.start > min(markers)):
        return None, number
    text = re.sub(r"\bS\d+(E|P|OVA)\d+.*", "", str(title.value), flags=re.I)
    text = THEME.sub("", text).strip(" .-_")
    if SKIP.fullmatch(text):
        return None, number
    split = SEASON.search(text)
    if split:
        text, number = text[:split.start()], number or int(split[1])
    return text, number


def find(path):
    home = os.path.expanduser("~") + "/"
    if path.startswith(home):
        path = path[len(home):]
    season = None
    for name in reversed([p for p in path.split("/") if p]):
        title, number = read(name)
        season = season or number
        if title:
            return title, season
    return None, season


if __name__ == "__main__":
    title, season = find(sys.argv[1])
    if not title:
        sys.exit(1)
    print(title, season or "", sep="\n")
