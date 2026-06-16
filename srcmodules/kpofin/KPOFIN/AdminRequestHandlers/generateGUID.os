package KPOFIN::AdminRequestHandlers

public Object generateGUID inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object	prgCtx	 = .PrgSession()
		String	_guid = Str.Format( "%1", prgCtx.fDbConnect.GenerateGUID() )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "guid" : _guid } ) )
	end
end
