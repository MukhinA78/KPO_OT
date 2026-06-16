package KPOFIN::LLRequestHandlers::Invoices

public object getProcessInvoicesData inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "sessionID", StringType, "sessionID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		Dynamic res
		string sqlStr = "select i.[ID], i.[registrationNumber], i.[sessionID], i.[status], i.[errMsg], " +
			"case " +
			"	when( invi.DataID is not null ) then i.[invDataID] " +
			"	when ( invi.DataID is null ) then 0 " +
			"end [invDataID], " +
			"i.[invUploadDate], " +
			"case " +
			"	when( xmli.DataID is not null ) then i.[xmlDataID] " +
			"	when ( xmli.DataID is null ) then 0 " +
			"end [xmlDataID], " +
			"i.[xmlUploadDate], i.[content] " +
			"from KPO_FIN_InvoiceAndXml i " +
			"left join [DTree] xmli on xmli.DataID = i.xmlDataID and xmli.Deleted = 0 " +
			"left join [DTree] invi on invi.DataID = i.invDataID and invi.Deleted = 0 " +
			"where i.sessionID = '%1' and status = 0"
		String selectNotProcessed = str.format( sqlStr,  r.sessionID )
		//String selectNotProcessed = str.format( "select * from KPO_FIN_InvoiceAndXml where sessionID = %1 and status = 0",  r.sessionID )
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, selectNotProcessed, false)
		if !res.ok
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		
		RecArray.AddField( res.data, "url")
		RecArray.AddField( res.data, "urlDisabled")
		RecArray.AddField( res.data, "hideProcess")
		RecArray.AddField( res.data, "disableProcess")
		RecArray.AddField( res.data, "errMessage")
		RecArray.AddField( res.data, "companyName")
		RecArray.AddField( res.data, "InvoicesType")
		Record row
		Dynamic		settings	=	$KPOFIN.Utils.getSettings( prgCtx )
		
		for row in res.data
			string strContent = row.content 
			assoc content = Str.StringToValue( strContent )
			assoc companyNameData = ( isDefined( content ) ) ? $KPOFIN.XMLUtils.getDataForAttributeByXML( settings, content, settings.CompanyNameAttributeID ) : assoc{"ok":false, "errMsg":"Corrupted XML."}
			
			string companyName = ""
			string index = row.registrationNumber[1]
			if isDefined(companyNameData) && isFeature(companyNameData, "data") && length( companyNameData.data ) > 0
				if( index != 'E' && companyNameData.ok )
					companyName = companyNameData.data[ Str.StringToInteger( index ) ]
				else
					companyName = companyNameData.data[ 1 ]
				end
			end
			integer invoiceType = ( isDefined( content ) ) ? $KPOFIN.XMLUtils.getInvoiceType( settings, content ) : 0
			row.companyName = companyName
			row.InvoicesType = invoiceType
			if row.invDataID == 0
				row.url = "#"
				row.urlDisabled = true
			else
				row.url = $KPOFIN.Utils.getNodeCatUrl(row.invDataID, .Url())
				row.urlDisabled = false
			end
			
			row.hideProcess = true
			row.disableProcess = false
			row.errMessage = ""
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
	
	override function String URL( String data = "" )
		
		return .fArgs.SCRIPT_NAME + data
	end
	
end
