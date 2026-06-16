package KPOWFEXTENTION::RequestHandlers

public Object InitiateWF inherits KPOWFEXTENTION::RequestHandlers::RequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = { \ 
		{ 'mapID', integerType, 'workID', FALSE }, \
		{ 'nodeID', integerType, 'subWorkID', FALSE }
	}
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
			
		Object		prgCtx		= .PrgSession()
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "BakesS" ).pSession//MIVQ
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "KlimeY" ).pSession//UM
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "KonarM" ).pSession//EX
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "RasmuI" ).pSession//U
		object		dapiCtx	= prgCtx.DSession()
		dapinode	node = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, r.nodeID )
		assoc res = $kpowfextention.WFUtils.InitiateWFfromItem( prgCtx, r.mapID, node ) 
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end
