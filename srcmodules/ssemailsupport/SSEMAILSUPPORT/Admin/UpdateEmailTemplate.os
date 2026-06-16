package SSEMAILSUPPORT::Admin

public object UpdateEmailTemplate inherits SSEMAILSUPPORT::Admin::AdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		
		Assoc res = Assoc.CreateAssoc()
		res.success = true
		
		if isFeature(request,"ID") && isFeature(request,"TemplateID") && isFeature(request,"Name") && isFeature(request,"Subject") && isFeature(request,"Message")
			
			Integer rowId = Str.StringToInteger(request.ID)
			
			rowId = IsDefined(rowId) ? rowId : 0
			
			String query = 	"MERGE SSEmailTemplates AS target " + \
						"USING (SELECT :A1 AS ID, :A2 AS TemplateID, :A3 AS Name, :A4 AS Subject, :A5 AS Message) AS source " + \
						"ON (target.ID = source.ID) " + \
						"WHEN MATCHED THEN UPDATE SET TemplateID = source.TemplateID, Name = source.Name, Subject = source.Subject, Message = source.Message " + \
						"WHEN NOT MATCHED THEN INSERT ( TemplateID, Name, Subject, Message) VALUES ( source.TemplateID, source.Name, source.Subject, source.Message); " + \
						"SELECT ID FROM SSEmailTemplates WHERE TemplateID = :A6"
			
			Dynamic dbResults = $SSCommon.Utils.execSQL(prgCtx, this, query, TRUE, {rowId, request.TemplateID, request.Name, request.Subject, request.Message,  request.TemplateID})
			
			if !dbResults.ok
				res.success = false	
				res.errMsg = "Error: " + dbResults.errMsg
			else
				if rowId == 0
					Dynamic recArr = dbResults.data[2]
					res.newId = recArr[1].ID;
				end
			end
		else
			res.success = false
			res.errMsg = "Incorect request, some parameters wasn't filled."
		end
		String strJSON = Web.ToJSON(res)
		$SSCommon.Utils.sendJSON( ctxOut, this, strJSON )
		
		return Undefined
	end
end
