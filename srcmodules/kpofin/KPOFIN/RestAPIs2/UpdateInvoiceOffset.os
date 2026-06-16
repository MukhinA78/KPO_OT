package KPOFIN::RestAPIs2

public Object UpdateInvoiceOffset inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "UpdateInvoiceOffset"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{ 'PostingYear'		, StringType	, 'PostingYear'	, false },
			{ 'FI'				, StringType	, 'FI'		, false },
			{ 'userAcc'			, StringType	, 'user account'		, false },
			{ 'isOffset'		, BooleanType	, 'is Offset attr'		, false }
		}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		//Object		prgCtx = .PrgSession()
		Assoc retVal = Assoc{"ok":true, "status":Undefined}
		String requestGuid = GUID.ToString(GUID.CreateRandom())
		String inputParams = Str.Format("RequestGuid: %1, %2", requestGuid, .getInputParamsAsString(self))
		Object logger = $kpofin.Logger
		logger.logInfo("REST/UpdateInvoiceOffset:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid})
		
		Assoc res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !res.ok
			retVal = res
			logger.logError("REST/UpdateInvoiceOffset->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result( self, retVal )
			return
		end
		
		prgCtx = res.data
		
		res = $KPOFIN.Utils.getInvoiceByYearAndFI(prgCtx, self.fEnvelope.PostingYear, self.fEnvelope.FI, 144)
		if !res.ok
			retVal = res
			logger.logError("REST/UpdateInvoiceOffset->getInvoiceByYearAndFI. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result( self, retVal )
			return
		end
		
		Record mainDocRec = res.data
		
		dapinode	mainDoc = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, mainDocRec.DataID )
		
		if( isUndefined( mainDoc ) || isError( mainDoc ) )
			retVal.ok = false
			retVal.errMsg = str.format( "Error geting node by ID = ", mainDocRec.DataID )
			logger.logError("REST/UpdateInvoiceOffset->GetNodeByID. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':mainDocRec.DataID})
			.result( self, retVal )
			return
		end
				
		if !IsFeature(self.fEnvelope, "isOffset")
			retVal.ok = false
			retVal.errMsg = "Cannot get isOffset param"
			logger.logError("REST/UpdateInvoiceOffset->isOffset. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':mainDocRec.DataID})
			.result( self, retVal )
			return
		end
		
		Boolean isOffset = self.fEnvelope.isOffset
		
		Assoc	settings = $KPOFIN.Utils.getSettings( prgCtx )
		
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem( mainDoc.pSubType )
		assoc nodeData = llnode.NodeCategoriesGet( mainDoc )
		$SSCOMMON.Utils.SetAttrValue(
			nodeData.attrData,
			settings.FinanceInvoicesCategoryID,
			settings.IsOffsetAttributeID,
			isOffset )

		assoc updateRes =  llnode.NodeCategoriesUpdate( mainDoc, nodeData.attrData )
		if( !updateRes.ok )
			retVal.ok = false
			retVal.errMsg = updateRes.errMsg
			logger.logError("REST/UpdateInvoiceOffset->NodeCategoriesUpdate. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':mainDocRec.DataID})
			.result( self, retVal )
			return
		end
		
		retVal.status = Str.Format("Success! Main DocID: %1, Name: %2",  mainDocRec.DataID, mainDocRec.Name)
		logger.logInfo("REST/UpdateInvoiceOffset:Finish. RequestGuid: %guid%. %status%", assoc{'guid':requestGuid, 'nodeid': mainDocRec.DataID, 'status':retVal.status})
		.result( self, retVal )
		return
	end
end
