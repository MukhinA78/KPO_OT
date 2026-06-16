package DIGITALCATALOG::LLRequestHandler::Get

public Object getInitWFData inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "nodeID", IntegerType, "nodeID", false }, \
				{ "mapID", IntegerType, "mapID", false }, \
				{ "taskID", IntegerType, "taskID", true }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()//.PrgSession()
		dynamic node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, r.nodeID )
		
		if( isError( node ) )
			
			return .err( ctxOut, "RH::getInitWFData[ GetNodeByID ] Error: " + Error.ErrorToString( node ) )
		end
		assoc initData = $DIGITALCATALOG.DCUtils.getInitDataForCreateWFTab( .PrgSession(), prgCtx, node, r.mapID, r.TaskID )
		if( !initData.ok )
			
			return .err( ctxOut, "RH::getInitWFData[ getInitDataForCreateWFTab ] Error: " + initData.errMsg )
		end
		
		return .ok( ctxOut, initData.data )
	end
end
