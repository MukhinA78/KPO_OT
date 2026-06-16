package KPOFIN::LLRequestHandlers::MergeDocuments

public object mergeDocuments2 inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override 	List fPrototype =\
				{\
					{ "ParentID", IntegerType, "Parent ID", FALSE},\
					{ "NewName", StringType, "New Name", FALSE}, \
					{ "NodesList", ListType, "Nodes List", TRUE, {}}
				}
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		request )
		
		Object	prgCtx = .PrgSession()
		Integer sourceDocId, taegetNodeId = 0
		List	nodesList = .fArgs.NodesList
		assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		
		for sourceDocId in nodesList
			
			DAPINODE chNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, sourceDocId )
			assoc chNodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, chNode, true )
			if ( !chNodeClssifications.ok )
				continue;
			end
			Dynamic	cl
			if( taegetNodeId == 0 )
				for cl in chNodeClssifications.data
					if ( cl.pID == settings.FinanceInvoicesClassificationID )
						taegetNodeId = sourceDocId
						break
					end
				end
			end
		end
		assoc retVal = $Kpofin.Utils.mergeDocuments( prgCtx, ( taegetNodeId > 0 ) ? taegetNodeId : nodesList[1], nodesList )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
	end
end
