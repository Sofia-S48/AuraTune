from fastapi import APIRouter, HTTPException, Query
import httpx

from APIs.deezer_services import search_tracks, get_track

# Group Deezer endpoints under the /deezer prefix in the main FastAPI application.
router = APIRouter(
    prefix="/deezer",
    tags=["Deezer"]
)


# Search for tracks
# Search Deezer and translate connection or upstream API failures into HTTP errors.
@router.get("/search")
async def search_deezer_tracks(
    query: str = Query(..., min_length=1),
    limit: int = Query(10, ge=1, le=50)
):
    # Delegate the actual Deezer request and response formatting to the service layer.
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
# Retrieve one track by its Deezer ID.
@router.get("/track/{track_id}")
async def get_deezer_track(track_id: int):
    try:
        track = await get_track(track_id)

        # A missing ID indicates that Deezer did not return a valid track.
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


