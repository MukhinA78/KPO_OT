package KPOHR::AdminRequestHandlers::Settings::Get

public object getEmployeeAttrsMapSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object	prgCtx	 = .PrgSession()
		assoc	ret = $KPOHR.SettingsUtils.getEmployeeAttrsMapSettings( prgCtx )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
