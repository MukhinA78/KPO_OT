package PAWDATTRIBUTES::RequestHandlers

public object fillAttrsSAPDD inherits WEBDSP::RequestHandler
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fFuncPrefix = 'pawdattributesna'
	override	List	fPrototype = { 
		{ 'objID', IntegerType, 'objID', FALSE }, \
		{ 'nextURL', StringType, 'nextURL', FALSE, "" } \
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record			r )
		
		Assoc	ret = Assoc{ "ok":true, "errMsg":"" }
		Dynamic llparentnode, \
				llnode, \
				parentNodeData, \
				parentData, \
				parentDefinitions, \
				nodeData, \
				key, \
				prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Boolean		go = true
		Integer		nodeVersion = 1
		DAPINODE	parentnode, node
		.fError = undefined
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
			// http://ot-kpo-cs-dev1.hummingbird.ru/otcs/cs.exe?func=pawdattributesna.fillAttrsSAPDD&objid=2703683
			nodeVersion = node.pVERSIONNUM
			parentnode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, math.abs( node.pPARENTID ) ) 
			if( isError( parentnode ) )
				 go = false
				 ret = Assoc{ "ok":false, "errMsg":"Can't get parent node by ID = " + Str.String( r.objID ) }
			end
		end
		if( go )
			llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType ) 
			if( IsError( llnode ) )
			go = false
			ret = Assoc{"ok":false, "errMsg":"Can't get llnode node by ID = " + Str.String( r.objID ) }
			end
		end
		if( go )
			
			llparentnode = $LLIApi.LLNodeSubsystem.GetItem( parentnode.pSubType ) 
			if( IsError( llparentnode ) )
				go = false
				ret = Assoc{"ok":false, "errMsg":"Can't get llnode node by ID = " + Str.String( parentnode.pID ) }
			end
		end
		if( go )
			if ( nodeVersion <= 1 )
				parentNodeData = llparentnode.NodeCategoriesGet( parentnode )
				
				if ( parentNodeData.ok == FALSE )
					
					ret.errMsg = parentNodeData.errMsg
					.fError = ret.errMsg
					return undefined
				end
				
				parentData = parentNodeData.attrData.fData 
				parentDefinitions = parentNodeData.attrData.fDefinitions
				
				$Kernel.SystemPreferences.AddPref( 'AttrRequiredValue', 'Required_144', "FALSE" )
				
				nodeData = llnode.NodeCategoriesGet( node )
				
				if ( nodeData.ok == FALSE )
					
					ret.errMsg = nodeData.errMsg
					.fError = ret.errMsg
					return undefined
				end
				
				for key in Assoc.Keys( parentData )
					if( !isFeature( parentData.( key ), "NonInherit" ) )
							nodeData.attrData.fData.( key ) =parentData.( key )
							nodeData.attrData.fDefinitions.( key ) = parentDefinitions.( key )
					end
				end
				
				Dynamic rett = llnode.NodeCategoriesUpdate( node, nodeData.attrData )
				
				if ( rett.ok == FALSE )
					
					ret.errMsg = rett.errMsg
					.fError = ret.errMsg
					return undefined
				end
				
				$Kernel.SystemPreferences.AddPref( 'AttrRequiredValue', 'Required_144', "TRUE" )
				
				.fLocation =	r.SCRIPT_NAME + 
								"?func=otsapgui.ll&objId=" + 
								Str.String( r.objID ) + 
								"&objAction=attrvaluesedit&version=" + 
								Str.String( nodeVersion ) + "&nextURL="+ Web.Escape( r.SCRIPT_NAME + "?func=" + "otsapgui.PopupCloser" )
								
				/*.fLocation =	r.SCRIPT_NAME + "?func=otsapgui.GenericPopup&URL=" + Web.Escape( "?func=otsapgui.ll&objId="+ Str.String( r.objID ) + "&objAction=attrvaluesedit&version=" + Str.String( nodeVersion ) + "&nextURL=" )*/ 
				
				ret.errMsg = undefined	
			else
				.fLocation =	r.SCRIPT_NAME + 
								"?func=otsapgui.ll&objId=" + 
								Str.String( r.objID ) + 
								"&objAction=attrvaluesedit&version=" + 
								Str.String( nodeVersion ) + "&nextURL="+ Web.Escape( r.SCRIPT_NAME + "?func=" + "otsapgui.PopupCloser" )
								
				ret.errMsg = undefined
			end
		end
		
		.fError = ret.errMsg
		return undefined
	end

end