package PAWDPATCHES::PatchedObjects::WEBADMIN

public Object SystemFaultReportUtils inherits WEBADMIN::Utils::SystemFaultReportUtils
	/**
	 * PagedResults
	 *
	 * @param {Object} prgCtx
	 * @param {Assoc} settings
	 *
	 * @return {Assoc}
	* @returnFeature {Boolean} ok			TRUE if ok.
	* @returnFeature {String} errMsg		Application error message if not ok.
	* @returnFeature {Dynamic} apiError		Error returned by API if not ok.
	* @returnFeature {Integer} total		The total number of fault events
	* @returnFeature {RecArray} results 	Recarray containing the set of results to the user
	* @returnFeature {Integer} page_total 	Total number of pages in the set
	* @returnFeature {Integer} page_num  	the current page number being returned 
	* @returnFeature {String} sort_field	the field identifier used for sorting
	* @returnFeature {String} sort_direction	the field identifier direction used for sorting
	* @returnFeature {Assoc} severity_filter	Assoc containing the list and counts of the severities in the system regardless of any filtering 
	* @returnFeature {Assoc} fault_totals		Assoc containing the list and counts of the fault ids/names in the system regardless of any filtering 
	* @returnFeature {Assoc} settings 	the reflected settings provided by the caller with fields corrected as needed.  
	 */
override function Assoc PagedResults( Object prgCtx, Assoc settings )

		Assoc		checkVal			
		Assoc		countResults		
		Dynamic		apiError			
		Dynamic		results				
		Integer		numPages			
		Integer		offset				
		Integer		resultEnd			
		Integer		resultStart			
		Integer		totalCount			
		List		params					
		RecArray	severity_filter		
		RecArray	eventtype_filter		
		String		errMsg				
		String		sortDirection		
		String		sortField			
		String		sortParam			
		String		where
		
		Boolean		ok					 = TRUE
		// Patched in PAWDPATCHES: added RowIDNum column like in 21.4 version
		List		selectColumns		 = { "RowIDNum",
											  "Severity",
											  "FaultID",
											  "DateStamp",
											  "ThreadIndex",
											  "InstanceID",
											  "DataID",
											  "UserID",
											  "Data" }
		Integer		pageSize			 = .fDefaultPageSize
		Object		dbConnect			 = prgCtx.fDbConnect
		String		stmt				 = .fFaults_stmt
		Integer		sectionID = WEBADMIN::AdminLLRequestHandler::BusinessAdminLLRequestHandler::SystemMonitoring.fSectionId
		Boolean		isAdmin = prgCtx.fDbConnect.HasByPassPerm() &&
						$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WEBADMIN.WebAdminPrivilege.fID, Undefined, FALSE )
		Boolean		isBusinessAdmin = ( sectionID in $WEBADMIN.AdminUtils.GetPrivilegeList( prgCtx ) )

		
		settings = ._GetSettings( settings )

		if ( pageSize <= 0 )

			ok = FALSE
			errMsg = Str.Format( [COLLECTIONS_ERRMSG.TheValueFor1IsNotValid], "limit" )

		end

		if ( ok )

			// Find the total number of results 
			checkVal = ._TotalFilteredCounts( prgCtx, settings, isAdmin, isBusinessAdmin )

			if ( checkVal.ok )

				countResults = checkVal.countResults

				totalCount = countResults.total[ 1 ].total
				severity_filter = countResults.severity
				eventtype_filter = countResults.faults

			else

				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError

			end

		end

		if ( ok )

			checkVal = ._GetFilterParams( prgCtx, settings, isAdmin, isBusinessAdmin )

			if ( checkVal.ok )

				sortParam = checkVal.sortParam
				params = checkVal.params
				where = checkVal.where
				sortField = checkVal.sortField
				sortDirection = checkVal.sortDirection

			else

				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError

			end

		end

		if ( ok )

			// Find the number of pages of results 
			numPages = ._CalculateNumPages( totalCount, pageSize )

			if ( settings.pageNum > numPages )

				settings.pageNum = numPages

			end

			// Calculate the offset value for the SQL query 
			offset = ._CalculateOffset( settings.pageNum, pageSize )

			resultStart = offset
			resultEnd = offset

			stmt += where

			checkVal = dbConnect.SelectPage( stmt, { sortParam }, selectColumns )

			if ( checkVal.ok == TRUE )

				stmt = checkVal.pagingStmt

				// Calculate the paging bind parameters
				checkVal = dbConnect.SelectPageBind( settings.pageNum, pageSize )

				if ( checkVal.ok == TRUE )

					params = { @params, @checkVal.bind }

					// Fetch the results for this page 
					results = CAPI.Exec( dbConnect.fConnection, stmt, params )

					if ( IsNotError( results ) )

						if ( Length( results ) > 0 )

							resultStart = resultStart + 1
							resultEnd = resultEnd + Length( results )

						end

					else

						ok = FALSE
						errMsg = [WEBADMIN_ERRMSG.ErrorGettingFaultEvents]
						apiError = results

					end

				else

					ok = FALSE
					errMsg = checkVal.errMsg
					apiError = checkVal.apiError

				end

			else

				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError

			end

		end

		if ( ok )

			checkVal = ._PostProcessResults( prgCtx, results, countResults )

			if ( checkVal.ok )

				results = checkVal.recs

			else

				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError

			end

		end

		return Assoc{ 
				  "ok": ok,
				   "errMsg": errMsg,
				   "apiError": apiError,
				   "results": results,
				   "total": totalCount,
				   "page_total": numPages,
				   "page_num": settings.pageNum,
				   "sort_field": sortField,
				   "sort_direction": sortDirection,
				   "severity_filter": severity_filter,
				   "eventtype_filter": eventtype_filter,
				   "settings": settings
			  }

	end

end
