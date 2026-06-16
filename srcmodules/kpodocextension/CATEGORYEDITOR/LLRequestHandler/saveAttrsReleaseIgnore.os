package CATEGORYEDITOR::LLRequestHandler

public Object saveAttrsReleaseIgnore inherits CATEGORYEDITOR::LLRequestHandler::LLRequestHandler
	
	override	List fPrototype =\
		{\
			{ "nodeID", IntegerType, "nodeID", false } \
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx = .PrgSession()
		
		dynamic  node = DAPI.GetNodeByID( prgCtx.DapiSess(), r.nodeID )
		if( isError( node ) )
			return .err( ctxOut, str.format( "RH::saveAttrs[ GetNodeByID ] Error: ( %1 )", Error.ErrorToString( node ) ) )
		end
		
		dynamic attrs = Web.FromJSON( r.attrs )
		if( isError( attrs ) )
			return .err( ctxOut, str.format( "RH::saveAttrs[ Perse JSON ] Error: ( %1 )", Error.ErrorToString( attrs ) ) )
		end
		if( !isDefined( attrs ) || length( attrs ) <= 0 )
			return .ok( ctxOut )
		end
		list catKey = attrs[ 1 ].categoryKey
		object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		assoc nodeData = llnode.NodeCategoriesGet( node )
		Dynamic  attr, _attr, __attr, attrData = nodeData.attrData
		
		for attr in attrData.fData.( catKey ).Values[ 1 ]
			for _attr in attrs
				if( attr.ID == _attr.ID )
					attr.values = _attr.values
					for __attr in attrData.fDefinitions.( catKey ).Children
						if( __attr.ID == _attr.ID && __attr.Type == 630 )
							attr.values[1] = Date.StringToDate( attr.values[1], "%Y-%m-%dT%H:%M:%S" )
						end
					end
				end
				
			end
		end
		
		boolean isRelease = false
		if (node.pEXATT1 == "R")
			isRelease = true
			node.pEXATT1= ""
			llNode.NodeUpdate(node)
		end
		assoc res = llNode.NodeCategoriesUpdate( node, attrData )
		if (isRelease)
			String updateSqlScript = str.format("update DTreeCore set ExAtt1='R' where DataID=%1", node.pID)
			$SSCOMMON.Utils.execSQL( prgCtx, this, updateSqlScript )
		end
		if !res.ok
			return .err( ctxOut, str.format( "RH::saveAttrs[ NodeCategoriesUpdate ] Error: ( %1 )",res.errMsg ) )
		end
		return .ok( ctxOut )
	end
	
end
