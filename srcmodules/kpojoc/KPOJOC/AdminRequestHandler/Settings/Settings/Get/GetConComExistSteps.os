package KPOJOC::AdminRequestHandler::Settings::Settings::Get

public object GetConComExistSteps inherits KPOJOC::AdminRequestHandler::AdminRequestHandler
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		request )

		Object		prgCtx = .PrgSession()
		recArray	existsSteps
		assoc settings	=	$KPOJOC.ResolutionsUtils.GetConComSettings( prgCtx )
		if( settings.conComMapID )
			assoc atepAttrsData = $kpowfextention.WFUtils.getWFStepsHeadersByMapID( prgCtx, settings.conComMapID )
			if( atepAttrsData.ok )
				existsSteps = atepAttrsData.data
			end
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( existsSteps ) )
	end

end
