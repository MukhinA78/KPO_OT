package KPOFIN::AdminRequestHandlers::Settings::get

public object getDownloadServiceSettings inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r)
		
		Dynamic		settings	=	CAPI.IniGet(.fPrgCtx.fDbConnect.fLogin, 'kpofin', 'DownloadServiceSettings')
		assoc ret = (settings) ? settings : Assoc.CreateAssoc()
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
end