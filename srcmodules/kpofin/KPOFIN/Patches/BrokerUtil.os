package KPOFIN::Patches

public object BrokerUtil inherits WEBSBROKER::BrokerUtil

	
	/**
	 * Update an existing search LLCache entry.
	 *
	 * @param {Object} prgCtx 
	 * @param {Assoc} response        Search response
	 * @param {Integer} cacheID       Search LLCache entry to update
	 *
	 * @return {Integer} Preserved    cacheID parameter. 0 in case of error.
	 *
	 * Search Cache Overview:
	 *
	 * Search Cache contains: dspOptForm, indexTotalHits, searchResults, startAt, template, totalHits, userId.
	 * The summary info (OTSummary, __LocatorComment and shortOTSummary) is removed from the searchResults and
	 * is now obtained from the index for 'Save Results'.
	 * The cache is no longer loaded when the function menu is rendered and is now only loaded when the Hit Highlight
	 * or Find Similar menu options are chosen.
	 *
	 * Where/How Search Cache is Used:
	 *
	 * BrokerUtil.NewSearch: calls CreateSearchLLCacheAssoc (cache for the new search)
	 * ExecuteExtCmd.Execute: loads cache and creates new cache with CacheUtil.New (cache for the selected results)
	 * 	Components used: dspOptForm, indexTotalHits, template, totalHits, searchResults
	 * 	Uses the cache created in BrokerUtil.NewSearch
	 * SearchReport._subclassCreate and ._subclassCreate2: loads cache
	 *	Components used: dspOptsForm, template, searchResults
	 *	Uses the cache created in ExecuteExtCmd.Execute
	 *	SubclassCreate2 is where the call to the index is made (GetSummary) to obtain the summary
	 * SearchCache.Execute: loads cache
	 *	Components used: dspOptsForm, startAt, template, userId
	 *	Uses the cache created in BrokerUtil.NewSearch
	 * SearchBroker.Action-NewSearch: calls UpdateSearchLLCacheAssoc
	 *	Uses the cache created in BrokerUtil.NewSearch
	 * SearchReport.Action-SearchReportRender: calls CreateSearchLLCacheAssoc
	 * HHFrame.Execute: loads cache
	 *	Components used: searchResults
	 *	Uses the cache created in BrokerUtil.NewSearch
	 * HHBottom.SubclassExecute: loads cache
	 *	Components used: searchResults
	 *	Uses the cache created in BrokerUtil.NewSearch
	 * FindSimilarURL.Execute: loads cache
	 *	Components used: searchResults
	 *	Uses the cache created in BrokerUtil.NewSearch
	 */
	override function Integer UpdateSearchLLCacheAssoc( 
		Object		prgCtx, 
		Dynamic		response, 
		Integer		cacheID )
		
		/*
		 * Patched by KPOFIN
		 * add parentID param in cache assoc
		 */
		
		Assoc 		cacheVal
		Date		expires
		Dynamic 	result
		Integer		cacheExpInt
		Integer		browseObjID
		Integer 	i
		Integer		cacheIdOut
		
		Object		dbConnect 	= prgCtx.fDbConnect
		CAPILOGIN	login 		= dbConnect.fLogin
		Integer 	startTick 	= Date.MicroTick()
			
		
		if ( IsUndefined( cacheID ) )
				
			// No cache entry was written earlier.. likely due to no search results or an error
			echo( Str.Format( '%1.UpdateSearchLLCacheAssoc: Skipping update of Undefined cacheId', OS.Name( this ) ) )	
		else
		
			cacheExpInt = CAPI.IniGet( login, 'Search', 'SearchResultsCacheExpiration', 60 )
		
			cacheVal.searchResults 		= response.data.searchResults
			cacheVal.totalHits 			= response.data.totalHits
			cacheVal.indexTotalHits 	= response.data.indexTotalHits
			cacheVal.dspOptsForm 		= response.data.dspOptsForm
			cacheVal.template 			= response.data.template
			cacheVal.templateID			= response.data.templateID
			cacheVal.startAt 			= response.data.startAt
			
			// ***** KPOFIN PATCH start
			if IsFeature(response.data, "parentID")
				cacheVal.parentID = response.data.parentID
			end
			// ***** KPOFIN PATCH end

			
			// Add isFromAdvanced to the cache value for Search Stats tracking
			cacheVal.isFromAdvanced		= response.data.isFromAdvanced
		
			//Add flipDspOpts to the cache value for Save Search Results Template using, see sfwk-2668
			cacheVal.flipDspOpts		= response.data.flipDspOpts
		
			//Add changeLayout to the cache value for Advanced Search page using
			cacheVal.changeLayout		= response.data.changeLayout
		
			if ( IsFeature( response.data, "noBrand" ) && IsDefined( response.data.noBrand ) )
				
				cacheVal.noBrand = response.data.noBrand
			end
						
			// Add user ID for comparison when rendering cached searches
			if ( IsFeature( prgCtx.DSession(), 'fUserId' ) && IsDefined( prgCtx.DSession().fUserId ) )
			
				cacheVal.userId = prgCtx.DSession().fUserId
			end
	
			// Add in the ID of the last object browsed, so the result set can 
			// be consistent if the user performs a browse while looking at results page.
			// These properties are set inside .SetPrgSession() in the SBrokerRequestHandler.
				
			browseObjID = prgCtx.GetProperty( 'BrowseObjID' )
				
			if ( IsDefined( browseObjID ) )
				
				cacheVal.browseObjID = browseObjID
			end
							
			// Remove what we can as caching large amounts of data is slow. Before removing data here consider what
			// may want to use it later from the cache such as hit highlighting, find similar, function menus or 
			// other types of search result page operations. Also, anything removed here that is used in search results
			// rendering code must be recomputed and added to SearchReport (snapshot) save code (_SubclassCreate2)
				
			for i = 1 to Length( cacheVal.searchResults )
			
				Assoc.Delete( cacheVal.searchResults[i], 'OTSummary' )
				Assoc.Delete( cacheVal.searchResults[i], '__LocatorComment' )
				Assoc.Delete( cacheVal.searchResults[i], 'shortOTSummary' )
					
				Assoc.Delete( cacheVal.searchResults[i], 'LocationPathMap' )
				Assoc.Delete( cacheVal.searchResults[i], 'LocationPathString' )
				Assoc.Delete( cacheVal.searchResults[i], 'LocationPathLength' )
				Assoc.Delete( cacheVal.searchResults[i], 'ParentRecord' )
			end
				
			result = $LLIApi.CacheUtil.Update( prgCtx, cacheID, cacheVal, cacheExpInt )
				
			if ( result.ok == TRUE )
			
				// cacheId is preserved
				cacheIdOut = result.ObjectID
		
				expires = $LLIApi.CacheUtil._ObjectDate( prgCtx, cacheExpInt )
					
				cacheVal = Assoc.CreateAssoc()
				cacheVal.expires = expires
				cacheVal.cacheId = cacheIdOut
	
				$LLIAPI.MemcachedUtil.SetValue( prgCtx, 'LastSearch', Str.Format( "User:%1", prgCtx.GetUserID() ), cacheVal, cacheExpInt * 60 )
			else
					
				echoError( Str.Format( '%1.UpdateSearchLLCacheAssoc: CacheUtil.Update() returned error: %2',
					OS.Name( this ),
					result.errMsg ) )
			end	
		end
			
		// Do CHECKPOINT logging
		if ( $SBroker.fWantCheckpointLogs )
				
			$WebSbroker.BrokerUtil.EchoCheckpoint( "UpdateSearchLLCacheAssoc-time", FALSE, Str.String( Date.MicroTick() - startTick ) )
		end
			
		return cacheIdOut
	end

	/**
	 * Insert search results or placeholder (for delayed insert) into LLCache.
	 *
	 * delayedCache is used for single request non REST API / non POST-redirect-GET pattern search executions.
	 * For improved UI performance, they write an initial placeholder entry followed by an update to the entry
	 * after the UI is drawn in SubclassExecuteComponents()
	 *
	 * @param {Object} prgCtx 
	 * @param {Assoc} response                  Search response
	 * @param {Boolean} delayedCache            TRUE for placeholder first entry write, FALSE for full cache entry write.
	 * @param {Boolean} updateUserLastSearch    TRUE if the user's most recent search cacheID is to be updated in UAPI
	 *
	 * @return {Integer} CacheID                created. 0 in case of error.
	 */
	override function Integer CreateSearchLLCacheAssoc( 
		Object		prgCtx, 
		Assoc		response, 
		Boolean		delayedCache				= FALSE,  
		Boolean		updateUserLastSearch		= TRUE )
		
		/*
		 * Patched by KPOFIN
		 * add parentID param in cache assoc
		 */
		 
		Assoc 		cacheVal
		Assoc 		sResult
		Date		expires
		Dynamic 	result
		Integer		browseObjID
		Integer		cacheIdOut
		Integer 	i
			
		Object		dbConnect = prgCtx.fDbConnect
		CAPILOGIN	login = dbConnect.fLogin
		Integer		cacheExpInt = CAPI.IniGet( login, 'Search', 'SearchResultsCacheExpiration', 60 )
		Integer		startTick = Date.MicroTick()
		
		
		if ( delayedCache )
			
			// Touch the cache now and fill out later in UpdateSearchLLCacheAssoc()
			cacheVal.placeholder = TRUE
		else
		
			cacheVal.searchResults 		= response.data.searchResults
			cacheVal.totalHits 			= response.data.totalHits
			cacheVal.indexTotalHits 	= response.data.indexTotalHits
			cacheVal.dspOptsForm 		= response.data.dspOptsForm
			cacheVal.template 			= response.data.template
			cacheVal.templateID 		= response.data.templateID
			cacheVal.startAt 			= response.data.startAt
			cacheVal.title	 			= response.data.title
			
			// ***** KPOFIN PATCH start
			if IsFeature(response.data, "parentID")
				cacheVal.parentID = response.data.parentID
			end
			// ***** KPOFIN PATCH end
		
			// Add isFromAdvanced to the cache value for Search Stats tracking
			cacheVal.isFromAdvanced		= response.data.isFromAdvanced
				
			//Add flipDspOpts to the cache value for Save Search Results Template using, see sfwk-2668
			cacheVal.flipDspOpts		= response.data.flipDspOpts
				
			//Add changeLayout to the cache value for Advanced Search page using
			cacheVal.changeLayout		= response.data.changeLayout
		
			if ( IsFeature( response.data, "noBrand" ) && IsDefined( response.data.noBrand ) )
		
				cacheVal.noBrand = response.data.noBrand
			end
						
			// Add user ID for comparison when rendering cached search results
			if ( IsFeature( prgCtx.DSession(), 'fUserId' ) && IsDefined( prgCtx.DSession().fUserId ) )
		
				cacheVal.userId = prgCtx.DSession().fUserId
			end
	
			// Add in the ID of the last object browsed, so the result set can 
			// be consistent if the user performs a browse while looking at results page.
			// These properties are set inside .SetPrgSession() in the SBrokerRequestHandler.
				
			browseObjID = prgCtx.GetProperty( 'BrowseObjID' )
							
			if ( IsDefined( browseObjID ) )
				
				cacheVal.browseObjID = browseObjID
			end
	
			// Remove what we can as caching large amounts of data is slow. Before removing data here consider what
			// may want to use it later from the cache such as hit highlighting, find similar, function menus or 
			// other types of search result page operations. Also, anything removed here that is used in search results
			// rendering code must be recomputed and added to SearchReport (snapshot) save code (_SubclassCreate2)
				
			for i = 1 to Length( cacheVal.searchResults )
		
				// Copy result Assoc to avoid modifying response version
				sResult = Assoc.Copy( cacheVal.searchResults[ i ] )
								
				Assoc.Delete( sResult, 'OTSummary' )
				Assoc.Delete( sResult, '__LocatorComment' )
				Assoc.Delete( sResult, 'shortOTSummary' )
					
				Assoc.Delete( sResult, 'LocationPathMap' )
				Assoc.Delete( sResult, 'LocationPathString' )
				Assoc.Delete( sResult, 'LocationPathLength' )
				Assoc.Delete( sResult, 'ParentRecord' )
					
				cacheVal.searchResults[ i ] = sResult
			end
		end
		
		result = $LLIApi.CacheUtil.New( prgCtx, cacheVal, cacheExpInt )
		
		if ( result.ok == TRUE )
				
			cacheIdOut = result.ObjectID
				
			// Update user prefs if not using delayed cache
			if ( ( delayedCache == FALSE ) && ( updateUserLastSearch == TRUE ) )
	
				expires = $LLIApi.CacheUtil._ObjectDate( prgCtx, cacheExpInt )
				
				cacheVal = Assoc.CreateAssoc()
				cacheVal.expires = expires
				cacheVal.cacheId = cacheIdOut
	
				$LLIAPI.MemcachedUtil.SetValue( prgCtx, 'LastSearch', Str.Format( "User:%1", prgCtx.GetUserID() ), cacheVal, cacheExpInt * 60 )
			end
		else
				
			echoError( Str.Format( '%1.CreateSearchLLCacheAssoc: CacheUtil.New() returned error: %2',
				OS.Name( this ),
				result.errMsg ) )
		end
			
		// Do CHECKPOINT logging
		if ( $SBroker.fWantCheckpointLogs )
				
			$WebSbroker.BrokerUtil.EchoCheckpoint( "CreateSearchLLCacheAssoc-time", FALSE, Str.String( Date.MicroTick() - startTick ) )
		end
		
		if ( $ConfigOptions.wantDebugSearch )
	
			echo( Str.Format( '%1.CreateSearchLLCacheAssoc: delayedCache: %2, user LastSearch: %3, timing: %4 ms',
				OS.Name( this ),
				delayedCache,
				updateUserLastSearch,
				( Date.MicroTick() - startTick ) / 1000 ) )
		end
	
		return cacheIdOut
	end

	/**
	 * Execute an OTQuery object against one or more Search Brokers and get the results.
	 *
	 * Note about error message types:
	 * 		response.error.message: more severe, typical Content Server error screen
	 *		response.data.Error:    less severe, "Refine Your Search" button shown
	 *
	 * @param {Object} prgCtx       - May differ from request.prgCtx when Search API impersonation used
	 * @param {Dynamic} request 
	 * @param {Dynamic} response 
	 * @param {List} brokers 
	 * @param {OTQuery} query       Initial query object derived from search form (template)
	 * @param {Dynamic} context 
	 *
	 * @return {void} 
	 */
	override function void NewSearch(
		Object		prgCtx,
		Dynamic		request,
		Dynamic		response,
		List		brokers,
		OTQuery		query,
		Dynamic		context			= Undefined )
		
		/*
		 * Patched by KPOFIN
		 * add parentID param in cache assoc
		 */
		 
		Assoc		result
		Assoc 		checkVal		
		
		Boolean		ok 						= TRUE
		Boolean		doCache 				= FALSE
		Boolean 	delayedCache 			= IsDefined( context ) ? context.delayedCache : FALSE
		Boolean		useSearchLLCacheAssoc 	= FALSE
			
		
		if ( ! $SBroker.fUseDelayedCache )
		
			delayedCache = FALSE
		end
		
		// Declare that we want the (parsed) root slices kept
		context.rootSlicesSearched = {}
		
		response.data.context = context
		
		if ( IsUndefined( query ) || IsUndefined( query.getWhere() ) )
	
			// Bad query
			ok = FALSE
			response.data.error = [SBroker_ErrMsg.UnableToProcessQueryTheWHEREClauseIsMissingOrBadlyFormatted]
		end
		
		if ( ok )
			
			if ( Length( brokers ) == 0 || IsUndefined( brokers[ 1 ] ) )
	
				ok = FALSE		
				response.error.message = [WEBSBROKER_ERRMSG.NoSearchBrokersToQueryAgainst]
					
				echoError( Str.Format( '%1.NewSearch: No brokers %2', OS.Name( this ), brokers ) )
			end
		end			
		
		// ApplyQuery
		if ( ok ) 		
		
			result.or_Start = query.GetStartAt()
			result.or_For = query.GetFor()
		
			// Broker against multiple searchable objects, reset the requested window to 0 .... [page end] so result lists may be fully merged 
			if ( Length( brokers ) > 1 )
						
				if ( result.or_Start > 0 )
		
					query.SetStartAt( 0 )
					query.SetFor( result.or_For + result.or_Start )
						
					echo( Str.Format( '%1.NewSearch: Multiple brokers detected, reset query startAt and goFor. Doing: %2 for %3',
						OS.Name( this ),
						query.GetStartAt(),
						query.GetFor() ) )
				end
			end
		
			// do apply query for all kids, if permission is OK
			checkVal = $SBroker.Util.ApplyQueryKids( prgCtx.DSession(), brokers, query, Undefined, context )
		
			if ( checkVal.ok == TRUE )
	
				result.aqRetList = checkVal.eggList
			else
	
				ok = FALSE
				// Setting the following will trigger error handling in the UI.
				response.data.Error = checkVal.errMsg
			end
	
		end
	
		// Always return the following error values,
		// search can return OK, but still have failed child queries.
	
		response.data.apiError = checkVal.apiError
		response.data.errLevel = checkVal.errLevel
		response.data.errDetail = checkVal.errDetail
			
		// GetResults
		if ( ok )
		
			// Do CHECKPOINT logging
			if ( $SBroker.fWantCheckpointLogs )
						
				$WebSbroker.BrokerUtil.EchoCheckpoint( "ApplyQuery end -> GetResults start", TRUE )
			end	
						
			checkVal = .GetResults( prgCtx, request, response, query, result )
						
			// Do CHECKPOINT logging
			if ( $SBroker.fWantCheckpointLogs )
						
				$WebSbroker.BrokerUtil.EchoCheckpoint( "GetResults start -> GetResults end", TRUE )
			end
				
			if ( ! checkVal.ok )
	
				ok = FALSE
				response.data.Error = checkVal.errMsg
				response.data.apiError = checkVal.apiError
				response.data.errLevel = checkVal.errLevel
				response.data.errDetail = checkVal.errDetail
			end
		end
		
		// HH, FS				
		if ( ok )
							
			if ( $Kernel.SystemPreferences.GetPrefBoolean( "SearchOptions", "force95Style", FALSE ) )
					
				// Force the Classic style result page for QA. Do this here since Themes are computed only if they are marked for display.
				response.data.dspOptsForm.displayList = $WebSBroker.BrokerUtil.GetLL95Results()
			
				echo( Str.Format( '%1.NewSearch: [SearchOptions] force95Style=TRUE, forcing Classic result page',
					OS.Name( this ) ) )
			end
			
			._SetResultCounts( prgCtx, request, response )
		
			._TruncateResults( prgCtx, request, response )
		
			if ( response.data.minLen > 0 )
		
				// There are natural search results to post process
					
				// We can skip this if we aren't using Hit Highlighting, Find Similar, or other search operations
				// that use the values from _PrepHitHighlightAndFindSimilar in the cache.
								
				if ( IsFeature( request, "useSearchLLCache" ) && ( request.useSearchLLCache == TRUE ) )
								
					checkVal = ._PrepHitHighlightAndFindSimilar( request, response.data.searchResults, context )
		
					if ( ! checkVal.ok )
		
						ok = FALSE
						response.error.message = checkVal.errMsg
					end
				end
			end
		end
			
		// Facets - prepare data structure for rendering and do perm checking
		if ( ok && ( response.data.facets || response.data.template.facets ) )
		
			// Permission check location facets, and structure facets data for rendering code
			checkVal = ._PrepareFacets( prgCtx, response, context )
			
			if ( ! checkVal.ok )
				
				ok = FALSE
				response.error.message = checkVal.errMsg
			end
		end
		
		// ***** KPOFIN PATCH start
		if IsFeature(request, "parentID")
			response.data.parentID = request.parentID
		end
		// ***** KPOFIN PATCH end
	
		// Result UI
		if ( ok )					
			
			// Return selected display options info to the response page
			// Edit the Display Option page needs this info for Save Search Results Template, see sfwk-2668
			if ( IsFeature( request, "flipDspOpts" ) )
		
				response.data.flipDspOpts = request.flipDspOpts
			end
		
			// Return changeLayout info to the response page
			// Advanced Search page need this info to display pre-selected display style
			if ( IsFeature( request, "changeLayout" ) )
		
				response.data.changeLayout = request.changeLayout
			end
		
			// Skip header info for Search API non-HTML output
			if ( IsDefined( context ) && IsFeature( context, 'NoRenderResults' ) && context.NoRenderResults )					
	
				// Skip generation of result page header info, LLCache write for programmatic execution
			else
			
				// Skip header info for Search API non-HTML output
				if ( IsUndefined( context ) ||
						IsUndefined( context.outputFormat ) ||
						( Str.Lower( context.outputFormat ) in { 'html', 'nobrand' } ) ) 
		
					if ( response.data.minLen > 0 )
		
						// Natural search results - generate result header string
						checkVal = ._GetResultHeaderFooterInfo( prgCtx, request, response )				
	
						if ( checkVal.ok )
			
							response.data.resultHeaderString = checkVal.resultHeaderString
							response.data.resultFooterString = checkVal.resultFooterString
						else
							response.data.resultHeaderString = ""
							response.data.resultFooterString = ""
						end
									
						doCache = TRUE
														
					elseIf ( IsFeature( response.data, 'extraData' ) &&
							IsDefined( response.data.extraData ) &&
							IsDefined( response.data.extraData.BestBetsLength ) &&
							response.data.extraData.BestBetsLength > 0 )
		
						// Best Bets only
						response.data.resultHeaderString = [WEBSBROKER_HTMLLABEL.NoItemsMatchYourSearchRequest_SuggestedItemsDisplayed]
		
						doCache = TRUE							
					else
	
						response.data.resultHeaderString = [WEBSBROKER_HTMLLABEL.NoResultsFound]
					end
				end // if
		
				// If we have explicity said to use the cache that will override other request options						
				if ( IsFeature( request, "useSearchLLCache" ) && IsDefined( request.useSearchLLCache ) )
								
					useSearchLLCacheAssoc = request.useSearchLLCache
				end
								
				if ( doCache || useSearchLLCacheAssoc )
								
					// Touch the cache if there are search results or Best Bets items
					response.data.cacheId = .CreateSearchLLCacheAssoc( prgCtx, response, delayedCache )
				end
	
			end // if..else
		end // if
				
	end

end
