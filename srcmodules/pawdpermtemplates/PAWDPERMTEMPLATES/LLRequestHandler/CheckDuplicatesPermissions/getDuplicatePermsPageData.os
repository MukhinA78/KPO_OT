package PAWDPERMTEMPLATES::LLRequestHandler::CheckDuplicatesPermissions

public object getDuplicatePermsPageData inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	List	fPrototype = { { 'currentPage', 2, 'currentPage', FALSE }, { 'countRecordOnPage', 2, 'countRecordOnPage', FALSE } }
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret
		Integer		countRecordOnPage = (r.countRecordOnPage)?r.countRecordOnPage:50
		if( IsFeature( r, 'currentPage' ) && IsDefined( r.currentPage ) )
			ret.currentPage = r.currentPage
		else
			ret.currentPage = 1
		end
				
		Dynamic		res = $PAWDPERMTEMPLATES.Utils.getDuplicatePermissionsPageData(prgCtx, ret.currentPage, countRecordOnPage )
				
		if( res.ok )
			ret.DataArray = res.recordsData
			ret.countRecords = res.totalCountData 
		end
		Integer Round = Math.Round( ( ret.countRecords - 1 ) / countRecordOnPage )
		if ( Round * countRecordOnPage < ( ret.countRecords - 1 ) )
			Round = Round + 1
		end
		ret.pageCount = Round
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
