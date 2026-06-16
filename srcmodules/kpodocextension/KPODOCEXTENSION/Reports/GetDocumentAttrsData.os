package KPODOCEXTENSION::Reports

public object GetDocumentAttrsData inherits KPODOCEXTENSION::Reports::ReportRequestHandler
	
	override boolean fEnabled = true
	
	override function dynamic Execute(dynamic ctxIn, dynamic ctxOut, record request)
		
		object prgCtx = .PrgSession()
		assoc ret
		
		if !IsFeature(request, 'dateFrom') or IsUndefined(request.dateFrom) or (request.dateFrom == '')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
		end
		
		if !IsFeature(request, 'dateTo') or IsUndefined(request.dateTo) or (request.dateTo == '')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
		end
		
		date dateFrom = Date.StringToDate(request.dateFrom, "%d-%m-%Y")
		If IsUndefined(dateFrom)
			ret.ok = false
			ret.errMsg = 'Invalid parameter format'
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
		end
		dateFrom = Date.Date(dateFrom)
		
		date dateTo = Date.StringToDate(request.dateTo, "%d-%m-%Y")
		If IsUndefined(dateTo)
			ret.ok = false
			ret.errMsg = 'Invalid parameter format'
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
		end
		dateTo = Date.Date(dateTo)
		
		string query = Str.Format(
			"select " + 
			"	bs.COMPLETE_NUMBER as document_number, " + 
			"	dictPurchaseOrders.Attr_Code as po_number, " + 
			"	dictPurchaseOrders.Attr_Code + ' - ' + dictPurchaseOrders.Attr_Contractor as po_company_name, " + 
			"	dictPurchaseOrders.Attr_Criticality as criticality, " + 
			"	case " + 
			"		when bs.TITLE_ENGLISH is not null and bs.TITLE_RUSSIAN is not null " + 
			"			then SUBSTRING(bs.TITLE_ENGLISH + ' / ' + bs.TITLE_RUSSIAN, 1, 255) " + 
			"		when bs.TITLE_ENGLISH is null " + 
			"			then SUBSTRING(bs.TITLE_RUSSIAN, 1, 255) " + 
			"		when bs.TITLE_RUSSIAN is null " + 
			"			then SUBSTRING(bs.TITLE_ENGLISH, 1, 255) " + 
			"	end document_description, " + 
			"	bs.REVISION as revision_number, " + 
			"	dictReturnCodes.Attr_Code as internal_approval_code, " + 
			"	dictReturnCodes.Attr_Description as internal_approval_description, " + 
			"	dictSupplierNames.Attr_Description as vendor_name " + 
			"from EDPM_ATTRS_CON1 bs " + 
			"inner join DTree rv on rv.DataID = bs.PARENTID " + 
			"left join KPO_EDPM_PurchaseOrders dictPurchaseOrders on dictPurchaseOrders.Attr_RecordID = bs.PO_NUMBER " + 
			"left join KPO_EDPM_ReturnCodes dictReturnCodes on dictReturnCodes.Attr_RecordID = bs.RETURN_CODE " + 
			"left join KPO_EDPM_SupplierNames dictSupplierNames on dictSupplierNames.Attr_RecordID = bs.SUPPLIER_NAME " + 
			"where rv.CreateDate between :A1 and :A2 " +
			"order by bs.OWNERID, bs.MAJOR, bs.MINOR"
		)
		dynamic dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query, dateFrom, dateTo)
		if IsError(dbr)
			ret.ok = false
			ret.errMsg = 'SQL Error: ' + query
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret)) 
		end
		
		ret.ok = true
		ret.data = dbr
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
	
end
