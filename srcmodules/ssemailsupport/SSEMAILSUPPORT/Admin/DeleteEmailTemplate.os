package SSEMAILSUPPORT::Admin

public object DeleteEmailTemplate inherits SSEMAILSUPPORT::Admin::AdminLLRequestHandler

	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		
		Assoc res = Assoc.CreateAssoc()
		res.success = true
		
		if isFeature(request,"ID")
			
			String query = 	"DELETE FROM SSEmailTemplates WHERE ID = " + request.ID
			
			Dynamic dbResults = $SSCommon.Utils.execSQL(prgCtx, this, query)
			
			if !dbResults.ok
				res.success = false	
				res.errMsg = "Error: " + dbResults.errMsg
			end
		
		else
			res.success = false
			res.errMsg = "Template ID is undefined. "
		end	
		
		String strJSON = Web.ToJSON( res )
		$SSCommon.Utils.sendJSON(ctxOut, this, strJSON)
		
		return Undefined
	end
end
