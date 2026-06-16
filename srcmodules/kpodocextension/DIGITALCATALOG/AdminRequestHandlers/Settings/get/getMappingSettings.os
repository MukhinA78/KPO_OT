package DIGITALCATALOG::AdminRequestHandlers::Settings::get

public Object getMappingSettings inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		assoc settings = assoc{ "categoriesMap" : {} }
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( !isAdmin )
			return .err( ctxOut, "Sorry, you don't have permissions for this request." )
		end
		dynamic cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if!( cs && cs.MDRCompaundClassificationID && cs.MDRCompaundTemplateID && cs.MDRCreationWFMapID )
			return .err( ctxOut, "Some settings in Common tab were skipped. Before continued fill settings in common tab." )
		end
		dynamic res
		
		res = $DIGITALCATALOG.DCUtils.getMappingSettings( prgCtx )
		if( isError( res ) )
			return .err( ctxOut, "RH::getMappingSettings[ getMappingSettings ] Error: " + Error.ErrorToString( res ) )
		end
		if( isDefined( res ) )
			settings = res
			res = $DIGITALCATALOG.DCUtils.getCatListByObjID( prgCtx, cs.MDRCompaundTemplateID )
			if( !res.ok )
				return .err( ctxOut, "RH::getMappingSettings[ getCatListByObjID ] Error: " + res.errMsg )
			end
			settings.categories = res.data
		end
		assoc satepsData = $kpowfextention.WFUtils.getWFStepsHeadersByMapID( prgCtx, cs.MDRCreationWFMapID )
		if( !satepsData.ok )
			return .err( ctxOut, "RH::getMappingSettings[ getWFStepsHeadersByMapID ] Error: " + satepsData.errMsg )
		end
		settings.wfSteps = satepsData.data
		//settings.categoriesMap = res.categoriesMap
		return .ok( ctxOut, settings )
	end
end
