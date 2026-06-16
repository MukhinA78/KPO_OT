package KPOFIN::LLRequestHandlers::OriginDocsTracker

public object getTrackerData inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{"allData", booleanType, "allData", true} \
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r)
			
		Object	prgCtx = .PrgSession()
		assoc	cs = $KPOFIN.Utils.getSettings(prgCtx)
		dynamic	ts = $KPOFIN.Utils.getFCOrigDocTrackSettings(prgCtx)
		
		if(!isNotError(cs) || !isNotError(ts))
			
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(assoc{"ok" : false, "errMsg": "Incorrect settings"}))
		end
		
		assoc res = $KPOFIN.TrackerUtils.getTrackerData(
			prgCtx,
			r.("filter[FI]"),
			r.("filter[Name]"),
			r.("filter[WFStatus]"),
			web.fromJSON(r.("filter[PostingYearID]")),
			Str.StringToInteger(r.("filter[DepCodeID]")),
			Str.StringToInteger(r.("filter[Initiator]")),
			Str.StringToInteger(r.("filter[Archivist]")),
			Str.StringToInteger(r.("filter[pageIndex]")),
			Str.StringToInteger(r.("filter[pageSize]")),
			r.allData)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(res))
	end
end
