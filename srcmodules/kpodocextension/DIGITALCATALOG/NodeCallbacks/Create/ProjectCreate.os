package DIGITALCATALOG::NodeCallbacks::Create

public Object ProjectCreate inherits DIGITALCATALOG::NodeCallbacks::NodeCallbacks

	override	List	fSubTypes = {136}
	override	Boolean	fEnabled = true
	
	
	override function Assoc CBCreatePre(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			createInfo,\
		Dynamic			context )
		
		//Set permissions
		Object	prgCtx =  dapiCtx.fPrgCtx
				//, admPrgCtx = $sscommon.Utils.getAdminPrgCtx()
		dynamic cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if( isUndefined( cs ) || isError( cs ) )
			return assoc{ "ok" : true, "errMsg" : "" }
		end
		
		if !IsFeature( cs, 'MDRGeniralID' ) || IsUnDefined( cs.MDRGeniralID )
			
			return assoc{ "ok" : true, "errMsg" : "" }
		end
		
		if !(	isFeature( createInfo, 'request' ) && isDefined( createInfo.request ) &&
				isFeature( createInfo.request, 'AttrSet' ) && isDefined( createInfo.request.AttrSet )
		)
			
			return assoc{ "ok" : true, "errMsg" : "" }
		end
		
		if( createInfo.request.AttrSet[ 1 ] != cs.MDRGeniralID )
			return assoc{ "ok" : true, "errMsg" : "" }
		end
		
		// add Additional Categories
		
		integer extTemplateID = cs.MDRCompaundTemplateExtID
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem( 136 )
		dapinode extNode = DAPI.GetNodeById( dapiCtx.fSession, DAPI.BY_DATAID, extTemplateID )
		assoc	extNodeData = llnode.NodeCategoriesGet( extNode ),
				nodeData = llnode.NodeCategoriesGet( node )
		list extAttrKeys = assoc.keys( extNodeData.AttrData.fData )
		dynamic key 
		nodeData.attrData.AttrGroupAdd( cs.MDRGeniralID )
		for key in extAttrKeys
			nodeData.attrData.AttrGroupAdd( key[ 1 ] )
		end
		
		assoc checkVal = $LLIApi.CacheUtil.Load( prgCtx, createInfo.attrCacheID )
		if( !checkVal.ok )
			return assoc{ "ok" : false, "errMsg" : "Error Read Cache : " + checkVal.errMsg }
		end
		dynamic cacheData = checkVal.ObjectValue
		list keys = assoc.keys( cacheData.fData )
		nodeData.attrData.fData.( keys[ 1 ] ) = cacheData.fData.(  keys[ 1 ] )
		cacheData.fData = nodeData.attrData.fData
		cacheData.fDefinitions = nodeData.attrData.fDefinitions
		checkVal = $LLIApi.CacheUtil.Update( prgCtx,  createInfo.attrCacheID, cacheData )
		
		return assoc{ "ok" : true, "errMsg" : "" }
	end
end