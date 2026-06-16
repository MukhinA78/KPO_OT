package KPOJOC::AdminRequestHandler::Settings::Settings::Get

public object GetJOCResolutionsSettings inherits KPOJOC::AdminRequestHandler::AdminRequestHandler

	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		request )
		
		Object		prgCtx	=	.PrgSession();
		assoc settings	=	$KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx )
		if( settings.mainResolutionFolderID && !isFeature( settings, "MainResolutionsFolder_PathSaved" ) )
			settings.MainResolutionsFolder_PathSaved = .getPath( prgCtx, settings.mainResolutionFolderID )
		end
		if( settings.tempForDraftFolderID && !isFeature( settings, "TempForDraftFolder_PathSaved" ) )
			settings.TempForDraftFolder_PathSaved = .getPath( prgCtx, settings.tempForDraftFolderID )
		end
		if( settings.tempForExecutedFolderID && !isFeature( settings, "TempForExecutedFolder_PathSaved" ) )
			settings.TempForExecutedFolder_PathSaved = .getPath( prgCtx, settings.tempForExecutedFolderID )
		end
		if( settings.yearTemplateFolderID && !isFeature( settings, "YearTemplateFolder_PathSaved" ) )
			settings.YearTemplateFolder_PathSaved = .getPath( prgCtx, settings.yearTemplateFolderID )
		end
		if( settings.resolutionTemplateFolderID && !isFeature( settings, "ResolutionTemplateFolder_PathSaved" ) )
			settings.ResolutionTemplateFolder_PathSaved = .getPath( prgCtx, settings.ResolutionTemplateFolderID )
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( settings ) )
	end
	function string getPath( Object prgCtx, integer nodeid )
		DAPINODE node = DAPI.GetNodeByID(  prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeid )
		if( !IsError( node ) )
			DAPINODE parentNode = DAPI.GetNodeByID(  prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pParentID )
			if( !IsError( parentNode ) )
				return str.format("%1 : %2", parentNode.pName, node.pName )
			end
		end
		return ""
	end
end
