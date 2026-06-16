package KPOINTEGRATIONS::NodeCallbacks::RegulatorySafety

public object Create inherits KPOINTEGRATIONS::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144}	//Document, e-mail
	
	override function Assoc CBCreate(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Assoc		createInfo,\
			Dynamic		context )
			
		object		prgCtx = dapiCtx.fPrgCtx
		Dynamic		settings	=	$KPOINTEGRATIONS.RegulatorySafetyUtils.getSettings( prgCtx )
		integer		CategoryID
		if( isNotError( settings )\
			&& isDefined( settings )\
			&& isFeature( settings, "RegulatorySafetyCategoryID")\
			&& isDefined( settings.RegulatorySafetyCategoryID ) )
			
			CategoryID = settings.RegulatorySafetyCategoryID
		else
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		Dynamic attrData = .getCreatedAttrData(prgCtx, createInfo)
		
		if IsUndefined(attrData)
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		List tmpCat
		Boolean catExists = false
		for tmpCat in Assoc.Keys(attrData.fData)
			if CategoryID == tmpCat[1]
				catExists = true
				break
			end
		end
		if( !catExists)
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		assoc removeVers = $PAWDATTRIBUTES.Utils.getAttrValue(
						prgCtx,
						node.pID, CategoryID,
						settings.DummyAttributeID )
		if( removeVers.ok && removeVers.value[1] == 1 )
			
			DAPIVersion		oldVer = DAPI.GetVersion( node, 1 )
			DAPI.DeleteVersion( oldVer )
			object llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			assoc dstCatsData = llNode.NodeCategoriesGet( node )
			dstCatsData.attrData.AttrGroupAdd( CategoryID )
			dstCatsData.attrData.fData.( tmpCat ) = attrData.fData.( tmpCat )
			assoc res = llNode.NodeCategoriesUpdate( node, dstCatsData.attrData )
			if( !res.ok )
				return assoc{"ok" : false, "errMsg" : res.errMsg, "apiError" : "" }
			end
		end
		
		
		return assoc{"ok":true,"errMsg":"","apiError":""}
	end
	
	function Dynamic getCreatedAttrData(Object prgCtx, Assoc createInfo)
		if( isFeature( createInfo, 'request') && IsFeature(createInfo.request, "categoryFrame"))
			return createInfo.request.categoryFrame	
		elseif( isFeature( createInfo, 'request') \
					&& createInfo.request.HTTP_USER_AGENT	== 'Enterprise Connect' \
					&& IsFeature(createInfo, 'attrCacheID'))
			Assoc	attrCache = $LLIApi.CacheUtil.Load( prgCtx, createInfo.attrCacheID )
			if (attrCache.ok)
					return attrCache.objectValue
			else
					return Undefined
			end
		else
			return Undefined
		end
	end
end
