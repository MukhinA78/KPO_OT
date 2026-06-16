package PAWDATTRIBUTES::LLRequestHandlers

public object getDisplayedValueForDocLinkAttr inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	List	fPrototype = { 
		{ 'nodeId', IntegerType, 'nodeId', FALSE },
		{ 'sourceNodeId', IntegerType, 'sourceNodeId', FALSE },
		{ 'categoryid', IntegerType, 'categoryid', FALSE },
		{ 'attributeid', IntegerType, 'attributeid', FALSE },
		{ 'defaultName', StringTYpe, 'defaultName', FALSE }
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		llnode, prgCtx	= .PrgSession()
		
		Assoc		nodeData, ret		= Assoc{"ok":true, "data":r.defaultName}
		Dynamic		def
		DAPINODE	node		= DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.nodeId )
		DAPINODE	sourceNode	= DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, ( r.sourceNodeId > 0 ) ? r.sourceNodeId : r.nodeId )
		boolean 	ok =false
		if( isNotError( node ) && isNotError( sourceNode ) )
			llnode = $LLIAPI.LLNodeSubsystem.GetItem( sourceNode.pSubType )
			nodeData = llnode.NodeCategoriesGet( sourceNode )
		 	if( nodeData.ok )
		 		for def in nodeData.AttrData.AttrGroupList()
		 			if( def[1] == r.categoryid )
		 				ok = true;
		 				break
		 			end
		 		end
		 		if( ok )
		 			ok = false
		 			for def in nodeData.AttrData.fDefinitions.(def).Children
		 				if( def.ID == r.attributeid )
		 					ok = true;
		 					break
		 				end
		 			end
		 		end
		 		if( ok )
		 			string retValue = $PAWDATTRIBUTES.Utils.getDisplayDataForDocLinkAttr( prgCtx, def, node )
			 		ret		= Assoc{ "ok" : true, "data" : retValue }
		 		end
		 	end
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end