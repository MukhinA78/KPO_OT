package PAWDATTRIBUTES::AdminLLRequestHandler::procurementContractsProfileCatSettings

public object deleteAllProcurementContractsProfileLogPageData inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret	= $SSCOMMON.Utils.execSQL( prgCtx, this, "delete from [PAWDStatesUpdateProcurtmentContractsProfile]", true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
