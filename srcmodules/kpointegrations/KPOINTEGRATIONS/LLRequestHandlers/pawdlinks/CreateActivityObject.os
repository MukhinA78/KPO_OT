package KPOINTEGRATIONS::LLRequestHandlers::pawdlinks

public object CreateActivityObject inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#

	override	Boolean	fEnabled = true
	override	String	fFuncPrefix = 'Pawdlinks'
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		Boolean		ok = true, isDoc = false
		Assoc		clssif
		Dynamic		dNodeDest, cl, settings
		String		errMsg
		Integer		destid, retID, multilingCommentsCacheID
		
		settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDLINKS', 'PAWDLINKSSETTINGS' )
		
		if IsError( settings ) || !IsDefined( settings )
			ok = FALSE
			errMsg = [PAWDLINKS.CannotGetSettings]
		else
			if !IsFeature( settings, 'classForDoc' )
				ok = FALSE
				errMsg = [PAWDLINKS.CannotGetSettings]
			end
		end	
		
		if( ok == TRUE )
			if IsFeature( request, 'destid' )
				destid = Str.StringToInteger( request.destid )
				if isError( destid ) || !isDefined( destid )
					ok = FALSE
					errMsg = [PAWDLINKS.CannotGetDestinationActivityNodeId]
				end 
			else
				ok = FALSE
				errMsg = [PAWDLINKS.CannotGetDestinationActivityNodeId]
			end
		end
		
		if( ok == TRUE )
			if IsFeature( request, 'retID' )
				retID = Str.StringToInteger( request.retID )
				if isError( retID ) || !isDefined( retID )
					ok = FALSE
					errMsg = [PAWDLINKS.CannotGetReturnActivityNodeId]
				end 
			else
				ok = FALSE
				errMsg = [PAWDLINKS.CannotGetReturnActivityNodeId]
			end
		end
		
		if( ok == TRUE )
			
			dNodeDest = DAPI.GetNodeByID( prgCtx.fDSession.fSession, destid )
			if !isError( dNodeDest ) && isDefined( dNodeDest )
				clssif = $Doctemplates.Util.GetClassifications( prgCtx, dNodeDest, TRUE )
				if ( clssif.ok )
					for cl in clssif.data
						if ( cl.pID == settings.classForDoc )
							isDoc = TRUE
						end
					end
				else
					ok = FALSE
					errMsg = clssif.errMsg
				end
			else
			
				ok = FALSE
				errMsg = [PAWDLINKS.CannotGetDestinationActivityNodeId]
			end
		end
		
		//add multilingual comment to cache, need for pre-filling comment in wizard
		if( ok == TRUE )
			Dynamic res
			res = $LLIApi.LanguagePkg.GetMultilingualComments(prgCtx, retID)
			if res.ok
				Dynamic comments = res.comments
				res = $LLIApi.CacheUtil.New(prgCtx, comments, 100)
				if res.ok
					multilingCommentsCacheID  = res.objectID
					//Assoc reqAssoc = Assoc.FromRecord(request)
					//reqAssoc.multilingCommentsCacheID = multilingCommentsCacheID
					//request = Assoc.ToRecord(reqAssoc)
				end
			end
		end
		
		if( ok == TRUE )
			
			String nUrl
			nUrl = Str.Format( '%2?func=ll&objId=%1&objAction=browse&actLink=true&relActId=%3', destid, request.SCRIPT_NAME, retID )
			nUrl = Web.EncodeForURL( nUrl )
			
			if ( isDoc == FALSE )
				.fLocation = Str.Format( '%3?func=ll&objType=136&objAction=create&parentId=%1&nextURL=%2', destid, nUrl, request.SCRIPT_NAME )
			else
				.fLocation = Str.Format( '%3?func=ll&objType=144&objAction=create&parentId=%1&nextURL=%2', destid, nUrl, request.SCRIPT_NAME )
			end
			//add multilingual comment to cache, need for pre-filling comment in wizard
			if IsDefined(multilingCommentsCacheID) && multilingCommentsCacheID > 0
				.fLocation = .fLocation + "&multilingCommentsCacheID=" + Str.String(multilingCommentsCacheID)
			end
		end
		
		if( ok == FALSE )
			.fError = errMsg
		end
		return Undefined
	end
end
