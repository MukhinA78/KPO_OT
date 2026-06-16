package REPORTS::ReportsLLRequstHandlers



public Object getHSEReportDialogPartial inherits WEBLL::LLRequestHandler
	
	public		Assoc	fResponse

	override	Boolean	fEnabled = true
	override	String	fFuncPrefix = 'reportDialog'
	override	Dynamic	fHTMLFile = 'partial/HSEReportDialogPartial.html'
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		
		string paramsStr = request.params
		Dynamic params = Web.FromJSON( paramsStr )
		
		.fResponse.ok = True
		.fResponse.completeNum = params.completeNum
		.fResponse.level = params.level
			
		return .fResponse
	end
	
end
