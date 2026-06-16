package KPOPOSTPREAWARD::LLRequestHandler::get

public Object getScoreTabInitialData inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "nodeID", IntegerType, "nodeID", false }, \
				{ "mapID", IntegerType, "mapID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "BakesS" ).pSession//MIVQ
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "KlimeY" ).pSession//UM
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "KonarM" ).pSession//EX
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "RasmuI" ).pSession//U
		dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, r.nodeID )
		assoc initData = $KPOPostPreAward.Utils.getInitDataForScoreTab( prgCtx, node, r.mapID )
		
		return .ok( ctxOut, initData )
	end
end
