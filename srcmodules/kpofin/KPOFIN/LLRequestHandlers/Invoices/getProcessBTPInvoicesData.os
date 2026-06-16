package KPOFIN::LLRequestHandlers::Invoices

public Object getProcessBTPInvoicesData inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "location", IntegerType, "location", false} \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
	
		Object		prgCtx = .PrgSession()
		Dynamic res
		assoc retVal = Assoc{ "ok" : false, "errMsg":Undefined, "status" : Undefined }
		Dynamic		settings	=	$KPOFIN.Utils.getSettings( prgCtx )
		if .fArgs.location == 0 //default
			res = $KPOFIN.Utils.getStatusFolder( prgCtx, settings.invRegistratorsParentID, settings, "New Invoice" )
			if( !res.ok )
				retVal.errMsg = res.status
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
			end
			.fArgs.location = res.node.pID
		end
			
		string sqlStr = "select dt.DataID as invDataID, dt.Name, dtp.Name as CompoundName, llESF.ValStr as registrationNumber, llCompany.ValStr as companyName " + 
						" , itypes.Attr_InvoiceType as InvoicesType " + 
						" , llAcc.ValInt as accountantID " + 
						//" , iStatuses.Attr_Status as invStatus " + 
						" , dt.CreateDate, dt.ModifyDate " + 
						" from DTree dt " + 
						" inner join DTreeAncestors a on a.DataID = dt.DataID " + 
						" inner join DTree dtp on dtp.DataID = dt.ParentID " + 
						" inner join LLClassify c on c.ID = dt.DataID and c.CID = %1 " + 
						" inner join LLAttrData llESF on llESF.ID = dt.DataID and llESF.VerNum = dt.VersionNum and llESF.DefID = %2 and llESF.AttrID = %4 " + 
						" inner join LLAttrData llCompany on llCompany.ID = dt.DataID and llCompany.VerNum = dt.VersionNum and llCompany.DefID = %2 and llCompany.AttrID = %5 " + 
						" inner join LLAttrData llAcc on llAcc.ID = dt.DataID and llAcc.VerNum = dt.VersionNum and llAcc.DefID = %2 and llAcc.AttrID = %6 " + 
						" inner join LLAttrData llType on llType.ID = dt.DataID and llType.VerNum = dt.VersionNum and llType.DefID = %2 and llType.AttrID = %7 " + 
						" left join KPO_FIN_InvoiceTypes itypes on itypes.Attr_RecordID = llType.ValInt " + 
						//" inner join LLAttrData llStatus on llStatus.ID = dt.DataID and llStatus.VerNum = dt.VersionNum and llStatus.DefID = %2 and llStatus.AttrID = %8 " + 
						//" left join KPO_FIN_InvoiceStatuses iStatuses on iStatuses.Attr_RecordID = llStatus.ValInt " + 
						" where a.AncestorID = %3 " + 
						" and dt.SubType = 144 " + 
						" order by dt.CreateDate desc"
		String selectNotProcessed = str.format( sqlStr,  settings.FinanceInvoicesClassificationID, settings.FinanceInvoicesCategoryID, .fArgs.location, 
															settings.ESFRegNumAttributeID, settings.CompanyNameAttributeID, settings.AccountantAttributeID,
															settings.InvoicesTypeAttributeID)
															//, settings.StatusAttributeID)
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, selectNotProcessed, false)
		if !res.ok
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		
		RecArray.AddField( res.data, "url")
		RecArray.AddField( res.data, "hideProcess")
		RecArray.AddField( res.data, "disableProcess")
		RecArray.AddField( res.data, "errMessage")
		Record row
		
		
		for row in res.data
			row.url = $KPOFIN.Utils.getNodeCatUrl(row.invDataID, .Url())		
			/*
			if IsUndefined(row.registrationNumber)
				row.registrationNumber = "--- Undefined --- Name: " + row.Name
			end
			*/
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
