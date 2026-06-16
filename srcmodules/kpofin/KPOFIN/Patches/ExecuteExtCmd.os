package KPOFIN::Patches

public object ExecuteExtCmd inherits WEBSBROKER::SBrokerRequestHandler::ExecuteExtCmd

	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )

		/*
		 * Patched by KPOFIN
		 * add parentID param in data object
		 */
		Assoc 		hit
		Assoc		result
		Assoc		statusObj
		Assoc 		checkVal
		Assoc 		data
		Dynamic		status
		String		nextURL
		List 		hitIDList
		List 		newSearchResults
		List 		e
		String 		element
		Integer 	hitID
		Integer		cacheId
		Integer		i
		Object 		obj
		Object 		webNode

		Object		prgCtx = .PrgSession()
		RecArray	nodeArray = RecArray.Create( { "Img", "Status", "InProcess", "Name", "NodeId", "Error" } )
		String		url = .Url()
		Integer		maxCacheReadRetry = 5


		// Retrieve the search results operation
		obj = $SBroker.SearchResultsCmdSubsystem.GetItem( r.extResultsAction )

		if ( IsUndefined( obj ) || IsError( obj ) )

			.fError = Str.Format( [WEBSBROKER_ERRMSG.UnrecognizedSearchResultAction1], r.extResultsAction )

			return Undefined

		end

		// First we need to get the data from the search cache 
		e = Str.Elements ( r.objects, '|' )

		for element in e

			hitID = Str.StringToInteger( element )

			if ( IsDefined( hitID ) && IsNotError( hitID ) )

				hitIDList = { @hitIDList, hitID }

			end

		end

		// Retry cache reads in case placeholder delayed LLCache entry is encountered (SFWK-2628)

		for i = 1 to maxCacheReadRetry

			// Load up the search results from the cache.  Hopefully, they have not expired the cache.
			checkVal = $LLIApi.CacheUtil.Load( prgCtx, r.cacheID )

			if ( checkVal.ok )

				data = checkVal.ObjectValue

				if ( IsDefined( data ) && \
						 IsDefined( data.dspOptsForm ) && \
						 IsDefined( data.indexTotalHits ) && \
						 IsDefined( data.template ) && \
						 IsDefined( data.totalHits ) && \
						 IsDefined( data.startAt ) )

					statusObj.dspOptsForm = data.dspOptsForm
					statusObj.indexTotalHits = data.indexTotalHits
					statusObj.template = data.template
					statusObj.totalHits = data.totalHits
					statusObj.startAt = data.startAt
					
					// ***** KPOFIN PATCH start
					if IsFeature(data, "parentID")
						statusObj.parentID = data.parentID
					end
					// ***** KPOFIN PATCH end
			
					break

				else

					// Placeholder cache entry - try again
					echo( Str.Format( '%1.Execute: Warning placeholder LLCache entry encountered (attempt: %2)',\
										  OS.Name( this ),\
										  i ) )

					if ( i == maxCacheReadRetry )

						.fError = [WebSBroker_ErrMsg.ThisOperationCannotYetBePerformedBecauseTheSearchResultsCacheIsNotReady_etc]

					else

						AdminService.Sleep( 1000 )

					end

				end

			else

				// There is no entry for this cacheID - stop immediately
				echo( Str.Format( '%1.Execute: Error loading LLCache entry: %2',\
									  OS.Name( this ),\
									  r.cacheID ) )

				.fError = [WebSBroker_ErrMsg.ThisOperationCannotBePerformedBecauseTheSearchResultsHaveExpiredReSubmitYourQueryAndPerformTheOperationAgain]

			end

			breakif ( IsDefined( .fError ) )

		end // for

		if ( IsDefined( .fError ) )

			// Fatal error

			return Undefined

		end

		// We only want the search results the user has selected
		i = 1

		for hitID in hitIDList

			if ( ( hitID < 1 ) || ( hitID > Length( data.searchResults ) ) )

				// Protect against invalid indexes
				echo( Str.Format( '%1.Execute: Error, invalid hitID index: %2, result list length: %3',\
										OS.Name( this ),\
										hitID,\
										Length( data.searchResults ) ) )

				.fError = [WEBSBROKER_ERRMSG.CouldNotLoadTheSearchResultsCache]

				return undefined

			end

			hit = ( data.searchResults )[ hitID ]
			hit.errCode = -1

			webNode = $WebNode.WebNodes.GetItem( hit.SubType )

			// Add to RecArray of node items	   
			//							   { "Img", "Status", "InProcess", "Name", "NodeId", "Error" }
			RecArray.AddRecord( nodeArray, { webNode.IMG( hit ), [WebNode_Label.Pending], FALSE, hit.Name, i, Undefined } )

			i += 1

			newSearchResults = { @newSearchResults, hit }

		end

		// Assign work unit of node to Action-Status object
		statusObj.nodeArray = nodeArray

		// If the command obj is only getting data then it doesn't need the 
		// rest of the status stuff

		if ( ! obj.DataOnly() )

			statusObj.isPopup = TRUE
			statusObj.DestName = obj.fName
			statusObj.Action = [WebSBroker_Label.ExecutingTo]
			statusObj.ImageAlt = [WebSBroker_Label.ExecutingCommand]
			statusObj.Completed = FALSE

		else

			statusObj.searchResults = newSearchResults

		end

		result = $LLIApi.CacheUtil.New( prgCtx, statusObj )

		cacheId = result.ObjectID

		if ( obj.DataOnly() )

			// This handler only wants data and not the status window for incremental updates		
			checkVal = obj.PreExecute( prgCtx, cacheID, statusObj )

			if ( ! checkVal.ok )

				.fError = checkVal.errMsg

			elseif ( IsDefined( checkVal.location ) && Length( checkVal.location ) )

				.fHTMLFile = Undefined
				.fLocation = Str.Format( "%1?%2", url, checkVal.location )

			end

			return Undefined

		end

		//
		// Search result operations with obj.fDataOnlyCommand = FALSE execute in place here
		//
		nextURL = Str.Format( '%1?func=ll.actionstatus&cacheID=%2', url, cacheID )

		.fHTMLFile = Undefined

		.BrowserBegone( ctxIn, ctxOut, r, nextURL )

		i = 1

		for hit in newSearchResults

			if ( ! statusObj.Completed )

				// Call the execute with a single entry
				status = obj.Execute( prgCtx, hit, r )

				statusObj.nodeArray[i].Status = status.msg
				statusObj.nodeArray[i].Error = ( ! status.ok )

				result = $LLIApi.CacheUtil.Load( prgCtx, cacheID )

				if ( ! result.ObjectValue.Completed )

					result = $LLIApi.CacheUtil.Update( prgCtx, cacheId, statusObj )

				else

					statusObj.Completed = TRUE

				end

			else

				break

			end

			i += 1

		end

		if ( ! statusObj.Completed )

			statusObj.Completed = TRUE

			result = $LLIApi.CacheUtil.Update( prgCtx, cacheId, statusObj )

		end

		return Undefined

	end

end
