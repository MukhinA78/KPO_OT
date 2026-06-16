package KPOPOSTPREAWARD::LLRequestHandler::get

public object getStartData inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{ "allData", booleanType, "allData", true } \
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
			
		Object	prgCtx = .PrgSession()
		assoc	cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		if( !isNotError( cs ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": "Incorrect settings" } ) )
		end
		
		string	WorkspaceName = r.("filter[WorkspaceName]")
		string	DepartmentName = r.("filter[DepartmentName]")
		string	ContractNumber = r.("filter[ContractNumber]")
		string	AgreementType = r.("filter[AgreementType]")
		string	ContractType = r.("filter[ContractType]")
		string	VendorName = r.("filter[VendorName]")
		string	VendorCode = r.("filter[VendorCode]")
		
		integer	pageIndex = Str.StringToInteger( r.( "filter[pageIndex]" ) ),
				pageSize = Str.StringToInteger( r.( "filter[pageSize]" ) )
		
		string sqlStr = $KPOPostPreAward.Utils.getStartSQL(\
			prgCtx, cs, WorkspaceName, \
			DepartmentName, ContractNumber, \
			AgreementType, ContractType, \
			VendorName, VendorCode, \
			pageIndex, pageSize )
			
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		integer total = 0
		if( res.ok && length( res.data ) > 0 )
			total = length( res.data )
		elseif( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": res.errMsg } ) )
		end
		
		if( !isFeature( r, 'allData') || r.allData == false)
			sqlStr += " and a.RowNumber BETWEEN :A1 and :A2"
			integer start = ( pageIndex == 1 ) ? 1 : pageIndex * pageSize - pageSize + 1
			integer top = pageIndex * pageSize
			top = start + top - 1
			
			//sqlStr = str.format( sqlStr, start, top ) // incorrect working with % symbols in query 
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false, {start, top} )
			if( !res.ok )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": res.errMsg } ) )
			end
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true, "data": res.data, "itemsCount" : total } ) )
	end
	
end
