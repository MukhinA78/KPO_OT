package REPORTS::ReportsLLRequstHandlers

public object getReportSettings inherits WEBLL::LLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'reports'

	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
		
		Object		prgCtx = .PrgSession()
		Assoc		response = Assoc.CreateAssoc(),
					data = Assoc.CreateAssoc(),
					status, report, column, subcolumn, 
					excel, pdf, margin, schema, model, 
					fields, field, aggregate, filterable,
					modelR
		Dynamic		r, rr
		List		columnsList, subcolumnsList, toolbar, aggregates
		RecArray	result
		Dynamic		columns
		Integer		h, i
		String		sqlString, value, dateFormat, dateTimeFormat
		
		//String lang = "en_US"
		//Assoc res
		//if IsDefined(prgCtx)
		//	res=.fPrgCtx.GetUserLanguage()
		//	if res.ok
		//		lang = res.userLanguage
		//	end
		//end
		
		response.ok = True
		
		if !IsFeature(request, "Id")
			response.ok = False;
			response.errMsg = "There is no parameter 'Id' in Request"
		end
		if response.ok
			if !IsFeature(request, "model")
				response.ok = False;
				response.errMsg = "There is no parameter 'model' in Request"
			end
		end
		
		if response.ok
			status = $REPORTS.ReportsUtils.getReport(prgCtx, Str.StringToInteger(request.Id))
			if status.ok
				report = status.report
			else
				response = status
			end
		end
		
		if response.ok
			
			modelR = Web.FromJSON(request.model)
			if (isFeature(modelR, 'userColumnsData'))
				
				columns = modelR.userColumnsData
			else
				status = $REPORTS.ReportsUtils.getColumns(prgCtx, Str.StringToInteger(request.Id))
				if status.ok
					columns = status.data
				else
					response = status
				end
			end
		end
		
		if response.ok
			status = $REPORTS.ReportsUtils.getDateFormat()
			if status.ok
				dateFormat = status.dateFormat
				dateTimeFormat = status.dateTimeFormat
			else
				response = status
			end
		end
		
		if response.ok
			for h = 1 to Length(columns)
				r = columns[h]
				if IsUndefined(r.Id)
					break
				end
				column = Assoc.CreateAssoc()
				if r.MergeColumnTitle
					column.title = r.MergeColumnTitle
					subcolumnsList = {}
					for i = h to Length(columns)
						rr = columns[i]
						if IsUndefined(rr.Id)
							break
						end
						if rr.MergeColumnTitle == r.MergeColumnTitle
							subcolumn = Assoc.CreateAssoc()
							subcolumn.title = rr.Title
							subcolumn.field = rr.DataField
							if rr.DataType == "Date"
								subcolumn.format = dateFormat
								filterable.ui = "datetimepicker"
								subcolumn.filterable = filterable
							end
							if rr.DataType == "DateTime"
								subcolumn.format = dateTimeFormat
								filterable.ui = "datetimepicker"
								subcolumn.filterable = filterable
							end
							if rr.Aggregate != "none"
								subcolumn.aggregates = rr.Aggregate
							end
							if (IsDefined(rr.FooterTemplate) && rr.FooterTemplate != "")
								subcolumn.footerTemplate = rr.FooterTemplate
							end
							if (IsDefined(rr.GroupFooterTemplate) && rr.GroupFooterTemplate != "")
								subcolumn.groupFooterTemplate = rr.GroupFooterTemplate
							end
							if (IsDefined(rr.GroupHeaderTemplate) && rr.GroupHeaderTemplate != "")
								subcolumn.groupHeaderTemplate = rr.GroupHeaderTemplate
							end
							if (IsDefined(rr.Template) && rr.Template != "")
								subcolumn.template = rr.Template
							end
							if (IsDefined(rr.ColumnWidth))
								subcolumn.width = rr.ColumnWidth
							end
							//subcolumn.groupable = ( rr.Groupable ) ? 1 : 0
							subcolumnsList = List.SetAdd(subcolumnsList, subcolumn)
							RecArray.DropRecord(columns, i)
							i-=1
							h-=1
						end
					end
					column.columns = subcolumnsList
				else
					column.title = r.Title
					column.field = r.DataField
				
					if r.DataType == "Date"
						column.format = dateFormat
						filterable.ui = "datetimepicker"
						column.filterable = filterable
					end
					if r.DataType == "DateTime"
						column.format = dateTimeFormat
						filterable.ui = "datetimepicker"
						column.filterable = filterable
					end
					if r.Aggregate != "none"
						column.aggregates = r.Aggregate
					end
					if (IsDefined(r.FooterTemplate) && r.FooterTemplate != "")
						column.footerTemplate = r.FooterTemplate
					end
					if (IsDefined(r.GroupFooterTemplate) && r.GroupFooterTemplate != "")
						column.groupFooterTemplate = r.GroupFooterTemplate
					end
					if (IsDefined(r.GroupHeaderTemplate) && r.GroupHeaderTemplate != "")
						column.groupHeaderTemplate = r.GroupHeaderTemplate
					end
					if (IsDefined(r.Template) && r.Template != "")
						column.template = r.Template
					end
					if (IsDefined(r.ColumnWidth))
						column.width = r.ColumnWidth
					end
					
				end
				column.groupable = ( r.Groupable ) ? 1 : 0
				columnsList = List.SetAdd(columnsList, column)
			end
			data.columns = columnsList
		end
		
		if response.ok
			toolbar = {}
			if report.ExcelExport
				toolbar = List.SetAdd(toolbar, "excel")
				excel.fileName = report.Title + ".xlsx"
				excel.allPages = True
				excel.filterable = True
	 			excel.collapsible = True
				data.excel = excel
			end
			if report.PDFExport
				toolbar = List.SetAdd(toolbar, "pdf")
				pdf.fileName = report.Title + ".pdf"
				pdf.title = report.Title
				pdf.allPages = True
				pdf.avoidLinks = True
				pdf.paperSize = "A4"
				margin.top = "2cm"
				margin.left = "1cm"
				margin.right = "1cm"
				margin.bottom = "1cm"
				pdf.margin = margin
				pdf.landscape = True
				pdf.repeatHeaders = True
				pdf.scale = 0.8
				data.pdf = pdf
			end
			if Length(toolbar) > 0
				data.toolbar = toolbar
			end
		end
		
		if response.ok
			status = $REPORTS.ReportsUtils.getColumns(prgCtx, Str.StringToInteger(request.Id))
			if status.ok
				columns = status.data
			else
				response = status
			end
		end
		
		if response.ok
			for r in columns
				field = Assoc.CreateAssoc()
				if r.DataType == "DateTime"
					field.type = "date"		
				else
					field.type = Str.Lower(r.DataType)
				end
				fields.(r.DataField) = field
				aggregate = Assoc.CreateAssoc()
				aggregate.field = r.DataField
				aggregate.aggregate = r.Aggregate
				if r.Aggregate != "none"
					aggregates = List.SetAdd(aggregates, aggregate)
				end
			end
			model.fields = fields
			schema.model = model
			data.schema = schema
			data.aggregate = aggregates
		end
		
		assoc replacedTags
		if response.ok
			
			sqlString = report.SQLQuery
			modelR = Web.FromJSON(request.model)
			if (isFeature(modelR, 'userColumnsData'))
				
				
			end
			replacedTags = modelR.replacedTags
			
			for i = 1 to Length(modelR.fields)
				
				if(modelR.fields[i].id == 'clearFiltersBtn')
					continue
				end
				
				if modelR.fields[i].isStrLike
					
					value = modelR.fields[i].value
				elseif modelR.fields[i].date
					
					value = prgCtx.fDBConnect.SqlDate(Str.StringToValue(modelR.fields[i].value))
					if value == ""
						value = "null"
					end
				elseif modelR.fields[i].number
					
					value = IsDefined(modelR.fields[i].value) ? Str.String(modelR.fields[i].value) : "null"
				elseif modelR.fields[i].boolean
					
					value = modelR.fields[i].value ? "1" : "0"
				elseif modelR.fields[i].sqlDataMult
					
					if Length(modelR.fields[i].value) > 0
						
						value = "in (N'" + Str.Join(modelR.fields[i].value,"', N'")+ "')"
					else
						
						value = "like '%'"
					end
				elseif modelR.fields[i].sqlDataListByID
					
					if (isDefined(modelR.fields[i].value))
						
						value = str.string(modelR.fields[i].value)
					else
						
						value = "null"
					end
				else
					
					if (modelR.fields[i].value == "")
						
						value = Str.Quote( "%" )
					else
						
						value = Str.Quote( modelR.fields[i].value )
					end
				end
				
				sqlString = Str.ReplaceAll(sqlString, modelR.fields[i].tag, value)
			end
			sqlString = Str.ReplaceAll(sqlString, '?', '%')
			
			dynamic repKey
			list replacedKeys = assoc.keys( replacedTags )
			for repKey in replacedKeys
				string	_from = str.string( str.format( "{%1}", repKey ) ),
						_to = str.string( replacedTags.( repKey ) )
				sqlString = Str.ReplaceAll( sqlString, _from, _to )
			end
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlString)
			if IsError(result)
				response.ok = false
				response.errMsg = Str.Format("SQL Error: Could not get Report Results [%1]", sqlString)
			end
		end
		
		if response.ok
			data.pageSize = report.PageSize
			data.dataSource = result
			data.rowTemplate = report.RowTemplate
			data.dateFormat = dateFormat
			data.dateTimeFormat = dateTimeFormat
			data.AfterRenderingScript = report.AfterRendering
			data.CSSstyles = report.CSSstyles
			response.data = data
		end
		
		Dynamic js = Web.ToJSON(response)
		Web.Write(ctxOut, $WebLL.JSONUtils.GetJSONHeader(.fExtraHeaders));
		Web.Write(ctxOut, js);
		
		if (Type(ctxOut) == Socket.SocketType)
			
			Socket.Close(ctxOut)
			.fSocketClosed = true
		end
		
		return response
	end
end