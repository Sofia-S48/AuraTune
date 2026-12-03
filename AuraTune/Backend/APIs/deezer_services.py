import httpx

DEEZER_BASE_URL = "https://api.deezer.com"


async def search_tracks(query: str, limit: int = 10):
    """
    Search for tracks on Deezer and handle unavailable previews.
    """

    url = f"{DEEZER_BASE_URL}/search"

    params = {
        "q": query,
        "limit": limit
    }

    async with httpx.AsyncClient(timeout=15.0) as client:
        response = await client.get(url, params=params)
        response.raise_for_status()
        data = response.json()

    tracks = []

    for track in data.get("data", []):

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

    return {
        "total": data.get("total", 0),
        "tracks": tracks
    }


async def get_track(track_id: int):
    """
    Retrieve detailed information about a specific Deezer track.
    """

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
