package KPOEDPM::AdminRequestHandlers::SQSettings

public Object SaveSQSettings inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		savedSettings = Assoc{ 'classifications' : web.fromJSON( request.classifications ) }
		Assoc		ret = Assoc{ 'ok':true, 'errMsg' : '' }
		
		Dynamic		res = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'KPOEDPM', 'SQSettings', savedSettings )
		
		if IsUndefined( res ) or IsError( res )
			ret = Assoc{'ok':false, 'errMsg':[KPOEDPM_ERRMSG.SaveSQSettingsError]}
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
