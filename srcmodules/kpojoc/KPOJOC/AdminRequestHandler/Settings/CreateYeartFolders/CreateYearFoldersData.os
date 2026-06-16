package KPOJOC::AdminRequestHandler::Settings::CreateYeartFolders

public object CreateYearFoldersData inherits KPOJOC::AdminRequestHandler::AdminRequestHandler
	override	List	fPrototype = { 
		{ 'yearTo', IntegerType, 0, true, 0 }, 
		{ 'yearFrom', IntegerType, 0, true, 0 }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		integer		yearFrom = r.yearFrom
		integer		yearTo = r.yearTo
		Dynamic		settings = $KPOJOC.ResolutionsUtils.getResolutionsSettings(prgCtx)
		assoc 		ret
		if (type(settings) == StringType)
			ret = Assoc{'ok':false, 'errMsg':settings}
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		if !(yearFrom > 0)
			ret = Assoc{'ok':false, 'errMsg':'Incorrect field ''From year'''}
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		if !(yearTo > 0)
			ret = Assoc{'ok':false, 'errMsg':'Incorrect field ''From to'''}
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		if (yearTo < yearFrom)
			ret = Assoc{'ok':false, 'errMsg':' ''yearTo'' < ''yearFrom'''}
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		
		integer templateFolderID = settings.yearTemplateFolderID
		if!( templateFolderID > 0 )
			ret = Assoc{'ok':false, 'errMsg':'Incorrect Template folder in settings'}
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		integer mainResolutionFolderID = settings.mainResolutionFolderID
		if!( mainResolutionFolderID > 0 )
			ret = Assoc{'ok':false, 'errMsg':'Incorrect Main Resolution folder in settings'}
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		
		dynamic mainResolutionFolderNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, mainResolutionFolderID )
		if( isError( mainResolutionFolderNode ) )
			ret = Assoc{'ok':false, 'errMsg': Error.ErrorToString( mainResolutionFolderNode ) }
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		dynamic templateFolderNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, templateFolderID )
		if( isError( templateFolderNode ) )
			ret = Assoc{'ok':false, 'errMsg': Error.ErrorToString( templateFolderNode ) }
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		integer i
		for( i = yearFrom; i <= yearTo; i += 1 )
			string newFolderName = str.string( i )
			assoc checkExist = $KPOJOC.ResolutionsUtils.getNodeByName ( prgCtx, mainResolutionFolderNode, $TypeFolder, newFolderName )
			if ( !checkExist.ok )
				DAPI.CopyNode( templateFolderNode, mainResolutionFolderNode,  DAPI.COPY_NODE, newFolderName )
			end
		end
		ret = Assoc{'ok':true, 'errMsg':''}
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
