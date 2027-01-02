#!/usr/bin/python3
"""Print the show title for a video path, then its season number (blank if unknown).

Looks at the filename first, then each folder above it, and takes the first
name that says more than "Season 1" or "Extras". No network, no library layout.
"""

import os
import re
import sys
from pathlib import Path
from typing import NamedTuple, Protocol, TypedDict

from guessit import guessit

GUESSIT_OPTIONS = {"advanced": True, "excludes": ["country"]}

# guessit can read a year as a season, so anything from here up is ignored.
SEASON_LIMIT = 20

# A name made only of these words and numbers isn't a title, so it's skipped.
GENERIC_WORD = re.compile(
    r"""
    (?:
        (?: season | series | s | part | cour | vol | volume | dis[ck] | cd | dvd | bd | complete
          | extras? | specials? | sp | bonus | featurettes? | samples? | menus? | commercials? | trailers? | pv | cm
          | ovas? | oads? | onas? | movies? | films? | tv | main | episodes? | ep
          | nc | (?: nc | clean | creditless )? (?: op | ed ) | openings? | endings? | clean | creditless | full | audio
          | anime | shows | sub | dub | media | mnt | home | videos? | downloads? | unsorted | seeding )
        (?: \d+ (?: v\d | [a-z] )? | \b )
    )+                                            # "Season", "SP1v2", "NCOP1a", "Vol1Disc2"
    | \d+ (?: v\d | st | nd | rd | th | [a-z] )?  # "01", "01v2", "2nd", "3b"
    | x{0,3} (?: ix | iv | v?i{0,3} )             # roman numerals
    """,
    re.IGNORECASE | re.VERBOSE,
)

# "S01E02 Episode Name", "S01OVA1"
EPISODE_CODE = re.compile(r"\bS\d+(?:E|P|OVA)\d+.*", re.IGNORECASE)

# "Title 2", "Title S2", "Title Season 2", "Title 2nd Season"
SEASON_SUFFIX = re.compile(r"[\s-]+(?:s|season )?0?([2-9])(?:(?:nd|rd|th) season)?$", re.IGNORECASE)

# "Title OP", "Title Creditless ED", "Title NCOP2"
THEME_SUFFIX = re.compile(r"[\s-]+(?:creditless |clean )?(?:nc ?)?(?:op|ed|nc)\d*[a-z]?$", re.IGNORECASE)


class Match[T](Protocol):
    """One value guessit found, and where it starts in the name."""
    value: T
    start: int


class GuessitResult(TypedDict, total=False):
    """The keys used here. Each is a list when guessit finds several values."""
    title: Match[str] | list[Match[str]]
    season: Match[int] | list[Match[int]]
    episode: Match[int] | list[Match[int]]


class Guess(NamedTuple):
    title: str | None
    season: int | None


def first_match[T](found: Match[T] | list[Match[T]] | None) -> Match[T] | None:
    return found[0] if isinstance(found, list) else found


def is_generic(text: str) -> bool:
    """Whether text is only words like "Season 1" or "Extras"."""
    return all(GENERIC_WORD.fullmatch(word) for word in re.split(r"[\W_]+", text))


def parse_name(name: str) -> Guess:
    """Guess the title and season from one file or folder name."""
    found: GuessitResult = guessit(name, GUESSIT_OPTIONS)
    title = first_match(found.get("title"))
    season = first_match(found.get("season"))
    episode = first_match(found.get("episode"))

    number = season.value if season and season.value < SEASON_LIMIT else None

    # Text after the season or episode number is the episode's name, not the show's.
    if not title or any(marker and title.start > marker.start for marker in (season, episode)):
        return Guess(None, number)

    text = EPISODE_CODE.sub("", title.value)
    text = " ".join(THEME_SUFFIX.sub("", text).split()).strip(" .-_")
    if is_generic(text):
        return Guess(None, number)

    if suffix := SEASON_SUFFIX.search(text):
        text = text[: suffix.start()]
        number = number or int(suffix[1])
    return Guess(text, number)


def find_title(path: str) -> Guess:
    """Guess from the filename, then each folder above it until one has a title."""
    season: int | None = None
    # Without the home folder, so a username is never taken as the title.
    for name in reversed(path.removeprefix(f"{Path.home()}/").split("/")):
        if not name:
            continue
        guess = parse_name(name)
        season = season or guess.season
        if guess.title:
            return Guess(guess.title, season)
    return Guess(None, season)


def main() -> None:
    if not sys.argv[1:]:
        sys.exit(f"usage: {Path(sys.argv[0]).name} PATH")
    title, season = find_title(sys.argv[1])
    if not title:
        sys.exit(1)
    # as bytes, because a file name may not be valid UTF-8
    sys.stdout.buffer.write(os.fsencode(f"{title}\n{season or ''}\n"))


if __name__ == "__main__":
    main()
