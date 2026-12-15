import httpx

# Base URL for all requests sent to the Deezer public API.
DEEZER_BASE_URL = "https://api.deezer.com"


async def search_tracks(query: str, limit: int = 10):
    """
    Search for tracks on Deezer and handle unavailable previews.
    """

    # Build the search endpoint and pass the user's query and result limit as parameters.
    url = f"{DEEZER_BASE_URL}/search"

    params = {
        "q": query,
        "limit": limit
    }

    async with httpx.AsyncClient(timeout=15.0) as client:
        response = await client.get(url, params=params)
        response.raise_for_status()
        data = response.json()

    # Convert Deezer's response into the smaller, consistent structure used by AuraTune.
    tracks = []

    for track in data.get("data", []):

        # Deezer may not provide a preview for every track, so keep the URL optional.
        # Keep preview availability explicit so the app can handle tracks without previews.
        preview_url = track.get("preview")

        tracks.append({
            "id": track.get("id"),
            "title": track.get("title"),
            "artist": track.get("artist", {}).get("name"),
            "album": track.get("album", {}).get("title"),
            "album_cover": track.get("album", {}).get("cover_medium"),
            "preview": preview_url,
            "preview_available": bool(preview_url),
            "preview_message": (
                "Preview available"
                if preview_url
                else "Preview unavailable for this track"
            ),
            "link": track.get("link")
        })

    # Return both the total number of matches and the formatted track list.
    return {
        "total": data.get("total", 0),
        "tracks": tracks
    }


async def get_track(track_id: int):
    """
    Retrieve detailed information about a specific Deezer track.
    """

    # Request the details for one track using its Deezer identifier.
    url = f"{DEEZER_BASE_URL}/track/{track_id}"

    async with httpx.AsyncClient(timeout=15.0) as client:
        response = await client.get(url)
        response.raise_for_status()
        track = response.json()

    preview_url = track.get("preview")

    return {
        "id": track.get("id"),
        "title": track.get("title"),
        "artist": track.get("artist", {}).get("name"),
        "album": track.get("album", {}).get("title"),
        "album_cover": track.get("album", {}).get("cover_medium"),
        "preview": preview_url,
        "preview_available": bool(preview_url),
        "preview_message": (
            "Preview available"
            if preview_url
            else "Preview unavailable for this track"
        ),
        "link": track.get("link")
    }
