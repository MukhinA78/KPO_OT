package PAWDATTRIBUTES::AdminLLRequestHandler::procurementContractsProfileCatSettings

public object getProcurementContractsProfileMailContractLogPageData inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	List	fPrototype = { { 'currentPage', 2, 'currentPage', FALSE } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret
		Integer		countRecordOnPage = 50
		if( IsFeature( r, 'currentPage' ) && IsDefined( r.currentPage ) )
			ret.currentPage = r.currentPage
		else
			ret.currentPage = 1
		end
		Integer		startRow = 1, endRow = countRecordOnPage
		
		startRow = ( ret.currentPage - 1) * countRecordOnPage + 1
		endRow = startRow + countRecordOnPage - 1
		
		String		typeFilter = "", messageFilter = "", dateFrom = "", dateTo = ""
		
		if( IsFeature( r, 'typeFilter' ) && IsDefined( r.typeFilter ) )
			typeFilter = r.typeFilter
		else
			typeFilter = ""
		end
		
		if( IsFeature( r, 'messageFilter' ) && IsDefined( r.messageFilter ) )
			messageFilter =  r.messageFilter
		else
			messageFilter = ""
		end
		
		if( IsFeature( r, 'dateTo' ) && IsDefined( r.dateTo ) && IsFeature( r, 'dateFrom' ) && IsDefined( r.dateFrom ))
			dateTo = r.dateTo
			dateFrom = r.dateFrom
		else
			dateFrom = ""
			dateTo = ""
		end
		Dynamic		res = $PAWDATTRIBUTES.AgentUtils.getProcurmentContractProfileMailContractLogData( prgCtx, startRow, endRow, typeFilter, messageFilter, dateFrom, dateTo )
		
		if( res.recordsData.ok )
			ret.logDatArray = res.recordsData.data;
		end
		if( res.totalCountData.ok )
			ret.countRecords = res.totalCountData.data[1].totalCount
		end
		Integer Round = Math.Round( ( ret.countRecords - 1 ) / countRecordOnPage )
		if ( Round * countRecordOnPage < ( ret.countRecords - 1 ) )
			Round = Round + 1;
		end
		ret.pageCount = Round;
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
