package KPOEDPM::AdminRequestHandlers::HarvestIntegration

public Object HarvestIntegrationSettingsSave inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler


	override	Dynamic	fHTMLFile = 'KPOEDPM/HarvestIntegration/index.html'
				Dynamic	fSettings
	
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )

		Object		prgCtx	 = .PrgSession()
		Assoc		settings = Assoc.CreateAssoc()
		
		Boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		
		if( !isAdmin )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": "Sorry, you don't have permissions for this request." } ) )
		end
		
		if isFeature(request,"BaseUrl") && isDefined(request.BaseUrl)
			settings.DocHarvesterURL = request.BaseUrl
		end
		
		if isFeature(request,"IntUserName") && isDefined(request.IntUserName)
			settings.DocHarvesterUserID = request.IntUserName
		end
		
		if isFeature(request,"IntPassword") && isDefined(request.IntPassword)
			settings.DocHarvesterUserSecret = request.IntPassword
		end
		
		.fSettings = settings
		Dynamic res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'KPOEDPM', 'HarvestSettings', settings )
		
		if isNotError(res)
			return Undefined
		else
			.fError = Error.ErrorToString( res )
		end
		
	end

end
