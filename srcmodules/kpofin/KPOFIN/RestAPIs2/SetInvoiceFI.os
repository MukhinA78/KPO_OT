package KPOFIN::RestAPIs2

public Object SetInvoiceFI inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "SetInvoiceFI"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{ 'DataID',			IntegerType,	'DataID',			false },
			{ 'FI',				StringType,		'FI',				false },
			{ 'PostingYear',	StringType,		'PostingYear',		false },
			{ 'userAcc',		StringType,		'user account',		false },
			{ 'Currency', 		StringType, 	'Currency', 		true, Undefined},
			{ 'DepartmentCode', StringType, 	'DepartmentCode', 	true, Undefined}
		}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		String requestGuid = GUID.ToString(GUID.CreateRandom())
		String inputParams = Str.Format("RequestGuid: %1, %2", requestGuid, .getInputParamsAsString(self))
		Object logger = $kpofin.Logger
		logger.logInfo("REST/SetInvoiceFI:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid})
		
		Assoc res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !res.ok
			logger.logError("REST/SetInvoiceFI->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result( self, res )
			return
		end
		
		prgCtx = res.data
		
		assoc retVal = Assoc{ "ok" : true, "status" : Undefined }
		integer mainDocID = self.fEnvelope.DataID
		
		dapinode	mainDoc = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, mainDocID )
		
		if( isUndefined( mainDoc ) || isError( mainDoc ) )
			retVal.ok = false
			retVal.errMsg = str.format( "Error geting node by ID = %1", mainDocID )
			logger.logError("REST/SetInvoiceFI->GetNodeByID. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid': mainDocID})
			.result( self, retVal )
			return
		end
		
		Assoc	settings = $KPOFIN.Utils.getSettings( prgCtx )
		
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem( mainDoc.pSubType )
		assoc nodeData = llnode.NodeCategoriesGet( mainDoc )
		
		string sqlStr = str.format("select Attr_RecordID from KPO_FIN_InvoiceYears where Attr_Year = N'%1'", self.fEnvelope.PostingYear )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			retVal.ok = false
			retVal.errMsg = str.format( "Error getting Posting Year ID by Value = %1", self.fEnvelope.PostingYear )
			logger.logError("REST/SetInvoiceFI->execSQL. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid': mainDocID})
			.result( self, retVal )
			return
		end
		if( length( res.data ) == 0 )
			retVal.ok = false
			retVal.errMsg = "Posting Year is not found in the dictionary"
			logger.logError("REST/SetInvoiceFI->execSQL. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid': mainDocID})
			.result( self, retVal )
			return
		end
		
		integer _val = res.data[1].Attr_RecordID
		
		$SSCOMMON.Utils.SetAttrValue(
			nodeData.attrData,
			settings.FinanceInvoicesCategoryID,
			settings.PostingYearAttributeID,
			_val )
		
			
			
		Assoc nodeAttrValues = $SSCOMMON.Utils.GetAttrValues( nodeData.attrData, settings.FinanceInvoicesCategoryID )
		dynamic oldFIValue = nodeAttrValues.( settings.FIAttributeID )[1]
		Assoc	trSettings = $KPOFIN.Utils.getTRSettings( prgCtx )
		
		if( trSettings && trSettings.FI_17_AttributeID \
			&& oldFIValue && oldFIValue[:2] == '17' \
			&& self.fEnvelope.FI \
			&& self.fEnvelope.FI[:2] == '68' )
			
			$SSCOMMON.Utils.SetAttrValue(
				nodeData.attrData,
				trSettings.categoryID,
				trSettings.FI_17_AttributeID,
				oldFIValue )
		end
		
		$SSCOMMON.Utils.SetAttrValue(
			nodeData.attrData,
			settings.FinanceInvoicesCategoryID,
			settings.FIAttributeID,
			self.fEnvelope.FI )
			
		if isFeature(self.fEnvelope, "DepartmentCode") && isDefined(self.fEnvelope.DepartmentCode) && length(self.fEnvelope.DepartmentCode) > 0
			sqlStr = str.format("select Attr_RecordID from KPO_FIN_InvoiceDepartments where Attr_Code = N'%1'", self.fEnvelope.DepartmentCode )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if( !res.ok )
				retVal.ok = false
				retVal.errMsg = str.format( "Error getting Department Code ID by Value = %1", self.fEnvelope.DepartmentCode )
				logger.logError("REST/SetInvoiceFI->execSQL. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid': mainDocID})
				.result( self, retVal )
				return
			end
			if( length( res.data ) == 0 )
				retVal.ok = false
				retVal.errMsg = "Department Code is not found in the dictionary"
				logger.logError("REST/SetInvoiceFI->execSQL. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid': mainDocID})
				.result( self, retVal )
				return
			end
			_val = res.data[1].Attr_RecordID
			
			$SSCOMMON.Utils.SetAttrValue(
				nodeData.attrData,
				settings.FinanceInvoicesCategoryID,
				settings.DepartmentCodeAttributeID,
				_val )
		end
		
		if isFeature(self.fEnvelope, "Currency") && isDefined(self.fEnvelope.Currency) && length(self.fEnvelope.Currency) > 0
			String currency = self.fEnvelope.Currency
			if !(currency in {'RUB', 'KZT', 'USD', 'EUR'}) // 'NOK'
				retVal.ok = false
				retVal.errMsg = Str.Format("Currency value '%1' is not valid", currency)
				logger.logError("REST/SetInvoiceFI->CheckCurrency. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid': mainDocID})
				.result( self, retVal )
				return
			end
			
			$SSCOMMON.Utils.SetAttrValue(
				nodeData.attrData,
				settings.FinanceInvoicesCategoryID,
				settings.CurrencyAttributeID,
				currency )
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		$KPOFIN.AuditUtils.putRecordToInvoiceAudit(prgCtx, assoc{
			"DataID" : mainDoc.pID, \
			"NodeName" : mainDoc.pName, \
			"SubType" : mainDoc.pSubType, \
			"EventTypeStr" : "FI attribute changed", \
			"EventTypeCode": 10, \
			"OldValue": undefined, \
			"NewValue": self.fEnvelope.FI, \
			"UserID": prgCtx.fUSession.fUserId, \
			"UserFullName" : $kpofin.AuditUtils.getUserFullName(prgCtx, prgCtx.fUSession.fUserId), \
			"IsSapEvent" : 1
		})
		
		assoc updateRes =  llnode.NodeCategoriesUpdate( mainDoc, nodeData.attrData )
		if( !updateRes.ok )
			retVal.ok = false
			retVal.errMsg = updateRes.errMsg
			.result( self, retVal )
			CAPI.EndTransaction( con, CAPI.rollback ) 
			logger.logError("REST/SetInvoiceFI->NodeCategoriesUpdate. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid': mainDocID})
			return
		end
		
		CAPI.EndTransaction( con, CAPI.COMMIT )
		retVal.status = Str.Format( "Success! DocID: %1, Name: %2 successfully updated.", mainDoc.pID, mainDoc.pName )
		logger.logInfo("REST/SetInvoiceFI:Finish. RequestGuid: %guid%. %status%", assoc{'guid':requestGuid, 'nodeid': mainDoc.pID, 'status':retVal.status})
		.result( self, retVal )
		return
	end 
end
