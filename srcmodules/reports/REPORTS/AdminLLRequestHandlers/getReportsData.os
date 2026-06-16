package REPORTS::AdminLLRequestHandlers

public object getReportsData inherits WEBLL::LLRequestHandler

	override 	Boolean fEnabled = True
	override	String	fFuncPrefix = 'admin'

	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		Assoc		reportsData	= Assoc.CreateAssoc();
		Assoc		response = Assoc.CreateAssoc();
		Assoc		status, report, column, parameter, access
		Record 		r, rr
		List		l, reportsList
		RecArray	reports
		
		response.ok = True
		status = $REPORTS.ReportsUtils.getReports(prgCtx)
		
		if status.ok
		
			reportsData.count = Length(status.data)
			reports = status.data
			
			reportsList = {}
			
			for r in reports
				report = Assoc.CreateAssoc()
				report.Id = r.Id
				report.Title = r.Title
				report.SQLQuery = r.SQLQuery
				report.ExcelExport = (r.ExcelExport == 1)
				report.PDFExport = (r.PDFExport == 1)
				report.PageSize = r.PageSize
				report.AccessAll = (r.AccessAll == 1)
				report.RowTemplate = r.RowTemplate
				report.templateGroup = r.GroupOfReports
				report.AfterRenderingScript = r.AfterRendering
				report.CSSstyles = r.CSSstyles
				
				status = $REPORTS.ReportsUtils.getColumns(prgCtx, r.Id)
				if status.ok
					l = {}	
					if Length(status.data) > 0
						for rr in status.data
							column = Assoc.CreateAssoc()
							column.Id = rr.Id
							column.ReportId = rr.ReportId
							column.DataField = rr.DataField
							column.Title = rr.Title
							column.Aggregate = rr.Aggregate
							column.FooterTemplate = rr.FooterTemplate
							column.GroupFooterTemplate = rr.GroupFooterTemplate
							column.GroupHeaderTemplate = rr.GroupHeaderTemplate
							column.MergeColumnTitle = rr.MergeColumnTitle
							column.DataType = rr.DataType
							column.Template = rr.Template
							column.OrderNumber = rr.OrderNumber
							column.Groupable = rr.Groupable
							column.ColumnWidth = rr.ColumnWidth
							l = List.SetAdd(l, column)
						end
					end
					report.columns = l
				else
					response = status
					break
				end
				
				status = $REPORTS.ReportsUtils.getParameters(prgCtx, r.Id)
				if status.ok
					l = {}
					if Length(status.data) > 0
						for rr in status.data
							parameter = Assoc.CreateAssoc()
							parameter.Id = rr.Id
							parameter.ReportId = rr.ReportId
							parameter.Title = rr.Title
							parameter.DataType = rr.DataType
							parameter.SQLDataList = rr.SQLDataList
							parameter.SQLTag = rr.SQLTag
							parameter.OrderNumber = rr.OrderNumber
							l = List.SetAdd(l, parameter)
						end
					end
					report.parameters = l
				else
					response = status
					break
				end
				
				status = $REPORTS.ReportsUtils.getAccess(prgCtx, r.Id)
				if status.ok
					l = {}
					if Length(status.data) > 0
						for rr in status.data
							access = Assoc.CreateAssoc()
							access.Id = rr.Id
							access.ReportId = rr.ReportId
							access.UserOrGroupId = rr.UserOrGroupId
							l = List.SetAdd(l, access)
						end
					end
					report.access = l
				else
					response = status
					break
				end
				
				reportsList = List.SetAdd(reportsList, report)
				
			end
			
		else
			
			response = status
		end
		
		if response.ok		
			reportsData.reports = reportsList
			response.reportsData = reportsData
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