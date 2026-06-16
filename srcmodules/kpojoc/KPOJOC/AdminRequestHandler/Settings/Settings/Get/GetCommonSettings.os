package KPOJOC::AdminRequestHandler::Settings::Settings::Get

public object GetCommonSettings inherits KPOJOC::AdminRequestHandler::AdminRequestHandler

	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		request )
		
		Object		prgCtx	=	.PrgSession();
		assoc settings	=	$KPOJOC.ResolutionsUtils.getCommonSettings( prgCtx )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( settings ) )
	end
end
