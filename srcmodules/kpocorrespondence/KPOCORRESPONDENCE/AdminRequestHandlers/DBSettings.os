package KPOCORRESPONDENCE::AdminRequestHandlers

public object DBSettings inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE AdminRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'DBSettings.html'
	public		Dynamic	fResponse
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Dynamic		res
		.fResponse = Assoc.CreateAssoc()
		.fResponse.data = Assoc.CreateAssoc()
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		
		.fResponse.data.dbTable				= "DocXRefTyp"
		.fResponse.data.nextURL 			= "/OTCS/cs.exe?func=kpocorrespondence.DbSettings"
		.fResponse.data.DocXRefTyp 			= "CORRESP_ORIGINAL"
		.fResponse.data.DocXRefTyp_Desc_E	= "CORRESPONDENCE ORIGINAL"
		.fResponse.data.RelatedCode 		= "CORRESP_ATTACHMENT"
		.fResponse.data.RelatedCode_Desc_E	= "CORRESPONDENCE ATTACHMENT"
		.fResponse.data.DocXRefTyp_Desc_F	= ""
		.fResponse.data.alreadyExists 		= false
		//check if already exists
		String stmt = "SELECT * FROM DocXRefTyp t WHERE t.DocXRefTyp = 'CORRESP_ORIGINAL'"
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
  		if res.ok && Length(res.data) > 0
			.fResponse.data.alreadyExists 		= true
		end
		return Undefined
	end
end
