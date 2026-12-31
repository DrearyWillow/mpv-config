import sys
import webbrowser

import requests
from guessit import guessit

ANILIST_API = "https://graphql.anilist.co"
ANILIST_QUERY = """
query ($searchStr: String) {
    Media (search: $searchStr, type: ANIME) {
        siteUrl
    }
}
"""

def _query_anilist(name: str) -> str | None:
    try:
        response = requests.post(ANILIST_API, json={"query": ANILIST_QUERY, "variables": {"searchStr": name}})
        response.raise_for_status()
        return response.json()["data"]["Media"]["siteUrl"]
    except (requests.RequestException, KeyError, TypeError):
        return None


def get_anilist_url(filename: str) -> str | None:
    g = guessit(filename)
    name = " ".join(x for x in [g["title"], g.get("season"), g.get("part")] if x)
    return _query_anilist(name)


def main() -> bool:
    if url := get_anilist_url(sys.argv[1]):
        return webbrowser.open_new_tab(url)
    print("ERROR: AniList query failed.")
    return False


if __name__ == "__main__":
    sys.exit(0 if main() else 1)
