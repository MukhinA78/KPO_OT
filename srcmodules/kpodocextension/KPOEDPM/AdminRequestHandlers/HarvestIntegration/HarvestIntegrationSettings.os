package KPOEDPM::AdminRequestHandlers::HarvestIntegration

public Object HarvestIntegrationSettings inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler

	override	Dynamic	fHTMLFile = 'KPOEDPM/HarvestIntegration/index.html'
				Dynamic	fSettings
	
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )

		Object		prgCtx	 = .PrgSession()
		Boolean 	isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		
		if( !isAdmin )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": "Sorry, you don't have permissions for this request." } ) )
		end
		
		Dynamic res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOEDPM', 'HarvestSettings' )
		
		if isNotError(res)
			.fSettings = res
			return Undefined
		else
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": Error.ErrorToString( res ) } ) )
		end
	end

	

end
