package PAWDATTRIBUTES::NodeCallbacks::Common

public object DocLinkInteger inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 
	override 	Boolean fEnabled = true;
	override	List fApplTypes = {144,136}
	
	override function Assoc CBCategoriesUpdatePost(Object dapiCtx, DAPINODE node, Assoc updateInfo, Dynamic context )
		
		Assoc rtnVal
		rtnVal.OK = true
		//if dapiCtx.fSession.Login.UserID == 1000
		//	return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		//end
		if( !( IsFeature( updateInfo, 'attrData' ) && IsFeature( updateInfo.attrData, 'fDefinitions' ) ) )
			return rtnVal
		end
		List catKeys = Assoc.Keys(  updateInfo.attrData.fDefinitions )
		if( Length( catKeys ) == 0 )
			return rtnVal
		end 
		Dynamic cat, attrDef
		for cat in catKeys
			for attrDef in updateInfo.attrData.fDefinitions.( cat ).Children
				if( attrDef.Type == $PAWDATTRIBUTES_DocumentLink_Integer_Attr ) // 641
					if( isFeature( attrDef, 'makeCrossLink' ) && attrDef.makeCrossLink )
						list values = updateInfo.attrData.fData.( cat ).Values[1].( attrDef.ID ).Values
						if( Length( Values ) > 0 )
							.makeCrossLink( dapiCtx.fPrgCtx, node.pID, values, cat, attrDef.ID )
						end
					end
				end
			end
		end
		return rtnVal
	end
	
	function Assoc makeCrossLink( object prgCtx, integer sourceNodeId, List targetNodeIds, list cat, integer attrId ) 
		integer targetNodeId
		integer i = 1, len = Length(  targetNodeIds )
		for ( i = 1; i<=len; i+=1)
			targetNodeId = targetNodeIds[ i ]
			if( !isDefined( targetNodeId ) )
				continue;
			end
			DAPINODE targetNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( targetNodeId ) )
			Dynamic llnode			
			if( targetNode && IsNotError( targetNode ) )
				llnode = $LLIAPI.LLNodeSubsystem.GetItem( targetNode.pSubType )
				if( isError( llnode ) )
					string err = Error.ErrorToString( llnode )
					return  Assoc{ "ok":false, "errMsg": err}
				end
				Assoc targetNodeData = llnode.NodeCategoriesGet( targetNode )
				if( !targetNodeData.ok )
					return  Assoc{ "ok":false, "errMsg":targetNodeData.errMsg }
				end
				
				List	targetNodeLinkAttrValues
				if( isFeature( targetNodeData, 'AttrData' ) \
					&& isFeature( targetNodeData.AttrData, 'fDefinitions' ) \
					&& isFeature( targetNodeData.AttrData.fDefinitions, cat ) )
					
					if( isFeature( targetNodeData.AttrData.fData.( cat ).Values[1], attrId ) )
						targetNodeLinkAttrValues = targetNodeData.AttrData.fData.( cat ).Values[1].( attrId ).Values
						Assoc chValuesData = .changeCrossValues( targetNodeLinkAttrValues, sourceNodeId )
						if( chValuesData.ok )
							targetNodeData.AttrData.fData.( cat ).Values[1].( attrId ).Values = chValuesData.values
							llnode.NodeCategoriesUpdate ( targetNode, targetNodeData.AttrData )
						end
					end
				end
			end
		end
		return Assoc{"ok":true}
	end
	
	function Assoc changeCrossValues( list targetValues, integer sourceNodeId )
		Assoc ret
		// If target hav't values
		if( Length( targetValues ) == 0 || ( Length( targetValues ) == 1 && targetValues[1] == undefined ) )
			// Then just add the value.
			ret = Assoc{ "ok":true, "values":{ sourceNodeId } }
		end
		
		if( ( sourceNodeId in targetValues ) >= 1 )
			// If there is already value, do nothing.
			ret = Assoc{ "ok":false }
		else
			// If at least one of the values is undefined, then replace it.
			boolean changed = false
			integer i = 1
			for( i = 1; i<=Length( targetValues ); i+=1 )
				if( targetValues[ i ] == undefined )
					targetValues[ i ] = sourceNodeId
					changed = true
					break
				end
			end
			// If all values are defined, then add a new one.
			if( !changed )
				targetValues = list.setAdd( targetValues, sourceNodeId )
			end
			
			ret = Assoc{ "ok":true, "values":targetValues }
		end
		return ret
	end
end