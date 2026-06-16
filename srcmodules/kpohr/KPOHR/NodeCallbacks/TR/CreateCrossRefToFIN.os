package KPOHR::NodeCallbacks::TR

public object CreateCrossRefToFIN inherits KPOHR::NodeCallbacks
	
	override	Boolean	fEnabled = false
	override	List	fSubTypes = {144}
	
	override function Assoc CBCreate(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Assoc		createInfo,\
			Dynamic		context )
		
		//Object orignPrgCtx = dapiCtx.fPrgCtx
		Object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'TRSettings' )
		if( isUndefined( settings ) || isError( settings ) )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		boolean firstCheck = true
		if !(	isFeature( createInfo, 'request' ) && isDefined( createInfo.request ) &&
				isFeature( createInfo.request, 'AttrSet' ) && isDefined( createInfo.request.AttrSet )
		)
			
			firstCheck = false
		end
		
		if( firstCheck == true && createInfo.request.AttrSet[ 1 ] != settings.categoryID )
			firstCheck = false
		end
		
		if( !firstCheck )
			
			if !(	isFeature( createInfo, 'AttrDataObj' ) && isDefined( createInfo.AttrDataObj ) &&
					isFeature( createInfo.AttrDataObj, 'fData' ) && isDefined( createInfo.AttrDataObj.fData )
			)
				return assoc{ "ok" : true, "errMsg" : "" }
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
				return assoc{ "ok" : true, "errMsg" : "" }
			end
		end
		
		assoc refValueData = $PAWDATTRIBUTES.Utils.getAttrValue(
				prgCtx, 
				node.pID, settings.categoryID,
				settings.requestIDAttr )
		
		string referenceValue
		if!( refValueData.ok && refValueData.value[ 1 ] != undefined )
			return assoc{ "ok":true, "errMsg": "" }
		end
		referenceValue = refValueData.value[ 1 ]
		dapinode parent = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pParentID )
		$KPOHR.TRUtils.CreateShortcutInvoiceInTr( prgCtx, parent, referenceValue )
		return assoc{ "ok":true, "errMsg": "" }
	end
	
	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		Object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'TRSettings' )
		if( isUndefined( settings ) || isError( settings ) )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		object	llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		assoc	nodeData = llnode.NodeCategoriesGet( node )
		
		list	attrKeys = assoc.keys( nodeData.AttrData.fData )
		dynamic key
		boolean go = false
		for key in attrKeys
			if( key[ 1 ] == settings.categoryID )
				go = true
			end
		end
		if( !go )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		assoc refValueData = $PAWDATTRIBUTES.Utils.getAttrValue(
				prgCtx, 
				node.pID, settings.categoryID,
				settings.requestIDAttr )
		string referenceValue
		if!( refValueData.ok && refValueData.value[ 1 ] != undefined )
			return assoc{ "ok":true, "errMsg": "" }
		end
		referenceValue = refValueData.value[ 1 ]
		dapinode parent = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pParentID )
		$KPOHR.TRUtils.CreateShortcutTrInInvoice( prgCtx, parent, referenceValue )
		
		return assoc{ "ok":true, "errMsg": "" }
	end
end