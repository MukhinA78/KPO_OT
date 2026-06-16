package KPOFIN::SearchResultsCmd

public object BulkUploadToSarchResult inherits SBROKER::SearchResultsCmd
	override	Boolean	fEnabled = true
	override	String	fName = "Bulk upload to search result"
	override	Boolean	fDataOnlyCommand = true
	
	override function Assoc PreExecute( Object prgCtx, Integer cacheID, Assoc data )
		
		Assoc			rtnVal, checkVal, cmdInfo
		Object			uSession = prgCtx.USession()
		
		rtnVal.ok = TRUE
		rtnVal.errMsg = ""
		rtnVal.apiError = ""
		rtnVal.location = Undefined
		
		cmdInfo.name = $Collections.fAuditEnum.fOP_CollectSearchResult
		// Get what user info we can at this point
		checkVal = $Collections.CollectionsUtils.GetAuditUserInfo( uSession, cmdInfo )
		
		if ( !checkVal.OK )
			rtnVal.ok = FALSE
			rtnVal.errMsg = checkVal.errMsg
			
			return rtnVal
		end
		
		// Set collection info
		checkVal = .GetCollectionInfo( cmdInfo )
		
		if ( !checkVal.OK )
			rtnVal.ok = FALSE
			rtnVal.errMsg = checkVal.errMsg
			
			return rtnVal
		end	
		
		//
		// Take this opportunity to delete data from the cache entry that we're not going to use downstream in:
		//
		// COLLECTIONS:WebNodeActions:SearchAddToCollection._SubclassExecute() and 
		// COLLECTIONS:NodeRequestHandler:StatusedCommands:CollectSearchResults2.Execute()
		//
		Assoc.Delete( data, 'dspOptsForm' )
		Assoc.Delete( data, 'indexTotalHits' )
		Assoc.Delete( data, 'nodeArray' )
		Assoc.Delete( data, 'template' )
		Assoc.Delete( data, 'totalHits' )
		
		// Insert collection info into the cache entry
		data.cmdinfo = cmdInfo
		
		// Update values stored in cache
		checkVal = $LLIApi.CacheUtil.Update( prgCtx, cacheID, data )
		
		if ( ! checkVal.ok )
			rtnVal.ok = FALSE
			rtnVal.errMsg = checkVal.errMsg
			rtnVal.apiError = checkVal.errMsg
			
			echo( Str.Format(	'%1.PreExecute: Failed to update LLCache entry %2', \
								.OSName, \
								cacheID ) )
		else
			
			rtnVal.location = Str.Format( "func=ll&objType=%1&objAction=BulkUploadToSearchResult&cacheID=%2", $TypeCollection, cacheID )
		end
		
		return rtnVal
	end

	// Package the collection info
	function Assoc GetCollectionInfo( Assoc cmdInfo )
	
		Assoc 	dest
		Assoc 	depart
		Assoc 	fromTo
		Assoc	retval
		
		depart.name = Undefined
		depart.id = Undefined
		
		dest.name = Undefined
		dest.id = Undefined
	
		fromTo.depart = depart
		fromTo.dest = dest
	
		cmdInfo.collections = fromTo
		
		retval.OK = true
		retval.ErrMsg = undefined
		retval.ApiError = undefined
		
		return retval
	
	end
end
