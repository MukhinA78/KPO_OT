package PAWDATTRIBUTES::RestAPIs2::members

public object SearchUsers inherits PAWDATTRIBUTES::RestAPIs2::members::kpomembers

	override	String	fAction = "SearchUsers"
	public		Assoc	fData = Assoc{ "total_count":3 }
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'query', StringType, 'Search Query', true, undefined },
						{ 'where_business_email', StringType, 'Search using email address', true, undefined },
						{ 'where_first_name', StringType, 'Search using first name', true, undefined },
						{ 'where_last_name', StringType, 'Search using last name', true, undefined },
						{ 'where_name', StringType, 'Search using login name', true, undefined },
						{ 'limit', IntegerType, 'Number of search results to return', true, 10 },
						{ 'page', IntegerType, 'page number', true, 1 },
						{ 'where_type', IntegerType, 'either 0 for user or 1 for group', true, undefined, true },
						{ 'sort', StringType, 'Order by named column (Using prefixes such as sort=asc_name or sort=desc_name). Format can be sort = id, sort = name, sort = first_name, sort = last_name, sort = group_id, sort = mailaddress. If the prefix of asc or desc is not used then asc will be assumed.', true, "id" },
						{ 'rootGroupID', IntegerType, 'Search only specified group', true, 0 } 
					}
		return prototypes
	end
	
	override function Assoc GetPaging(String href)

		Assoc		links, retVal, envelope	= this.fEnvelope,
					link				 = Assoc{ "name": "", "href": "", "method": "GET", "body": "", "content_type": "" }
		Integer		limit				 = envelope.limit,
					page				 = envelope.page,
					total_count			 = this.fData.total_count,
					startAt				 = 0,
					endAt				 = 0,
					numberOfPages		 = (total_count / limit) + 1
		
		if (page > numberOfPages)
			
			links.previous = Assoc.Copy(link)
			links.previous.name = [RESTIMPL_LABEL.Previous]
			links.previous.href = $RESTAPI.RESTAPIUtils.ReplaceQueryStringValue(href, "page", numberOfPages - 1)
		elseif (page > 1)
			
			links.previous = Assoc.Copy(link)
			links.previous.name = [RESTIMPL_LABEL.Previous]
			links.previous.href = $RESTAPI.RESTAPIUtils.ReplaceQueryStringValue(href, "page", page - 1)
		end
		
		if (page < numberOfPages)
			
			links.next = Assoc.Copy(link)
			links.next.name = [RESTIMPL_LABEL.Next]
			links.next.href = $RESTAPI.RESTAPIUtils.ReplaceQueryStringValue(href, "page", page + 1)
		end
		
		if (Length(links) > 0)
			
			retVal.links = Assoc{ "data": links }
		end
		
		if (total_count < ((page - 1) * limit))
			
			// the starting point for the page is beyond the total number of objects
			// Set the value to the last page
			startAt = (numberOfPages - 1) * limit
		else
			
			// If defining a different startat use that 
			startAt = (page - 1) * limit
		end
		
		if (total_count < (page * limit))
			
			endAt = total_count
		else
			
			endAt = startAt + limit
		end
		
		retVal.limit = limit
		retVal.page = page
		retVal.page_total = numberOfPages
		retVal.total_count = total_count
		retVal.range_min = startAt + 1
		retVal.range_max = endAt
		
		return retVal
	end
	
	override function Assoc GetSorting(String href)
		
		Assoc	retVal, sort
		
		sort.key = "sort"
		
		if (this.fEnvelope.sort[ 1:5 ] == "desc_" || this.fEnvelope.sort[ 1:4 ] == "asc_")
			
			sort.value = Str.Format("%1", this.fEnvelope.sort)
		else
			
			sort.value = Str.Format("asc_%1", this.fEnvelope.sort)
		end
		
		retVal.sort = { sort }
		return retVal
	end
	
	function Assoc _GetSearchClause(
		Assoc		envelope,
		String		dbConcatSymbol)
		
		List		searchClauses, searchValues, exactFieldsInCaseError = {}
		String		clause, field, paramName, paramValue, 
					value, errMsg, exactFieldsInCaseErrorString,
					containsFieldsInCaseError = "",
					searchClauseSQL = "",
					fullNameField = "a.FirstName" + dbConcatSymbol + "' '" + dbConcatSymbol + "a.LastName"
		Dynamic		apiError
		
		Integer		fieldIndex = 0
		Boolean		ok = true, foundContains = false, foundExact = false
		
		Assoc		searchParameters = Assoc{
		"query": Assoc{ "fields": { "a.Name", "a.FirstName", "a.LastName", "a.MailAddress", fullNameField }, "matchType": "contains" },
		"where_name": Assoc{ "fields": { "a.Name" }, "matchType": "isExactly" },
		"where_first_name": Assoc{ "fields": { "a.FirstName" }, "matchType": "isExactly" },
		"where_last_name": Assoc{ "fields": { "a.LastName" }, "matchType": "isExactly" },
		"where_business_email": Assoc{ "fields": { "a.MailAddress" }, "matchType": "isExactly" }
			}
		
		for paramName in Assoc.Keys(searchParameters)
			
			paramValue = Str.Trim(envelope.(paramName))
			
			if (IsFeature(envelope, paramName) && IsDefined(paramValue))
				
				searchClauses = {}
				for field in searchParameters.(paramName).fields
					
					fieldIndex += 1
					clause = Str.Format("(UPPER(%1) LIKE UPPER(:A%2))", field, fieldIndex)
					searchClauses = { @searchClauses, clause }
					if (searchParameters.(paramName).matchType == "contains")
						
						foundContains = true
						value = "%" + paramValue + "%"
						containsFieldsInCaseError = paramName
					elseif (searchParameters.(paramName).matchType == "isExactly")
						
						foundExact = true
						value = paramValue
						exactFieldsInCaseError= {@exactFieldsInCaseError, paramName}
					end
					
					searchValues = { @searchValues, value }
				end
				
				if(Length(searchClauses) > 0)
					
					searchClauseSQL += (searchClauseSQL != "") ? " AND " : ""
					searchClauseSQL += Str.Format("(%1)", Str.Join(searchClauses, " OR "))
				end
			end
		end
		
		if (!foundContains && !foundExact)
			
			searchClauseSQL = ""
		elseif ((foundContains && !foundExact) || (!foundContains && foundExact))
			
			searchClauseSQL = "AND" + searchClauseSQL
		else
			
			ok = FALSE
			exactFieldsInCaseErrorString = Str.Join(exactFieldsInCaseError, ", ")
			errMsg = Str.format([RESTIMPL_ERRMSG.InvalidCombinationOfSearchParameters],
								 containsFieldsInCaseError, 
								 exactFieldsInCaseErrorString)
 		end
		
		return Assoc{
			"ok"			: ok,
			"errMsg"		: errMsg,
			"apiError"		: apiError,
			"searchClause"	: searchClauseSQL,
			"searchValues"	: searchValues
		}
	end
	
	override function void SubclassExecute(ObjRef self)
		
		Assoc		checkVal, searchClauseResult, orderBy
		Dynamic		apiError, sqlResult
		Integer		limit, page, utype
		List		typeList, data
		String		concatSymbol, errMsg, stmt,sortColumn,
					order = "a.ID",
					dir = "ASC",
					limitClauseSql		 = "",
					limitClauseOra		 = "",
					limitClauseOra1		 = "",
					limitClausePostgresOrHANA = "",
					typeClause = "(a.Type=0 OR a.Type=1)"
		
		Boolean		ok = true, isRightType = true,
					typeUser = FALSE, typeGroup = FALSE
		ObjRef		prgCtx = self.fPrgCtx
		Assoc		envelope = self.fEnvelope
		
		Boolean		isOracle = prgCtx.fDbConnect.IsOracle()
		Boolean		isPostgres = prgCtx.fDbConnect.IsPostgreSQL()
		Boolean		isHANA	   = prgCtx.fDbConnect.IsHANA()
		CAPICONNECT connection = prgCtx.fDbConnect.fConnection
		
		//
		// set up the orderBy assoc
		//
		orderBy.userID = "a.ID"
		orderBy.userName = "a.Name"
		orderBy.firstName = "a.FirstName"
		orderBy.lastName = "a.LastName"
		orderBy.groupID = "a.GroupID"
		orderBy.mailAddress = "a.MailAddress"
		//
		// External users are not permitted to do a user search
		//
		checkVal = $LLIAPI.UsersPkg.IsUserExternal(prgCtx, prgCtx.USession().fUserId)
		
		if (checkVal.ok == true)
			if (checkVal.isExternal == true)
				
				ok = FALSE
				errMsg = [RESTIMPL_ERRMSG.ExternalUsersCannotSearchUsers]
			end
		else
			
			ok = FALSE
			apiError = checkVal.apiError
			errMsg = checkVal.errMsg
		end
		//
		// get search limit
		//
		if(ok)
			
			limit = envelope.limit
			page = envelope.page
			
			if((limit <= 0) || (limit > 200))
				
				ok = FALSE
				errMsg = [RESTIMPL_ERRMSG.InvalidLimit]
			end
			
			if(ok && page <= 0)
				
				ok = FALSE
				errMsg = Str.Format([CSNODE_ERRMSG.CouldNotSetFeature1Value2MinimumValue3], "Page Number", page, 1)
			end
		end
		//
		// Convert the single sort parameter (<column_name>, asc_<column_name>, desc_<column_name>) 
		// into two sort parameters (column name, sort order).
		//
		if (ok && (IsDefined(envelope.sort)))
			
			sortColumn = envelope.sort
			if (envelope.sort[ 1:5 ] == "desc_")
				
				sortColumn = envelope.sort[ 6: ]
				dir = "DESC"
			elseif (envelope.sort[ 1:4 ] == "asc_")
				
				sortColumn = envelope.sort[ 5: ]
			end
			//
			// setting order based on the sort parameter the user passed in
			//	
			switch (sortColumn)
				
				case "id"
					
					order = orderBy.userID
				end
					
				case "name"
					
					order = orderBy.userName
				end
					
				case "first_name"
					
					order = orderBy.firstName
				end
				
				case "last_name"
					
					order = orderBy.lastName
				end
				
				case "group_id"
					
					order = orderBy.groupID
				end
					
				case "mailaddress"
					
					order = orderBy.mailAddress
				end
				
				default
					
					order = orderBy.userID
					envelope.sort = "id"
					dir = "ASC"
				end
			end
		end
		//
		// get search type - user, group or both
		//
		if (ok && IsDefined(envelope.where_type))
			
			if (Type(envelope.where_type) == IntegerType)
			
				typeList = { envelope.where_type }
			else
			
				typeList = envelope.where_type
			end
			
			for utype in typeList
				
				if (utype == UAPI.User)
					
					typeUser = true
				elseif (utype == UAPI.Group)
					
					typeGroup = true
				end
			end
			
			if (typeUser && typeGroup)
				
				//do nothing since it is the default
				
			elseif (typeUser && !typeGroup)
				
				typeClause = "a.Type=0"
			elseif (!typeUser && typeGroup)
				
				typeClause = "a.Type=1"
			elseif (!typeUser && !typeGroup)
				
				// if it's neither user or group, return empty results for the search
				isRightType = FALSE
			end
		end
		//
		// execute query
		//
		
		if(ok && isRightType)
			
			if (isOracle)
				
				limitClauseOra = " SELECT ID FROM (SELECT ID, RowNum rn FROM ("
				limitClauseOra1 = Str.Format(") WHERE RowNum <= %1) WHERE rn >= %2",  limit * page, (limit * (page - 1)) + 1)
				
				//Note: NULL values will always be sorted last, in order for the user to first see the sorted values that are defined. 
				//For example if a user does not have a first name defined it will be shown as NULL in the response. If sort = first_name the
				// response would first sort the Users with defined first names and the NULL first names last.
				//Below the query is being set up for Oracle to always sort the NULL values last.
				if (dir == "DESC")
					
					dir = "DESC NULLS LAST, a.ID"
				elseif (dir == "ASC")
					
					dir = "ASC NULLS LAST, a.ID" 
				end
			elseif (isPostgres || isHana)
				
				limitClausePostgresOrHana = Str.Format("LIMIT %1 OFFSET %2", limit, (page - 1) * limit)
				
				//Note: NULL values will always be sorted last, in order for the user to first see the sorted values that are defined. 
				//For example if a user does not have a first name defined it will be shown as NULL in the response. If sort = first_name the
				// response would first sort the Users with defined first names and the NULL first names last.
				//Below the query is being set up for Postgres and Hana to always sort the NULL values last.	
				if (dir == "DESC")
					
					dir = "DESC NULLS LAST, a.ID"
				elseif (dir == "ASC")
					
					dir = "ASC NULLS LAST, a.ID" 
				end
			else
				
				limitClauseSql = Str.Format("OFFSET %1 rows FETCH NEXT %2 rows only", limit * (page - 1), limit)
				//Note: NULL values will always be sorted last, in order for the user to first see the sorted values that are defined. 
				//For example if a user does not have a first name defined it will be shown as NULL in the response. If sort = first_name the
				// response would first sort the Users with defined first names and the NULL first names last.
				//Below the query is being set up for SQL to always sort the NULL values last.
				//Will also not need to setup this query if sorting by IDs.
				if (order != orderBy.userID)
					
					order = Str.format("CASE WHEN %1 IS NULL THEN 1 ELSE 0 END ASC, %2 ", order, order)
					if (dir == "DESC")
						
						dir = "DESC, a.ID"
					elseif (dir == "ASC")
						
						dir = "ASC, a.ID"
					end
				end
			end
			
			//
			// Get the search clause from the parameters in the envelope
			//
			concatSymbol = prgCtx.fDbConnect.SqlConcat()
			checkVal = self._GetSearchClause(envelope, concatSymbol)
			if (checkVal.ok == true)
				
				searchClauseResult = checkVal
			else
				
				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError
			end
			
			//
			// Get the number of results
			//
			if (ok)
				
				if(isFeature(self.fRequest, 'rootGroupID'))
					
					stmt = "SELECT COUNT(*) total_count FROM KUAF a inner join KUAFChildren c on c.ID = %3 and c.ChildID = a.ID WHERE %1 AND a.Deleted=0 %2"
					stmt = Str.Format(stmt, typeClause, searchClauseResult.searchClause, self.fRequest.rootGroupID)
				else
					
					stmt = "SELECT COUNT(*) total_count FROM KUAF a WHERE %1 AND a.Deleted=0 %2"
					stmt = Str.Format(stmt, typeClause, searchClauseResult.searchClause)
				end
				
				sqlResult = CAPI.Exec(connection, stmt, searchClauseResult.searchValues)
				if (IsNotError(sqlResult))
					
					// store the total_count in an Assoc feature so that GetPaging() will be able to read it later
					self.fData.total_count = sqlResult[ 1 ].total_count
				else
					
					ok = FALSE
					errMsg = checkVal.errMsg
					apiError = checkVal.apiError
				end
			end
			//
			// Get the search results
			//
			if (ok)
				
				if(isFeature(self.fRequest, 'rootGroupID'))
					
					stmt = "%1 SELECT a.ID FROM KUAF a inner join KUAFChildren c on c.ID = %9 and c.ChildID = a.ID WHERE %2 AND a.Deleted=0 %3 ORDER BY %4 %5 %6 %7 %8"
					stmt = Str.Format(stmt,
									limitClauseOra,
									typeClause,
									searchClauseResult.searchClause,
									order,
									dir,
									limitClauseOra1,
									limitClauseSql,
									limitClausePostgresOrHana,
									self.fRequest.rootGroupID)
				else
					
					stmt = "%1 SELECT ID FROM KUAF a WHERE %2 AND a.Deleted=0 %3 ORDER BY %4 %5 %6 %7 %8"
					stmt = Str.Format(stmt,
										limitClauseOra,
										typeClause,
										searchClauseResult.searchClause,
										order,
										dir,
										limitClauseOra1,
										limitClauseSql,
										limitClausePostgresOrHana)
				end
				
				sqlResult = CAPI.Exec (connection, stmt, searchClauseResult.searchValues)
				
				if (IsNotError(sqlResult))
					
					checkVal = $RESTIMPL.
						CSMemberFieldsSubsystem.
							GetMembers(prgCtx,
								self.fRequest,
								self.fEnvelope,
								RecArray.ColumnToList(sqlResult, "id"))
					
					if(checkVal.ok == true)
					
						data = checkVal.results
					else
					
						ok = FALSE
						errMsg = checkVal.errMsg
						apiError = checkVal.apiError
					end
				else
					
					ok = FALSE
					apiError = sqlResult
					errMsg = Error.ErrorToString(apiError)
				end
			end
		end
		//
		// set the search results to the output
		//
		if (ok)
			
			self.fResult = data
			self.fStatusCode = 200
			
		else
			
			self.SetError(errMsg, Undefined, 400, apiError)
			self.fStatusCode = 400
			
		end
	end
end