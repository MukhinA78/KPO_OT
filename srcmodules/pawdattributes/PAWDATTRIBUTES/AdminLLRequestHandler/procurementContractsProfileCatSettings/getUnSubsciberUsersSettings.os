package PAWDATTRIBUTES::AdminLLRequestHandler::procurementContractsProfileCatSettings

public object getUnSubsciberUsersSettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler

	override	Boolean	fEnabled = true

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = $PAWDATTRIBUTES.Utils.getUnSubsciberUsersSettings( prgCtx )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
