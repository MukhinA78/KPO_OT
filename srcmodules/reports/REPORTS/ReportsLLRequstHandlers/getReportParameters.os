package REPORTS::ReportsLLRequstHandlers

public object getReportParameters inherits WEBLL::LLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'reports'
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		Dynamic 	connect = prgCtx.fDBConnect
		Assoc		response = Assoc.CreateAssoc();
		Assoc		status, item
		Record 		r
		List		itemsList
		RecArray	params, result
		String		sqlString
		
		response.ok = True
		
		if IsFeature(request, "Id")
			
			status = $REPORTS.ReportsUtils.getParameters(prgCtx, Str.StringToInteger(request.Id))
			
			if status.ok
				
				params = status.data
				
				itemsList = {}
				
				for r in params
					item = Assoc.CreateAssoc()
							
					item.css = (r.DataType == "Boolean" ? "class-checkbox" : "k-textbox field")
					item.label = r.Title
					item.name = Str.ReplaceAll(r.Title, " ", "")
					item.id = Str.ReplaceAll(r.Title, " ", "")
					item.value = ""
					item.requered = False
					item.date = (r.DataType == "Date" || r.DataType == "DateTime")
					item.number = (r.DataType == "Number")
					item.boolean = (r.DataType == "Boolean")
					item.sqlDataList = (r.DataType == "SQLQuery")
					item.sqlDataMult = (r.DataType == "SQLQueryM")
					item.sqlDataListByID = (r.DataType == "SQL(By ID)")
					item.isStrLike = (r.DataType == "StrLike")
					item.dateRange = False
					item.disabled = False
					item.type = (r.DataType == "Boolean" ? "checkbox" : "text")
					item.tag = r.SQLTag
					
					if item.sqlDataList
						if IsDefined(r.SQLDataList) && r.SQLDataList != ""
							sqlString = r.SQLDataList
							result = CAPI.Exec(connect.fConnection, sqlString)
							if IsError(result)
								response.ok = False;
								response.errMsg = Str.Format("SQL Error: Could not get Parameter Data List [%1]", sqlString) 
							else
								item.dataList = result
							end
						else
							response.ok = False;
							response.errMsg = "SQL Query for Data List not filled..."
						end
					end
					
					if item.sqlDataListByID
						if IsDefined(r.SQLDataList) && r.SQLDataList != ""
							sqlString = r.SQLDataList
							result = CAPI.Exec(connect.fConnection, sqlString)
							if IsError(result)
								response.ok = False;
								response.errMsg = Str.Format("SQL Error: Could not get Parameter Data List [%1]", sqlString) 
							else
								item.dataList = result
							end
						else
							response.ok = False;
							response.errMsg = "SQL Query for Data List not filled..."
						end
					end
					
					if item.sqlDataMult
						if IsDefined(r.SQLDataList) && r.SQLDataList != ""
							sqlString = r.SQLDataList
							result = CAPI.Exec(connect.fConnection, sqlString)
							if IsError(result)
								response.ok = False;
								response.errMsg = Str.Format("SQL Error: Could not get Parameter Data Multi [%1]", sqlString) 
							else
								item.dataList = result
							end
						else
							response.ok = False;
							response.errMsg = "SQL Query for Data List not filled..."
						end
					end
					
					itemsList = List.SetAdd(itemsList, item)
				end
				
			else 
				
				response = status
			
			end
			
			if response.ok
				
				response.fields = itemsList
				response.columns =  $REPORTS.ReportsUtils.getColumns(prgCtx, Str.StringToInteger(request.Id))
			end
		else
			response.ok = False;
			response.errMsg = "There is no parameter 'Id' in Request"
		end
		
		Dynamic js = Web.ToJSON(response)
		Web.Write(ctxOut, $WebLL.JSONUtils.GetJSONHeader(.fExtraHeaders))
		Web.Write(ctxOut, js)
		
		if (Type(ctxOut) == Socket.SocketType)
			
			Socket.Close(ctxOut)
			.fSocketClosed = true
		end
		
		return response
	end
end
