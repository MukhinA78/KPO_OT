package REPORTS::AdminLLRequestHandlers

public object ReportsBuilder inherits WEBADMIN::AdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fHTMLFile = 'reportsbuilder.html'
				Dynamic fResponse = Undefined
				Dynamic fLogoFile = Undefined
				Dynamic imgRemoveIcon = Undefined
	
	/*
	* This is the method subclasses implement to provide their functionality.
	*
	* @param {Dynamic} ctxIn
	* @param {Dynamic} ctxOut
	* @param {Record} request
	*
	* @return {Dynamic} Undefined
	*/
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx = .PrgSession()
		Assoc		reportsData	= Assoc.CreateAssoc();
		Assoc		response = Assoc.CreateAssoc();
		Assoc		status
		Record		r
		
		.imgRemoveIcon = 'data:image/jpeg;base64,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'
		
		status = $REPORTS.ReportsUtils.getReports(prgCtx)
		
		.fLogoFile = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'reports', 'LogoFile' )
		
		if IsError( .fLogoFile ) || IsUnDefined( .fLogoFile )
		
			.fLogoFile = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII='
		end
		
		if status.ok
			
			reportsData.count = Length(status.data)
			reportsData.reports = Assoc.CreateAssoc(status.data)
			
			for r in reportsData.reports
				
				status = $REPORTS.ReportsUtils.getColumns(prgCtx, r.Id)
				if status.ok
					
					r.columns = Assoc.CreateAssoc(status.data)
				else
					
					.fResponse = status
					return Undefined
				end
				
				status = $REPORTS.ReportsUtils.getParameters(prgCtx, r.Id)
				if status.ok
					
					r.parameters = Assoc.CreateAssoc(status.data)
				else
					
					.fResponse = status
					return Undefined
				end
				
				status = $REPORTS.ReportsUtils.getAccess(prgCtx, r.Id)
				if status.ok
					
					r.columns = Assoc.CreateAssoc(status.data)
				else
					
					.fResponse = status
					return Undefined
				end
			end
		else
			
			.fResponse = status
			return Undefined
		end
		
		response.ok = True
		response.reportsData = reportsData
		
		.fResponse = response
		
		return Undefined
	end
end