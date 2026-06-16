package KPOJOC::AdminRequestHandler::Settings::Settings::Get

public object GetOpComExistSteps inherits KPOJOC::AdminRequestHandler::AdminRequestHandler
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		request )

		Object		prgCtx = .PrgSession()
		recArray	existsSteps
		assoc settings	=	$KPOJOC.ResolutionsUtils.GetOpComSettings( prgCtx )
		if( settings.opComMapID )
			assoc atepAttrsData = $kpowfextention.WFUtils.getWFStepsHeadersByMapID( prgCtx, settings.opComMapID )
			if( atepAttrsData.ok )
				existsSteps = atepAttrsData.data
			end
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( existsSteps ) )
	end

end
