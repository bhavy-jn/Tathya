from fastapi import APIRouter, Request

from ..schemas import AdsRequest, CompareRequest, DemandRequest, TransparencyRequest
from ..services import ads, comparison, demand, transparency
from ..services.runner import execute

router = APIRouter(prefix="/api", tags=["analysis"])


@router.post("/transparency/analyze", summary="Compare brand claims with customer feedback")
async def transparency_analyze(req: TransparencyRequest, request: Request):
    return await execute(request.app.state.services, "transparency", req, transparency)


@router.post("/products/compare", summary="Compare two products or discover a similar one")
async def products_compare(req: CompareRequest, request: Request):
    return await execute(request.app.state.services, "comparison", req, comparison)


@router.post("/demand/analyze", summary="Discover unmet customer demand and opportunities")
async def demand_analyze(req: DemandRequest, request: Request):
    return await execute(request.app.state.services, "demand", req, demand)


@router.post("/ads/suggest", summary="Evidence-grounded ad suggestions for a customer, entrepreneur or business persona")
async def ads_suggest(req: AdsRequest, request: Request):
    return await execute(request.app.state.services, "ads", req, ads)
