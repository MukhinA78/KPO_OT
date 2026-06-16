package REPORTS::AdminLLRequestHandlers

public object saveReportData inherits WEBLL::LLRequestHandler
	
	override 	Boolean fEnabled = True
	override	String	fFuncPrefix = 'admin'
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		Assoc		reportData;
		Assoc		response = Assoc.CreateAssoc();
		Assoc		status, column, parameter, access
		Integer		i
		
		response.ok = True
		if (IsFeature(request, "reportData"))
			reportData = Web.FromJSON(request.reportData) 
			status = $REPORTS.ReportsUtils.updateReports(prgCtx, reportData)
			
			if status.ok
				
				if (Type(reportData.parameters) == Assoc.AssocType)
					dynamic keyP
					for keyP in Assoc.keys(reportData.parameters)
						
						if (keyP != 'length' && keyP != '_events')
							
							parameter = reportData.parameters.(keyP)
							if parameter.Id != "" && !IsUndefined(parameter.Id)
								
								status  = $REPORTS.ReportsUtils.updateParameters(prgCtx, parameter)
								if !status.ok
									
									response = status
									break
								end
							end
							if !isDefined(parameter.Id) || parameter.Id == ""
								
								status  = $REPORTS.ReportsUtils.addParameters(prgCtx, parameter, reportData.Id)
								if !status.ok
									
									response = status
									break
								end
							end
						end
					end
				else
					for (i = 1; i <= length(reportData.parameters); i+=1)
						
						parameter = reportData.parameters[i]
						if parameter.Id != "" && !IsUndefined(parameter.Id)
							
							status  = $REPORTS.ReportsUtils.updateParameters(prgCtx, parameter)
							if !status.ok
								
								response = status
								break
							end
						end
						if !isDefined(parameter.Id) || parameter.Id == ""
							
							status  = $REPORTS.ReportsUtils.addParameters(prgCtx, parameter, reportData.Id)
							if !status.ok
								
								response = status
								break
							end
						end
					end
				end
				if (Type(reportData.columns) == Assoc.AssocType)
					
					dynamic keyC
					for keyC in Assoc.keys(reportData.columns)
						
						if (keyC != 'length' && keyC != '_events')
							
							column = reportData.columns.(keyC)
							if column.Id != "" && !IsUndefined(column.Id)
							
								status  = $REPORTS.ReportsUtils.updateColumns(prgCtx, column)
								if !status.ok
									
									response = status
									break
								end
							end
							if !isDefined(column.Id) || column.Id == ""
								
								status  = $REPORTS.ReportsUtils.addColumns(prgCtx, column, reportData.Id)
								if !status.ok
									response = status
									break
								end
							end
						end
					end
				else
					for (i = 1; i <= length(reportData.columns); i+=1)
						
						column = reportData.columns[i]
						if column.Id != "" && !IsUndefined(column.Id)
							
							status  = $REPORTS.ReportsUtils.updateColumns(prgCtx, column)
							if !status.ok
								
								response = status
								break
							end
						end
						if !isDefined(column.Id) || column.Id == ""
							
							status  = $REPORTS.ReportsUtils.addColumns(prgCtx, column, reportData.Id)
							if !status.ok
								response = status
								break
							end
						end
					end
				end
				
				if (Type(reportData.access) == Assoc.AssocType)
					
					dynamic keyA
					for keyA in Assoc.keys(reportData.access)
						
						if (keyA != 'length' && keyA != '_events')
							
							access = reportData.access.(keyA)
							if (isFeature(access, "Id"))
								
								if access.Id != "" && !IsUndefined(column.Id)
									status = $REPORTS.ReportsUtils.updateAccess(prgCtx, access)
									if !status.ok
										response = status
										break
									end
								end
								
								if !isDefined(access.Id) || access.Id == ""
									status  = $REPORTS.ReportsUtils.addAccess(prgCtx, access, reportData.Id)
									if !status.ok
										response = status
										break
									end
								end
							end
						end
					end
				else
					
					integer len = length(reportData.access)
					
					for (i = 1; i <= len; i+=1)
						
						access = reportData.access[i]
						if (isFeature(access, "Id"))
							
							if access.Id != "" && !IsUndefined(column.Id)
								status  = $REPORTS.ReportsUtils.updateAccess(prgCtx, access)
								if !status.ok
									response = status
									break
								end
							end
							
							if !isDefined(access.Id) || access.Id == ""
								status  = $REPORTS.ReportsUtils.addAccess(prgCtx, access, reportData.Id)
								if !status.ok
									response = status
									break
								end
							end
						end
					end
				end
			else
				response = status
			end	
		
		else
			response.ok = False
			response.errMsg = "Could not retrieve 'reportData' param in Request"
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
