package REPORTS::Utils

public object ReportsUtils inherits REPORTS::ReportsRoot

	public function Assoc getReports(Object prgCtx, string groupOfReports = undefined)

		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		if( groupOfReports )
			sqlString = str.format( "select * from RP_Reports where GroupOfReports = N'%1'", groupOfReports )
		else
			sqlString = "select * from RP_Reports"
		end
		status = CAPI.Exec(connect.fConnection, sqlString)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not get Reports [%1]", sqlString)
		end
		
		return ret
	end
	
	public function Assoc getReport(Object prgCtx, Integer Id)
		
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "select * from RP_Reports where Id = :A1"
		
		status = CAPI.Exec(connect.fConnection, sqlString, Id)
		
		if isNotError(status) && Length(status) > 0
			
			ret.ok = True
			ret.errMsg = ""
			ret.report = Assoc.FromRecord(status[1])
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not get Report [%1]", sqlString)
		end
		return ret
	end
	
	public function Assoc getColumns(Object prgCtx, Integer repId)
		
		Dynamic		connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "select * from RP_Columns where ReportId=:A1 order by OrderNumber"
		
		status = CAPI.Exec(connect.fConnection, sqlString, repId)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not get Columns [%1]", sqlString)
		end
		
		return ret
	end
	
	public function Assoc getParameters(Object prgCtx, Integer repId)
		
		Dynamic		connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "select * from RP_Parameters where ReportId=:A1 order by OrderNumber"
		
		status = CAPI.Exec(connect.fConnection, sqlString, repId)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not get Parameters [%1]", sqlString)
		end
		
		return ret
	end
	
	public function Assoc getAccess(Object prgCtx, Integer repId)
		
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "select * from RP_Access where ReportId=:A1"
		
		status = CAPI.Exec(connect.fConnection, sqlString, repId)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not get Parameters [%1]", sqlString)
		end
		
		return ret
	end
	
	public function Assoc removeParameterData(Object prgCtx, Integer Id)
		
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "delete RP_Parameters where Id=:A1"
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString, Id)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not remove Parameter [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end
	
	public function Assoc removeColumnData(Object prgCtx, Integer Id)
		
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "delete RP_Columns where Id=:A1"
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString, Id)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not remove Column [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end

	public function Assoc removeAccessData(Object prgCtx, Integer Id)
		
		Dynamic		connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "delete RP_Access where Id=:A1"
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString, Id)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not remove Access [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end
	
	public function Assoc removeReportData(Object prgCtx, Integer Id)
		
		Dynamic		connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "delete RP_Parameters where ReportId = :A1"
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString, Id)
		
		if isNotError(status)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not remove Parameters [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
			
			return ret
		end
		
		sqlString = "delete RP_Columns where ReportId = :A1"
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString, Id)
		
		if isNotError(status)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not remove Columns [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
			
			return ret
		end
		
		sqlString = "delete RP_Access where ReportId = :A1"
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString, Id)
		
		if isNotError(status)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not remove Access [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
			return ret
		end
		
		sqlString = "delete RP_Reports where Id = :A1"
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString, Id)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not remove Report [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end

	public function Assoc updateReports(Object prgCtx, Assoc reportData)
		
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "update RP_Reports " + \
			"set Title = N'%1', " + \
			"SQLQuery = %2, " + \
			"ExcelExport = %3, " + \
			"PDFExport = %4, " + \
			"PageSize = %5, " + \
			"AccessAll = %6, " + \
			"RowTemplate = %7, " + \
			"GroupOfReports = %9, " + \
			"AfterRendering = %(10), " + \
			"CSSstyles = %(11) " + \
			"where Id = %8"
		sqlString = Str.Format( sqlString, 
			reportData.Title,
			Str.Quote(reportData.SQLQuery),
			(reportData.ExcelExport ? 1 : 0),
			(reportData.PDFExport ? 1 : 0),
			Str.StringToInteger(reportData.PageSize),
			(reportData.AccessAll ? 1 : 0),
			Str.Quote(reportData.RowTemplate),
			reportData.Id,
			( reportData.templateGroup ) ? "N'" + reportData.templateGroup + "'" : 'NULL',
			( reportData.AfterRenderingScript ) ? "N" + Str.Quote(reportData.AfterRenderingScript) + "" : 'NULL',
			( reportData.CSSstyles ) ? "N" + Str.Quote(reportData.CSSstyles) + "" : 'NULL'
		)
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
			
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not update Report Data [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end
	
	public function Assoc updateParameters(Object prgCtx, Assoc parameterData)
		
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "update RP_Parameters set Title = N'%1', DataType = N'%2', SQLTag = N'%3', OrderNumber = %4, SQLDataList = N'%5' where Id = %6"
		
		CAPI.StartTransaction(connect.fConnection)
		String sqlDataList = Str.ReplaceAll(parameterData.SQLDataList, "'", "''")
		String query = str.format(sqlString, parameterData.Title, parameterData.DataType, parameterData.SQLTag, parameterData.OrderNumber, sqlDataList, parameterData.Id)
		status = CAPI.Exec(connect.fConnection, query)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not update Parameter Data [%1]", query)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		return ret
	end
	
	public function Assoc updateColumns(Object prgCtx, Assoc columnData)

		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "update RP_Columns " +
			"set DataField = :A1, " +
			"Title =  :A2, " +
			"Aggregate = :A3, " +
			"FooterTemplate = :A4, " +
			"GroupFooterTemplate = :A5, " +
			"GroupHeaderTemplate = :A6, " +
			"MergeColumnTitle = :A7," +
			"DataType = :A8, " +
			"Template = :A9, " +
			"OrderNumber = :A10, " +
			"ColumnWidth = :A11, " +
			"Groupable = :A12 " +
			"where Id = :A13"
		
		CAPI.StartTransaction(connect.fConnection)
		dynamic groupable = ( columnData.Groupable ) ? 1 : 0

		status = CAPI.Exec(connect.fConnection, sqlString, columnData.DataField, \// 1
																	columnData.Title, \// 2
																	columnData.Aggregate, \// 3
																	columnData.FooterTemplate, \// 4
																	columnData.GroupFooterTemplate, \// 5
																	columnData.GroupHeaderTemplate, \// 6
																	columnData.MergeColumnTitle, \// 7
																	columnData.DataType, \// 8
																	columnData.Template, \// 9
																	columnData.OrderNumber, \// 10
																	columnData.ColumnWidth, \// 11
																	groupable, \// 12
																	columnData.Id // 13 
																	 )
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not update Column Data [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end
	
	public function Assoc updateAccess(Object prgCtx, Assoc accessData)
		
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "update RP_Access set UserOrGroupId = :A1 where Id = :A2"
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString, accessData.UserOrGroupId, accessData.Id)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not update Access Data [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end
	
	public function Assoc addReports(Object prgCtx, Assoc reportData)
		
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		//Dynamic dbName
		//dbName = $Kernel.SystemPreferences.GetPrefGeneral('DftConnection')
		//Dynamic dbRec = $LLIApi.DbInfoPkg.FindRec( dbName )
		//String	dbtype = dbRec.servType
		
		sqlString = "insert into RP_Reports (Title, SQLQuery, ExcelExport, PDFExport, PageSize, AccessAll, RowTemplate, GroupOfReports, AfterRendering ) " + \
			"values (N'%1', '%2', %3, %4, %5, %6, '', %7, %8)"
		sqlString = Str.Format(sqlString,
			reportData.Title,
			"",
			(reportData.ExcelExport ? 1 : 0),
			(reportData.PDFExport ? 1 : 0),
			(reportData.PageSize ) ? Str.StringToInteger(reportData.PageSize) : '0',
			(reportData.AccessAll ? 1 : 0),
			( reportData.templateGroup ) ? "N'" + reportData.templateGroup + "'" : 'NULL',
			( reportData.AfterRenderingScript ) ? "N'" + reportData.AfterRenderingScript + "'" : 'NULL'
		)
		CAPI.StartTransaction(connect.fConnection)
		status = CAPI.Exec(connect.fConnection, sqlString)
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not add Report Data [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end
	
	public function Assoc addImportReports(Object prgCtx, Assoc reportData)

		Dynamic		connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "insert into RP_Reports (Title, SQLQuery, ExcelExport, PDFExport, PageSize, AccessAll, RowTemplate) values ('%1', %2, %3, %4, %5, %6, '')"
		sqlString = Str.Format(sqlString, reportData.Title, Str.Quote(reportData.SQLQuery), (reportData.ExcelExport ? 1 : 0), (reportData.PDFExport ? 1 : 0), Str.StringToInteger(reportData.PageSize), (reportData.AccessAll ? 1 : 0))
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString)
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
			
			status = CAPI.Exec(connect.fConnection, "select max(Id) as Id from RP_Reports")
			if isNotError(status)
				ret.id = status[1].Id
			else
				ret.ok = False
				ret.errMsg = Str.Format("SQL Error: Could not get added Report Id [%1]", "select max(Id) as Id from RP_Reports")
			end
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not add Report Data [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end
	
	public function Assoc addParameters(Object prgCtx, Assoc parameterData, Integer reportId)
		
		Dynamic		connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "insert into RP_Parameters (ReportId, Title, DataType, SQLTag, OrderNumber, SQLDataList) values (:A1, :A2, :A3, :A4, :A5, :A6)"
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString, reportId, parameterData.Title, parameterData.DataType, parameterData.SQLTag, parameterData.OrderNumber, parameterData.SQLDataList)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not add Parameter Data [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end
	
	public function Assoc addColumns(Object prgCtx, Assoc columnData, Integer reportId)
		
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
			
		sqlString = "insert into RP_Columns (ReportId, DataField, Title, Aggregate, FooterTemplate, GroupFooterTemplate, GroupHeaderTemplate, MergeColumnTitle, DataType, Template, OrderNumber, ColumnWidth, Groupable ) " +
			"values (%1, N'%2', N'%3', N'%4', N'%5', N'%6', N'%7', N'%8', N'%9', N'%(10)', %(11), %(12), %(13))"
		
		sqlString = str.format(sqlString,
					reportId, \ //1
					columnData.DataField, \ //1
					columnData.Title, \ //3
					columnData.Aggregate, \//4
					columnData.FooterTemplate, \ //5
					columnData.GroupFooterTemplate, \ //6
					columnData.GroupHeaderTemplate, \ //7
					columnData.MergeColumnTitle, \ //8
					columnData.DataType, \ //9
					columnData.Template, \ //10
					columnData.OrderNumber, \ //11
					columnData.ColumnWidth,\ //12
					( columnData.Groupable ) ? 1 : 0)
		CAPI.StartTransaction(connect.fConnection)
			
		status = CAPI.Exec(connect.fConnection, sqlString)
			
		if isNotError(status)
				
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
				
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
				
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not add Column Data [%1]", sqlString)
				
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
			
		return ret
	end
	
	public function Assoc addAccess(Object prgCtx, Assoc accessData, Integer reportId)
		
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		sqlString = "insert into RP_Access (ReportId, UserOrGroupId) values(:A1, :A2)"
		
		CAPI.StartTransaction(connect.fConnection)
		
		status = CAPI.Exec(connect.fConnection, sqlString, reportId, accessData.UserOrGroupId)
		
		if isNotError(status)
			
			ret.ok = True
			ret.errMsg = ""
			ret.data = status
			
			CAPI.EndTransaction(connect.fConnection, CAPI.COMMIT)
		else
			
			ret.ok = False
			ret.errMsg = Str.Format("SQL Error: Could not add Access Data [%1]", sqlString)
			
			CAPI.EndTransaction(connect.fConnection, CAPI.ROLLBACK)
		end
		
		return ret
	end
	
	public function Assoc reportIsAvailable (Object prgCtx, Integer reportId)
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		Record		r, rr
		RecArray	access
		
		ret.ok = True
		ret.available = False
		
		status = .getAccess(prgCtx, reportId)
		
		if status.ok
			access = status.data
			sqlString = "with tree (ID, ChildID) " + \
							"as ( " + \
								"select KC1.ID, KC1.ChildID from KUAFChildren KC1 where KC1.ChildID = :A1 " + \
								"union all " + \
								"select KC2.ID, KC2.ChildID  from KUAFChildren KC2 " + \
									"inner join tree on tree.ID = KC2.ChildID " + \
							") " + \
						"select tree.ID from tree"
			status = CAPI.Exec(connect.fConnection, sqlString, prgCtx.fUSession.fUserId)
			if isNotError(status)
				for r in access
					for rr in status
						if rr.ID == r.UserOrGroupId || 1000 == prgCtx.fUSession.fUserId
							ret.available = True
							break
						end
					end
				end
			else
				ret.ok = False
				ret.errMsg = Str.Format("SQL Error: Could get Current User's Groups [%1]", sqlString)
			end
		else
			ret = status
		end
		
		return ret
	end
	
	public function Assoc getDateFormat()
		Assoc retVal = Assoc.CreateAssoc()
		
		Dynamic		result
		
		retVal.ok = false
		retVal.errMsg = ''
		result = $Kernel.SystemPreferences.GetPrefLocale( 'ShortDateFormat' )
		
		if ( IsDefined( result ) && IsNotError( result ) )
			String dateFormat = result
			dateFormat = Str.ReplaceAll(dateFormat, '%m', 'MM')
			dateFormat = Str.ReplaceAll(dateFormat, '%b', 'MMM')
			dateFormat = Str.ReplaceAll(dateFormat, '%B', 'MMMM')
			dateFormat = Str.ReplaceAll(dateFormat, '%d', 'dd')
			dateFormat = Str.ReplaceAll(dateFormat, '%y', 'yy')
			dateFormat = Str.ReplaceAll(dateFormat, '%Y', 'yyyy')
			
			retVal.dateFormat = '{0:' + dateFormat + '}'
			retVal.ok = true
			retVal.errMsg = ''
			
			result = $Kernel.SystemPreferences.GetPrefLocale( 'ShortTimeFormat' )
			if ( IsDefined( result ) && IsNotError( result ) )
				String timeFormat = result
				timeFormat = Str.ReplaceAll(timeFormat, '%H', 'HH')
				timeFormat = Str.ReplaceAll(timeFormat, '%I', 'hh')
				timeFormat = Str.ReplaceAll(timeFormat, '%M', 'mm')
				timeFormat = Str.ReplaceAll(timeFormat, '%p', 'tt')
				
				retVal.timeFormat = '{0:' + timeFormat + '}'
				retVal.dateTimeFormat = '{0:' + dateFormat + ' ' + timeFormat + '}'
			end
		else
			retVal.errMsg = 'Error retrieving Date Format'
			retVal.errorDetails = result
		end
		
		return retVal
	end
	
	public function Assoc getUserGonfigs (Object prgCtx, Integer userID)
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		ret
		Dynamic		status
		String		sqlString
		
		ret.ok = True
		ret.data = undefined
		
		sqlString = str.format("select [Id], [ReportId], [ConfigName], [Config] from [RP_UsersConfig] where [UserId] = %1", userID)
		status = CAPI.Exec(connect.fConnection, sqlString) 
		if isNotError(status)
			ret.ok = true
			ret.data = status
		else
			ret.ok = false
			ret.errMsg = Str.Format("SQL Error: Could get Current User's Groups [%1]", sqlString)
		end
		return ret
	end
end
