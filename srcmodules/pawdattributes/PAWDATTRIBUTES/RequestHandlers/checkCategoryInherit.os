package PAWDATTRIBUTES::RequestHandlers

public object checkCategoryInherit inherits WEBDSP::RequestHandler
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fFuncPrefix = 'pawdattributesna'
	override	List	fPrototype = { 
		{ 'objID', IntegerType, 'objID', FALSE } \
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Assoc		ret = Assoc{ "ok":true, "errMsg":"" }
		Dynamic 	webparentnode, \
					llparentnode, \
					webnode, \
					llnode, \
					parentNodeData, \
					parentData, \
					key, \
					prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Boolean		go = true
		DAPINODE	parentnode, node
		if( !isFeature( r, 'objID' ) )
			go = false
			ret = Assoc{ "ok":false, "errMsg":"Request does not contain a parameter ""objID""" }
		end
		if( go )
			node = DAPI.GetNodeByID( prgCtx.fDSession.fSession, r.objID )
			if( isError( node ) )
				go = false
				ret = Assoc{ "ok":false, "errMsg":"Can't get node by ID = " + Str.String( r.objID ) }
			end
		end
		if( go )
			//parentnode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, node.pPARENTID )
			parentnode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, Math.Abs(node.pPARENTID) ) // voropaevm 20180120
			if( isError( parentnode ) )
				go = false
				ret = Assoc{ "ok":false, "errMsg":"Can't get parent node by ID = " + Str.String( r.objID ) }
			end
		end
		if( go )
			webnode = $WebNode.WebNodes.GetItem( node.pSubType )
			if( IsNotError( webnode ) )
				llnode = webnode.LLNode()
				if( IsError( llnode ) )
					go = false
					ret = Assoc{"ok":false, "errMsg":"Can't get llnode node by ID = " + Str.String( r.objID ) };
				end
			else
				go = false
				ret = Assoc{"ok":false, "errMsg":"Can't get webnode node by ID = " + Str.String( r.objID ) }
			end
		end
		if( go )
			webparentnode = $WebNode.WebNodes.GetItem( parentnode.pSubType )
			if( IsNotError( webparentnode ) )
				llparentnode = webparentnode.LLNode()
				if( IsError( llparentnode ) )
					go = false
					ret = Assoc{"ok":false, "errMsg":"Can't get llnode node by ID = " + Str.String( parentnode.pID ) };
				end
			else
				go = false
				ret = Assoc{"ok":false, "errMsg":"Can't get webnode node by ID = " + Str.String( parentnode.pID ) }
			end
		end
		if( go )
			parentNodeData = llparentnode.NodeCategoriesGet( parentnode )
			parentData = parentNodeData.attrData.fData 
			Integer count = 0
			for key in Assoc.Keys( parentData )
				if( isFeature( parentData.( key ), "NonInherit" ) )
					count += 1
				end
			end
			Integer L = Length( Assoc.Keys( parentData ) )
			if( count != L )
				ret = Assoc{"ok":true, "inherit": true, "errMsg":"" }
			else
				ret = Assoc{"ok":true, "inherit": false, "errMsg":"" }
			end
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
	end
end
