package KPOCORRESPONDENCE::AdminRequestHandlers

public object CorrSetup inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE AdminRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'CorrSetup.html'
	public		Dynamic	fResponse

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Dynamic		res
		.fResponse = Assoc.CreateAssoc()
		.fResponse.data = Assoc.CreateAssoc()
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		retVal
		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings' )
		
		if IsUndefined( res ) or IsError( res )
				retVal.ok = false
				retVal.errMsg = "Cannot read settings"
		end			
		if IsDefined(res)
			/*
			.fResponse.data.categoryID 	= res.categoryID
			.fResponse.data.profileTypeAttrID 	= res.profileTypeAttrID
			.fResponse.data.ATSProcessAttrID 	= res.ATSProcessAttrID
			.fResponse.data.attNumID 	= res.attNumID
			.fResponse.data.ATSHost 	= res.ATSHost
			.fResponse.data.AttrsForCopy = res.AttrsForCopy
			*/
			.fResponse.data = res
		end
		return Undefined
	end
end
