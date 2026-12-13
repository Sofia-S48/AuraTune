from fastapi import APIRouter, HTTPException, Query
import httpx

from APIs.deezer_services import search_tracks, get_track

router = APIRouter(
    prefix="/deezer",
    tags=["Deezer"]
)


# Search for tracks
@router.get("/search")
async def search_deezer_tracks(
    query: str = Query(..., min_length=1),
    limit: int = Query(10, ge=1, le=50)
):
    try:
        return await search_tracks(query, limit)

    except httpx.HTTPStatusError as error:
        raise HTTPException(
            status_code=502,
            detail="Deezer returned an unsuccessful response."
        ) from error

    except httpx.RequestError as error:
        raise HTTPException(
            status_code=503,
            detail="Unable to connect to Deezer."
        ) from error


# Get details for a specific track
@router.get("/track/{track_id}")
async def get_deezer_track(track_id: int):
    try:
        track = await get_track(track_id)

        if not track.get("id"):
            raise HTTPException(
                status_code=404,
                detail="Track not found."
            )

        return track

    except httpx.HTTPStatusError as error:
        raise HTTPException(
            status_code=502,
            detail="Deezer returned an unsuccessful response."
        ) from error

    except httpx.RequestError as error:
        raise HTTPException(
            status_code=503,
            detail="Unable to connect to Deezer."
        ) from error


