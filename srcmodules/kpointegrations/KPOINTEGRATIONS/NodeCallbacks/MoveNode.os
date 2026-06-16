package KPOINTEGRATIONS::NodeCallbacks

public object MoveNode inherits KPOINTEGRATIONS::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144, 749}	//Document, e-mail
	
	override function Assoc CBCategoriesUpdatePost( Object dapiCtx, DAPINODE node, Assoc updateInfo, Dynamic context )
		
		Assoc		rtnVal	
		Dynamic		apiError
		String		errMsg	
		
		Boolean		ok		 = TRUE
		
		echo("*******  KPOINTEGRATIONS CBCategoriesUpdatePost  ******")
		
		Dynamic res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		res = ._getSettings(prgCtx)
		if !res.ok
			rtnVal.OK = true
			rtnVal.ErrMsg = res.errMsg
			rtnVal.ApiError = apiError
			return rtnVal
		end
		RecArray settings = res.data
		
		Boolean go = false
		
		//check
		res = ._getParents(prgCtx, node.pID)
		if !res.ok
			rtnVal.OK = false
			rtnVal.ErrMsg = res.errMsg
			rtnVal.ApiError = apiError
			return rtnVal
		end
		Integer parentID
		RecArray localSettings = RecArray.Create( RecArray.FieldNames(settings))
		Record rec
		for parentID in res.data
			if parentID in RecArray.ColumnToList(settings, "RootID")
				go = true
				break
			end
		end
		
		for rec in settings
			if rec.RootID in res.data
				go = true
				RecArray.AddRecord(localSettings, RecArray.GetRecord(rec))
			end
		end
		if ( go )
			
			res = $KPOINTEGRATIONS.Utils.MoveNodeJOC(dapiCtx, node, localSettings, updateInfo.attrData)
			if !res.ok
				rtnVal.OK = false
				rtnVal.ErrMsg = res.errMsg
				rtnVal.ApiError = apiError
				return rtnVal
			end
		end
		
		if ( IsUndefined( rtnVal.OK ) )
			
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			
		end
		
		return rtnVal
		
	end
	
	override function Assoc CBCreate( Object dapiCtx, DAPINODE node, Assoc createInfo, Dynamic context )
		
		Assoc		rtnVal	
		Dynamic		apiError
		String		errMsg	
		
		Boolean		ok		 = TRUE
		
		echo("*******  KPOINTEGRATIONS CBCreate  ******")
		
		Dynamic res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		res = ._getSettings(prgCtx)
		if !res.ok
			rtnVal.OK = true
			rtnVal.ErrMsg = res.errMsg
			rtnVal.ApiError = apiError
			return rtnVal
		end
		RecArray settings = res.data
		
		Boolean go = false
		
		//check
		res = ._getParents(prgCtx, node.pID)
		if !res.ok
			rtnVal.OK = false
			rtnVal.ErrMsg = res.errMsg
			rtnVal.ApiError = apiError
			return rtnVal
		end
		Integer parentID
		RecArray localSettings = RecArray.Create( RecArray.FieldNames(settings))
		Record rec
		for parentID in res.data
			if parentID in RecArray.ColumnToList(settings, "RootID")
				go = true
				break
			end
		end
		
		for rec in settings
			if rec.RootID in res.data
				go = true
				RecArray.AddRecord(localSettings, RecArray.GetRecord(rec))
			end
		end
		if ( go )
		
			if( isFeature( createInfo, 'request') && IsFeature(createInfo.request, "categoryFrame"))
				res = $KPOINTEGRATIONS.Utils.MoveNodeJOC(dapiCtx, node, localSettings, createInfo.request.categoryFrame)
				if !res.ok
					rtnVal.OK = false
					rtnVal.ErrMsg = res.errMsg
					rtnVal.ApiError = apiError
					return rtnVal
				end
			elseif( isFeature( createInfo, 'request') \
					&& createInfo.request.HTTP_USER_AGENT	== 'Enterprise Connect' \
					&& IsFeature(createInfo, 'attrCacheID'))
				Assoc	attrCache = $LLIApi.CacheUtil.Load( prgCtx, createInfo.attrCacheID )
				if (attrCache.ok)
					res = $KPOINTEGRATIONS.Utils.MoveNodeJOC(dapiCtx, node, localSettings, attrCache.objectValue)
					if !res.ok
						rtnVal.OK = false
						rtnVal.ErrMsg = res.errMsg
						rtnVal.ApiError = apiError
						return rtnVal
					end
				end
			else
				rtnVal.ok = true
				rtnVal.errMsg = Undefined
				rtnVal.apiError = apiError
				return rtnVal
			end
		end
		
		if ( IsUndefined( rtnVal.OK ) )
			
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			
		end
		
		//save uid for redirect to new file location
		if( isFeature( createInfo.request, 'nextURL') )  
			String nextURL = Web.DecodeForURL(createInfo.request.nextURL)
			if IsDefined(Str.LocateI(nextURL, "JOCRedirect"))
				String key = Str.Elements(nextURL, "=")[-1]
				$KPOINTEGRATIONS.Utils.fCacheForJocRedirect.(key) = "/otcs/llisapi.dll?func=ll&objId=" + Str.String(node.pPARENTID) + "&objAction=browse&viewType=1"
			end
		end
		
		return rtnVal
		
	end
	
	function Assoc _getSettings(prgCtx)
		Assoc retVal
		String selectStmt = "select * from KPOFolderOrganizeSettings order by RootID, Level" 
		Dynamic res
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, selectStmt)
		
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg
			return RetVal
		end
		if Length(res.data) == 0
			retVal.ok = false
			retVal.errMsg = "No settings in KPOFolderOrganizeSettings table"
			return RetVal
		end
		
		retVal.ok = true
		retVal.errMsg = Undefined
		retVal.data = res.data
		return retVal
	end
	
	function Assoc _getParents(Object prgCtx, Integer dataID)
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined, "data":{}}
		
		String stmt = "select AncestorID from DTreeAncestors where DataID = " + Str.String(dataID)
		Dynamic res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
		
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg
			return RetVal
		end
		if Length(res.data) == 0
			retVal.ok = false
			retVal.errMsg = "Cant find parent nodes"
			return RetVal
		end
		retVal.data = RecArray.ColumnToList(res.data, "AncestorID")
		return retVal
	end

end
