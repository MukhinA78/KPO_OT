package KPOFIN::Patches

public object NewSearch inherits WEBSBROKER::SBrokerRequestHandler::NewSearch

	
	override function Dynamic Execute( 
		Dynamic		ctxIn, 
		Dynamic		ctxOut, 
		Record		request )
		
		/*
		 * Patched by KPOFIN
		 * add parentID param in response data
		 */
		
		Assoc 		checkVal	
		Assoc		parm	
		Assoc		template
		Assoc		dspOptsForm
		Dynamic		response
		Integer		cacheId
		Integer		selectedResultMotif
		Object 		sbrokerWebNode
		List		findResult
		String		requestKey		
	
	
		Object		prgCtx = .fPrgCtx		
		Boolean 	wantCheckpointLogs = $SBroker.fWantCheckpointLogs
		Boolean		fromDspOpts = FALSE
		Boolean		ok = TRUE
	
		// The cache is loaded in .SetPrgSession()
	
		if ( IsDefined( .fSearchCacheResult ) && 
				( .fSearchCacheResult.ok == TRUE ) &&
				( .fSearchCacheResult.found == TRUE ) )
	
			// The various search utilities expect these values to be serialized.
	
			request.template = Str.ValueToString( .fSearchCacheResult.ObjectValue.template )
			request.dspOptsForm = Str.ValueToString( .fSearchCacheResult.ObjectValue.dspOptsForm )
		end
	
		// Entering search code, start CHECKPOINT logging
	
		if ( wantCheckpointLogs )
				
			$WebSbroker.BrokerUtil.StartCheckpoint()
		end
			
		// Check param here for XSS
		// Limitation on prototype cannot validate empty string
	
		if ( Length( request.rankDirection ) > 0 )
	
			if ( IsDefined( $WebSBroker.fRankDirectionPattern ) )
	
				findResult = Pattern.Find( request.rankDirection, $WebSBroker.fRankDirectionPattern )
	
				if !( IsDefined( findResult ) && findResult[ 1 ] == 1 && findResult[ 2 ] == Length( request.rankDirection ) )
	
					.fError = [WEBDSP_ERRMSG.PatternOfArgumentWasNotRecognized]
	
					return Undefined				
				end
			else
				.fError = [WEBDSP_ERRMSG.PatternFindStringCouldNotBeCompiled]
	
				return Undefined
			end			
		end
			
		if ( Length( request.sortby ) > 0 )
			
			if ( IsDefined( $WebSBroker.fRankDirectionPattern ) )
	
				findResult = Pattern.Find( request.sortby, $WebSBroker.fRankDirectionPattern )
	
				if !( IsDefined( findResult ) && findResult[ 1 ] == 1 && findResult[ 2 ] == Length( request.sortby ) )
	
					.fError = [WEBDSP_ERRMSG.PatternOfArgumentWasNotRecognized]
	
					return Undefined				
				end
			else
				.fError = [WEBDSP_ERRMSG.PatternFindStringCouldNotBeCompiled]
	
				return Undefined
			end			
		end
			
		parm = .SetupParmAssoc( request, prgCtx )
		
		response = parm.response			//	Response object.
		
		template = Undefined
		
		// passing through the noBrand settings from the search API interface.
		// noBrand is in the prototype as boolean, and defaults to false
	
		if ( request.noBrand )
			
			response.data.noBrand = TRUE
		end
			 
		// Clear flipDspOpts and changeLayout if it's coming from Apply or Revert to Default on Edit the Display Option page
	
		if ( IsFeature( request, "FromDspOpts" ) && ( request.FromDspOpts == "Apply" || request.FromDspOpts == "RevertToDefault" ) )
			
			// Remember if we came from the display options page so we rebuild the display options later
	
			fromDspOpts = TRUE
			
			//if it's from Apply on the edit the display option page, don't pass this info
			if ( IsFeature( request, "flipDspOpts" ) && 
					IsDefined( request.flipDspOpts ) && 
					( Length( request.flipDspOpts ) > 0 ) )
			
				request.flipDspOpts = ""
			end
		
			// If it's from Apply on the edit the display option page, don't pass this info
	
			if ( IsFeature( request, "changeLayout" ) && 
					IsDefined( request.changeLayout ) && 
					( request.changeLayout != -1 ) )
			
				request.changeLayout = -1
			end
				
			// Remember if preferred style us being used so we don't explicitly set the form's style to user's preferred style		
				
			if ( selectedResultMotif == $WebSBroker.fPreferredStyleId )
				
				request.changeLayout = $WebSBroker.fPreferredStyleId
			end
		end
		
		// Apply selected results display style
	
		checkVal = $WebSBroker.BrokerUtil.GetDisplayOptionsForm( prgCtx, request )
		
		if ( ( checkVal.ok == TRUE ) && ( ( checkVal.isChangeLayout == TRUE ) || ( checkVal.isDspOpts == TRUE ) ) && ! fromDspOpts )
				
			dspOptsForm = checkVal.dspOptsForm
				
			if ( checkVal.isChangeLayout == TRUE )
					
				request.changeLayout = checkVal.changeLayout
					
				for requestKey in { 'rankdirection', 'rankBy', 'sortBy' }
				
					if ( IsFeature( request, requestKey ) && IsDefined( request.( requestKey ) ) )
		
						dspOptsForm.( requestKey ) = request.( requestKey )
					end
				end
		
				// Clear flipDspOpts if Change Layout selected
	
				request.flipDspOpts = ""
							
			elseIf ( checkVal.isDspOpts == TRUE )
							
				// If the selected Search Results Template is set to Standard Results Layout, need to keep the ranking 
	
				if ( IsFeature( dspOptsForm, "displayList" ) && IsDefined( dspOptsForm.displayList ) && 
						( $WebSBroker.fResultListKeys.BasicWebResultList in dspOptsForm.displayList ) )
		
					for requestKey in { 'rankdirection', 'rankBy', 'sortBy' }
					
						if ( IsFeature( request, requestKey ) && IsDefined( request.( requestKey ) ) )
		
							dspOptsForm.( requestKey ) = request.( requestKey )
						end
					end
				end
			end
		
			response.data.dspOptsForm = dspOptsForm
				
		elseIf ( checkVal.isDspOpts )
		
			// If we didn't get a template (eg it has since been deleted) log the error and
			// use the default template
				
			echo( Str.Format( '%1.Execute: Error getting search results template data for node [%2]: %3. Using default Search Form display options instead.', \
				OS.Name( this ), 
				request.flipDspOpts, 
				checkVal.errMsg ) )
				
			checkVal = $WebSBroker.TemplateUtil.GetSearchTemplateNode( prgCtx )
					
			if ( checkVal.ok == TRUE )
					
				response.data.dspOptsForm = checkVal.queryTemplate.dspOptsForm
			end
					
			ok = checkVal.ok
		
		elseIf ( IsDefined( request.DspOptsForm ) && ( Length( request.DspOptsForm ) > 0 ) )
			
			sbrokerWebNode = $WebNode.WebNodes.GetItem( $TypeSearchBroker )		
				
			checkVal = sbrokerWebNode.DisplayOptions( prgCtx, request )
				
			if ( checkVal.ok == TRUE )
				
				response.data.dspOptsForm = checkVal.dspOptsForm
			else
				response.error.message = checkVal.errMsg
				ok = FALSE
			end
		else
			response.data.dspOptsForm = $WebSbroker.BrokerUtil.GetDspOptsFromNode( prgCtx )
			request.DspOptsForm = Str.ValueToString( response.data.dspOptsForm )
		end
		
		// ***** KPOFIN PATCH start
		if IsFeature(request, "parentID")
			response.data.parentID = request.parentID
		end
		// ***** KPOFIN PATCH end
	
		if ( ok )
	
			// Set search template
	
			checkVal = $WebSBroker.TemplateUtil.Template( prgCtx, request )
				
			if ( checkVal.ok == TRUE )
					
				template = checkVal.template
					
				response.data.template = template
				response.data.templateID = request.templateID
					
				if ( IsDefined( request.redirectPost ) && request.redirectPost )
					
					response.data.startAt = request.startAt
						
					// Since search stats happens in the second request, and there is no enough info for it, so we need to pass this new info to it 
					// to let search stats know if it's from advanced search page
	
					if ( IsFeature( request, "flipDspOpts" ) && IsFeature( request, "duplicateRow" ) && IsFeature( request, "addAttribute" ) )
						
						response.data.isFromAdvanced = TRUE
					else
						response.data.isFromAdvanced = FALSE				
					end
			
					// Pass selected display options info to the second request and then return this info to the response page
					// Edit the Display Option page needs this info for Save Search Results Template, see sfwk-2668
		
					if ( IsFeature( request, "flipDspOpts" ) && 
							IsDefined( request.flipDspOpts ) && 
							Length( request.flipDspOpts ) > 0 && 
							request.flipDspOpts != "current" )		
			
						response.data.flipDspOpts = request.flipDspOpts				
					end
							
					// Pass selected layout info to the second request and then return this info to the response page
					// Advanced Search page need this info to display pre-selected display style
	
					if ( IsFeature( request, "changeLayout" ) && 
							IsDefined( request.changeLayout ) && 
							request.changeLayout >= 0 )		
			
						response.data.changeLayout = request.changeLayout					
					end
						
					// Disable "LastSearch" UAPI update for this initial POST-redirect-GET cache entry
	
					cacheId = $WebSbroker.BrokerUtil.CreateSearchLLCacheAssoc( .fPrgCtx, response, FALSE, FALSE )
		
					.fLocation = .fArgs.SCRIPT_NAME + "?func=srch.SearchCache&cacheID=" + Str.String( cacheId ) + "&redirectPost=true"
						
					// if a cacheId was on the request this is a continued search
	
					if ( IsFeature( request, "cacheId" ) && IsDefined( request.cacheId ) )
						
						.fLocation += "&continued=true"
					end
						
					// Check if more facets were requested
	
					if ( IsFeature( request, "moreFacets" ) && IsDefined( request.moreFacets ) )
						
						.fLocation += "&moreFacets=" + Str.String( request.moreFacets )
					end
				else
					// Search Statistics code condition on module install
					// If defined, Search Stats will be stored and then deleted in the subclassExecuteComponents
					// to take advantage of storing after a browserBegone
		
					if ( IsDefined( $SearchStats ) )
					
						checkVal = $SearchStats.Util.EnableSearchStatsInRequest( prgCtx, request )
						
						if ( checkVal.ok == TRUE )
					
							request = checkVal.request
						end
					end		
		
					// Turn caching on for any UI searches. Since the search bar uses the API the only way
					// to tell at this point is if outputformat is not specified
					
					if ( ! IsFeature( request, "outputformat" ) )
			
						request = $SBROKER.SearchAPIManageUtils.EnableSearchLLCacheInRequest( prgCtx, request )
					end
						
					// if a cacheId was on the request this is a continued search
	
					if ( IsFeature( request, "cacheId" ) && IsDefined( request.cacheId ) )
						
						request = $LLIAPI.RecArrayPkg.AddFieldsToRecord( request, {'continued'} )	
						request.continued = TRUE
					end	
					
					$WebSBroker.TemplateUtil.NewSearchFromTemplate( prgCtx, request, response, response.data.dspOptsForm, template, TRUE )
				end
			else
				response.error.message = checkVal.errMsg
			end		
				
			// Do CHECKPOINT logging
			if ( wantCheckpointLogs )
				
				$WebSbroker.BrokerUtil.EchoCheckpoint( "GetResults end -> NewSearch request handler", TRUE )
			end
		end
		
		.fRequest = request
		.fResponse = response
		
		if ( IsDefined( .fResponse.error.message ) && ( Length( .fResponse.error.message ) > 0 ) )
				
			// Prepare the usual (severe) Content Server error screen	
			.fError = .fResponse.error.message
			.fErrorPrefix = [SBroker_ErrMsg.ErrorInSearchBroker]
			.fHTMLFile = undefined
		end
			
		return Undefined
	end


end
