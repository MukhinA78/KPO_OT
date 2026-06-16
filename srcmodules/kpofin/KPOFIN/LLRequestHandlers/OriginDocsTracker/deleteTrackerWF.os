package KPOFIN::LLRequestHandlers::OriginDocsTracker

public object deleteTrackerWF inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype = {\
			{ "workId", IntegerType, "workId", false }, \
			{ "userID", IntegerType, "userID", false }, \
			{ "compaundID", IntegerType, "compaundID", false } \
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON($KPOFIN.WFUtils.deleteWF(r.workId, r.userID, r.compaundID)))
	end
end