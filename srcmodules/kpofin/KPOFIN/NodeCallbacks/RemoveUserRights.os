package KPOFIN::NodeCallbacks

public object RemoveUserRights inherits KPOFIN::NodeCallbacks::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = { 144, 136 }
	
	override function Assoc CBCreate(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			createInfo,\
		Dynamic			context )
		
		Object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		dynamic settings = $KPOFIN.Utils.getSettings( prgCtx )
		if( isUndefined( settings ) || isError( settings ) )
			return assoc{ "ok" : true, "errMsg" : "", "apiError" : "" }
		end
		
		
		if !(	isFeature( createInfo, 'AttrDataObj' ) && isDefined( createInfo.AttrDataObj ) &&
				isFeature( createInfo.AttrDataObj, 'fData' ) && isDefined( createInfo.AttrDataObj.fData )
		)
			return assoc{ "ok" : true, "errMsg" : "", "apiError" : "" }
		end
		
		list cKeys = Assoc.Keys( createInfo.request.fData )
		integer i = 1
		boolean found = false
		for( i = 1; i <= length( cKeys ); i+=1 )
			if( cKeys[ i ][ 1 ] != settings.categoryID )
				found = true
				break
			end
		end
		
		if( !found )
			return assoc{ "ok" : true, "errMsg" : "", "apiError" : "" }
		else
			Object	llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			Assoc right
			for right in llnode.NodeRightsGet(node).Rights
				if(right.PermType == DAPI.PERMTYPE_USER )
					if(right.RightID > 0)
						llnode.NodeRightRemove( node, DAPI.PERMTYPE_USER )
					end
					break
				end
			end
		end
		
		return assoc{ "ok" : true, "errMsg" : "", "apiError" : "" }
	end
	
	function Assoc Test()
		
		Object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, 8877139 )
		
		
		Object		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		llnode.NodeRightRemove( node, DAPI.PERMTYPE_USER )
		
		return assoc{ "ok" : true, "errMsg" : "", "apiError" : "" }
	end
end
