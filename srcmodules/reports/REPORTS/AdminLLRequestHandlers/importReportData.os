package REPORTS::AdminLLRequestHandlers

public object importReportData inherits WEBLL::LLRequestHandler
	
	override 	Boolean fEnabled = True
	override	String	fFuncPrefix = 'admin'

	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		Assoc		reportData;
		Assoc		response = Assoc.CreateAssoc();
		Assoc		status, column, parameter
		Integer		i, currentParametersLength, currentColumnsLength, id
		RecArray	currentParameters, currentColumns
		
		response.ok = True
		if (IsFeature(request, "importData") && IsFeature(request, "id"))
			id = Str.StringToInteger(request.id)
			reportData = Web.FromJSON(request.importData) 
			if id != 0
				reportData.Id = id;
				status = $REPORTS.ReportsUtils.updateReports(prgCtx, reportData)
			else
				status = $REPORTS.ReportsUtils.addImportReports(prgCtx, reportData)
				if status.ok
					reportData.Id = status.id
				end
			end
			
			if status.ok
				status = $REPORTS.ReportsUtils.getParameters(prgCtx, reportData.Id)
				if status.ok
					currentParameters = status.data
					currentParametersLength = Length(currentParameters)
					
					if currentParametersLength > reportData.parameters.length
						for i = 0 to reportData.parameters.length - 1
							parameter = reportData.parameters.(Str.ValueToString(i))
							parameter.Id = currentParameters[i + 1].Id
							status  = $REPORTS.ReportsUtils.updateParameters(prgCtx, parameter)
							if !status.ok
								response = status
								break
							end
						end
						for i = reportData.parameters.length + 1 to currentParametersLength
							status  = $REPORTS.ReportsUtils.removeParameterData(prgCtx, currentParameters[i].Id)
						end
					end
					if currentParametersLength < reportData.parameters.length
						for i = 0 to currentParametersLength - 1
							parameter = reportData.parameters.(Str.ValueToString(i))
							parameter.Id = currentParameters[i + 1].Id
							status  = $REPORTS.ReportsUtils.updateParameters(prgCtx, parameter)
							if !status.ok
								response = status
								break
							end
						end 
						for i = currentParametersLength to reportData.parameters.length - 1
							parameter = reportData.parameters.(Str.ValueToString(i))
							status  = $REPORTS.ReportsUtils.addParameters(prgCtx, parameter, reportData.Id)
							if !status.ok
								response = status
								break
							end
						end
					end
					if 	currentParametersLength == reportData.parameters.length
						for i = 0 to currentParametersLength - 1
							parameter = reportData.parameters.(Str.ValueToString(i))
							parameter.Id = currentParameters[i + 1].Id
							status  = $REPORTS.ReportsUtils.updateParameters(prgCtx, parameter)
							if !status.ok
								response = status
								break
							end
						end
					end
				else
					response = status
				end
				
				if status.ok
					status = $REPORTS.ReportsUtils.getColumns(prgCtx, reportData.Id)
					if status.ok
						currentColumns = status.data
						currentColumnsLength = Length(currentColumns)
						
						if currentColumnsLength > reportData.columns.length
							for i = 0 to reportData.columns.length - 1
								column = reportData.columns.(Str.ValueToString(i))
								column.Id = currentColumns[i + 1].Id
								status  = $REPORTS.ReportsUtils.updateColumns(prgCtx, column)
								if !status.ok
									response = status
									break
								end
							end
							for i = reportData.columns.length + 1 to currentColumnsLength
								status  = $REPORTS.ReportsUtils.removeColumnData(prgCtx, currentColumns[i].Id)
							end
						end					
						if currentColumnsLength < reportData.columns.length
							for i = 0 to currentColumnsLength - 1
								column = reportData.columns.(Str.ValueToString(i))
								column.Id = currentColumns[i + 1].Id
								status  = $REPORTS.ReportsUtils.updateColumns(prgCtx, column)
								if !status.ok
									response = status
									break
								end
							end
							for i = currentColumnsLength to reportData.columns.length - 1
								column = reportData.columns.(Str.ValueToString(i))
								status  = $REPORTS.ReportsUtils.addColumns(prgCtx, column, reportData.Id)
								if !status.ok
									response = status
									break
								end
							end
						end					
						if 	currentColumnsLength == reportData.columns.length
							for i = 0 to currentColumnsLength - 1
								column = reportData.columns.(Str.ValueToString(i))
								column.Id = currentColumns[i + 1].Id
								status  = $REPORTS.ReportsUtils.updateColumns(prgCtx, column)
								if !status.ok
									response = status
									break
								end
							end
						end
					else
						response = status
					end
				end
			else
				response = status
			end	
		
		else
			response.ok = False
			response.errMsg = "Could not retrieve 'reportData', 'id' params in Request"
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
