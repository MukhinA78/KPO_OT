package KPOEDPM::AdminRequestHandlers::SQSettings

public Object SaveContractFoldersSettings inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		savedSettings = web.fromJSON( request.data )
		Assoc		ret = Assoc{ 'ok':true, 'errMsg' : '' }
		
		Dynamic		res = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'KPOEDPM', 'ContractFoldersSettings', savedSettings )
		
		if IsUndefined( res ) or IsError( res )
			ret = Assoc{ "ok" : false, "errMsg" : "Error. Dada not saved." }
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
