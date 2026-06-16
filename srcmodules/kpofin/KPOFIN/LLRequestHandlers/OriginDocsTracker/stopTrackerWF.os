package KPOFIN::LLRequestHandlers::OriginDocsTracker

public object stopTrackerWF inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype = {\
			{ "workId", IntegerType, "workId", false }, \
			{ "userID", IntegerType, "userID", false } \
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON($KPOFIN.WFUtils.stopWF(r.workId, r.userID)))
	end
end