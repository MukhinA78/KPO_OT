package KPOFIN::LLRequestHandlers::Invoices

public object setStampToDocument inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{ "nodeID", IntegerType, "nodeID", false }, \
			{ "position", IntegerType, "position", false }, \
			{ "statusID", IntegerType, "statusID", true } \
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		Assoc retVal = assoc{ "ok" : true }
		Object	prgCtx = .PrgSession()
		string	postfix = prgCtx.fUSession.fUserName, stamp = "Approved by"
		integer	nodeID = r.nodeID,
				userID = prgCtx.fUserID,
				position = r.position
		assoc	settings = $KPOFIN.Utils.getSettings( prgCtx ),
				groupsData = $PAWDATTRIBUTES.Utils.getUserGroups( prgCtx,userID )
		list	groupsIDs = assoc.keys( groupsData )
		dynamic	g
		for g in groupsIDs
			if( g == settings.APGroupID )
				postfix = "AP"
				break
			elseif( g == settings.SHGroupID )
				postfix = "SH"
				break
			elseif( g == settings.seniorAccountantsGroupID )
				postfix = "SA"
				break
			elseif( g == settings.seniorAccountantsGroupID )
				postfix = "Ac"
				break
			end
		end
		
		dapinode node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
		if( isUndefined( node ) || isError( node ) )
			retVal.ok = false
			retVal.errMsg = str.format( "Error geting node by ID = ", nodeID )
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		assoc res = $KPOFIN.Utils.printProcess( prgCtx, node, position, "green", stamp + " " + postfix, userID)
		if( res.ok )
			res.versionNum = node.pVersionNum
		end
		
		retVal = res
		retVal.message = .generateMessage(retVal)
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
	end

	
end
