package KPOCORRESPONDENCE::AdminRequestHandlers

public object AFESetup inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE AdminRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'AFESetup.html'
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
		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'AFESettings' )
		
		if IsUndefined( res ) or IsError( res )
				retVal.ok = false
				retVal.errMsg = "Cannot read settings"
		end
		if IsDefined(res)
			
			.fResponse.data.categoryID	= res.categoryID
			.fResponse.data.attrID		= res.attrID
			.fResponse.data.Perms		= res.Perms
		end
		return Undefined
	end
end