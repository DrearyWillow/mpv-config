#!/usr/bin/env python3

import sys
import webbrowser
from urllib.parse import quote

import requests


def get_anilist_url(name: str) -> str:
    ANILIST_API_URL = "https://graphql.anilist.co"
    variables = {"searchStr": name}
    query = """
    query ($searchStr: String) { 
        Page (perPage: 10) {
            media (search: $searchStr, type: ANIME, sort: SEARCH_MATCH) {
                siteUrl
                popularity
                title { romaji english }
            }
        }
    }
    """

    response = requests.post(ANILIST_API_URL, json={"query": query, "variables": variables})

    if response.status_code == 200:
        results = response.json()["data"]["Page"]["media"]
        # several shows can share a name, so open the most popular of those
        same = [m for m in results if name.lower() in [(t or "").lower() for t in m["title"].values()]]
        if same:
            return max(same, key=lambda m: m["popularity"])["siteUrl"]
        if results:
            return results[0]["siteUrl"]
        print("No match. Defaulting to basic search.")
    else:
        print(f"API query failed [{response.status_code}]. Defaulting to basic search.")

    return f"https://anilist.co/search/anime?search={quote(name)}"


if __name__ == "__main__":
    url = get_anilist_url(" ".join(sys.argv[1:]))
    webbrowser.open_new_tab(url)