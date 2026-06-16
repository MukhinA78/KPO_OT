package KPOFIN::Patches

public object SearchCache inherits WEBSBROKER::SBrokerRequestHandler::SearchCache
	
	override function Dynamic Execute( 
		Dynamic		ctxIn, 
		Dynamic		ctxOut, 
		Record		request )
		
		/*
		 * Patched by KPOFIN
		 * add parentID param in new request data
		 */
	
	
		Assoc		checkVal
		Assoc 		data
		Assoc 		errorAssoc
		Assoc	 	response
		Assoc		template
		Dynamic		result
	
		Object		prgCtx = .fPrgCtx
	
				
		// The cache is loaded in .SetPrgSession()
		result = .fSearchCacheResult
			
		if ( IsDefined( result ) && ( result.ok == TRUE ) )
				
			//	Set the error prefix.
			errorAssoc.prefix = [SBroker_ErrMsg.ErrorInSearchBroker]
			response.error = errorAssoc
				
			// Ensure this user is the same one that performed the cached search
			.fError = Str.Format( [WEBSBROKER_ERRMSG.CannotExecuteASearchCachedForADifferentUser] )
		
			if ( IsFeature( result.ObjectValue, 'userId' ) && IsDefined( result.ObjectValue.userId ) )
				
				if ( prgCtx.DSession().fUserId == result.ObjectValue.userId )
	
					// UserIds match!
					.fError = Undefined
				end
			end
		
			if ( IsDefined( .fError ) )
	
				return Undefined
			end
				
			template = result.ObjectValue.template
		
			data.htmlPrefix = .Module().HTMLPrefix()
		
			// Place search data on the response so it makes it into the LLCache entry
			data.dspOptsForm = result.ObjectValue.dspOptsForm
			data.template = template
			data.templateID = result.ObjectValue.templateID
			data.title = result.ObjectValue.title
		
			// Add in the noBrand
			if ( isFeature( result.ObjectValue, "noBrand" ) )
		
				data.noBrand = result.ObjectValue.noBrand
			end
		
			response.data = data	
		
			// This code adds the startAt value to the request record, required in order to maintain accurate result numbering and buttons
			List theFieldName	= RecArray.FieldNames( request )
			List theRequestList  	= RecArray.GetRecord( request )
				
			theFieldName = { @theFieldName, 'StartAt' }
			theRequestList = { @theRequestList, result.ObjectValue.startAt }
				
			// Turn caching on for any search cache searches.
			theFieldName = { @theFieldName, 'useSearchLLCache' }
			theRequestList = { @theRequestList, true }
					
			// add isFromAdvanced to the request list for search stats using.
			theFieldName = { @theFieldName, 'isFromAdvanced' }
				
			if ( IsFeature( result.ObjectValue, 'isFromAdvanced' ) )
				
				theRequestList = { @theRequestList, result.ObjectValue.isFromAdvanced }
			else
				theRequestList = { @theRequestList, false }
			end
		
			//Add selected display options info to the request for Save Search Results Template using, see sfwk-2668
			theFieldName = { @theFieldName, 'flipDspOpts' }
		
			if ( IsFeature( result.ObjectValue, 'flipDspOpts' ) )
				
				theRequestList = { @theRequestList, result.ObjectValue.flipDspOpts }
			else
				theRequestList = { @theRequestList, "" }
			end
		
			//Add selected display options info to the request for Save Search Results Template using, see sfwk-2668
			theFieldName = { @theFieldName, 'changeLayout' }
		
			if ( IsFeature( result.ObjectValue, 'changeLayout' ) )
				
				theRequestList = { @theRequestList, result.ObjectValue.changeLayout }
			else
				theRequestList = { @theRequestList, "" }
			end
			
			// ***** KPOFIN PATCH start
			if IsFeature(result.ObjectValue, "parentID")
				theFieldName = { @theFieldName, 'parentID' }
				theRequestList = { @theRequestList, result.ObjectValue.parentID }
			end
			// ***** KPOFIN PATCH end
	
		
			Record newRequest = RecArray.CreateRecord( theFieldName, theRequestList )
				
			if ( isDefined( $SearchStats ) )
					
				checkVal = $SearchStats.Util.EnableSearchStatsInRequest( prgCtx, newRequest )
						
				if ( checkVal.OK )
					
					newRequest = checkVal.request
				end
			end
	
			//
			// Execute the search
			//
			// Note: this creates a NEW response.data.cacheId for this search instance
			//
			$WebSbroker.TemplateUtil.NewSearchFromTemplate( prgCtx, newRequest, response, data.dspOptsForm, template ) 
				
			/* This is what was written to the LLCache by WEBSBROKER:SBrokerweb Root:BrokerUtil.CreateSearchLLCacheAssoc()
			
			cacheVal.searchResults = response.data.searchResults
			cacheVal.totalHits = response.data.totalHits
			cacheVal.indexTotalHits = response.data.indexTotalHits
			cacheVal.dspOptsForm = response.data.dspOptsForm
			cacheVal.template = response.data.template
			 */
					
			.fResponse = response	
			.fRequest = newRequest
						
			// Add the stylesheets required to render the components of the page
			.fStyleSheetFiles = { @.fStyleSheetFiles, @$Websbroker.BrokerUtil.GetCallbackStylesheets(), 'webhh/hh.css' }
	
			// If response.data.cacheID is undefined, it means an error was encountered.
			// Put the existing cacheID in place, so that the return to the Advanced Search page loads the 
			// search data from the cache into the form for editing.
	
			if ( IsUndefined( response.data.cacheID ) )
	
				response.data.cacheID = result.current_cacheID
			end
		
			if ( IsDefined( response.error.message ) && ( Length( response.error.message ) > 0 ) )
			
				if ( IsDefined( response.data.Error ) && ( Length( response.data.Error ) > 0 ) )
					
					// The less severe error message is defined with HTML output, let it be displayed by countandbuttons.html instead of setting .fError
				
				else
					
					.fError = response.error.message
					.fHTMLFile = undefined
				end
			end
		else
			
			// Error retreiving cache entry 
			.fError = [WEBSBROKER_ERRMSG.SearchResultsExpiredFromCache]
			
		end	// if..else
			
		return Undefined
	end

end
