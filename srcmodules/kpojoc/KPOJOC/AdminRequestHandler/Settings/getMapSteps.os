package KPOJOC::AdminRequestHandler::Settings

public object getMapSteps inherits KPOJOC::AdminRequestHandler::AdminRequestHandler
	override	List	fPrototype = { 
		{ 'mapID', IntegerType, 0, true, 0 }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		Assoc		ret = $kpowfextention.WFUtils.getWFStepsHeadersByMapID( prgCtx, r.mapID )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
