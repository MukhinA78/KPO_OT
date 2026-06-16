package KPOFIN::LLRequestHandlers::TravelRequests

public Object openTR inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fHTMLFile = "openTR.html"
	// public		String  fSessionID
	// public		Dynamic	fSettings
	// public		Dynamic	fExistsInvoiceTypes
	public 		String fTravelRequestId
	public 		String fEmployeeID 
	public 		Dynamic fTravelRequests 
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		request )
			
			Object		prgCtx = .PrgSession()
			Dynamic		settings	=	($KPOFIN.Utils.getSettings( prgCtx )) ? $KPOFIN.Utils.getSettings( prgCtx ) : Assoc.CreateAssoc() 
			.fTravelRequestId =""
			.fEmployeeID = ""
	
			if IsFeature(request, "TravelRequestID")
				.fTravelRequestId  = request.TravelRequestId
			end
			if IsFeature(request, "EmployeeID")
				.fEmployeeID  = request.EmployeeID
			end
			
			String query = "select dt.DataID, dt.Name from DTreeCore dt " + \
					" inner join LLAttrData llref on llref.ID = dt.DataID and llref.DefID = %1 and llref.AttrID = %2 " + \
					" inner join LLAttrData llven on llven.ID = dt.DataID and llven.DefID = %1 and llven.AttrID = %3 " + \
					" INNER JOIN (SELECT llmax.ID, MAX(llmax.VerNum) AS v " + \
							" FROM LLAttrData llmax where llmax.DefID = %1 " + \
							" GROUP BY llmax.ID) mrev " + \
							" ON llref.ID = mrev.ID AND llref.VerNum = mrev.v " + \ 
							" and llven.ID = mrev.ID and llven.VerNum = mrev.v " + \
					" inner join KPO_FIN_InvoiceBinVendors vend on vend.Attr_RecordID = llven.ValInt " + \
					//" where llref.ValStr = N'%4' and vend.VendorID = N'%5' " + \
					" where right(N'0000000000' + isnull(llref.ValStr,''), 10) =right(N'0000000000' + N'%4', 10) and right(N'0000000000' + isnull(vend.VendorID,''), 10) = right(N'0000000000' + isnull(N'%5', ''), 10) " + \
					" and dt.SubType = 136 and dt.Deleted = 0"
					
				query = Str.Format(query, 
							settings.FinanceInvoicesCategoryID, 
							settings.ReferenceAttributeID, 
							settings.VendorCodeAttributeID, 
							.fTravelRequestId,
							.fEmployeeID)
		
		
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
	
		if (res.ok && res.data && length( res.data ) > 0)
			.fTravelRequests = res.data
		end
		

		return Undefined
	end
	
	override function SubclassExecuteComponents()

		Object		pageManager = .GetPageManager()
		Object		livelink = .fGuiComponents.livelink
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		
		pageManager.SetContentComponents( { livelink } )
		
	end
end
