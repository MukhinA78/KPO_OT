package KPOFIN::RestAPIs2

public Object getTravelDocuments inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "getTravelDocuments"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{ 'EmployeeID',			StringType,		'EmployeeID',		true, Undefined },
			{ 'TravelRequestId',	StringType,		'TravelRequestId',	true, Undefined },
			{ 'DocumentType',		IntegerType,	'DocumentType',		true, undefined },
			{ 'userAcc',			StringType,		'user account',		false }
		}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		assoc retVal = Assoc{ "ok" : true, "status" : Undefined }
		String requestGuid = GUID.ToString(GUID.CreateRandom())
		String inputParams = Str.Format("RequestGuid: %1, %2", requestGuid, .getInputParamsAsString(self))
		Object logger = $kpofin.Logger
		logger.logInfo("REST/getTravelDocuments:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid})
			
		Assoc res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !res.ok
			.result( self, res )
			logger.logError("REST/getTravelDocuments->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			return
		end
		
		prgCtx = res.data
		
		dynamic	settings = $KPOFIN.Utils.getSettings( prgCtx )
		if( isUndefined( settings ) || isError( settings ) )
			retVal.ok = false
			retVal.errMsg = "Incorrect settings"
			.result( self, retVal )
			logger.logError("REST/getTravelDocuments->getSettings. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			return
		end
		dynamic	trsettings = $KPOFIN.Utils.getTRSettings(prgCtx)
		if( isUndefined( trsettings ) || isError( trsettings ) )
			retVal.ok = false
			retVal.errMsg = "Incorrect travel settings"
			.result( self, retVal )
			logger.logError("REST/getTravelDocuments->getTRSettings. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			return
		end
		
		
		//check EmployeeID
		Integer vendorCodeRecID = Undefined
		if isDefined(self.fEnvelope.EmployeeID) //&& length(self.fEnvelope.EmployeeID) > 0
			res = $kpofin.TRUtils.getVendorCode(prgCtx, self.fEnvelope.EmployeeID)
			if !res.ok
				logger.logError("REST/getTravelDocuments->getVendorCode. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				.result( self, res )
				return
			end
			vendorCodeRecID = res.data.Attr_RecordID
		end
		
		//checkDocumentType
		if isDefined(self.fEnvelope.DocumentType) //&& self.fEnvelope.DocumentType > 0
			res = .checkDocumentType(prgCtx, self.fEnvelope.DocumentType)
			if !res.ok
				logger.logError("REST/getTravelDocuments->checkDocumentType. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				.result( self, res )
				return
			end
		end
		
		
		String query  = "select top 1000 dt.ParentID as CompoundID, dt.DataID, vend.VendorID as EmployeeID, llref.ValStr as TravelRequestId, lldoctype.ValInt as DocumentType, dt.Name as displayName, " + \
						" CONVERT(VARCHAR, vers.VerCDate, 120) as createdTimestamp, k.Name as createdUserAcc, ref.DocXRefComment as ValidationGuid, vers.FileName as fileName, " + \
						" vers.MimeType as fileType, vers.DataSize as fileSize, " + \
						" CASE " + \
						" 	WHEN cl.Status is null THEN 'false' " + \
						" 	ELSE 'true' " + \
						" END AS mainDoc " + \
						" from DTreeCore dt " + \
						" inner join LLAttrData lldoctype on lldoctype.ID = dt.DataID and lldoctype.DefID = %1 and lldoctype.AttrID = %2 /* doc type */ " + \
						" INNER JOIN (SELECT llmax.ID, llmax.DefID, MAX(llmax.VerNum) AS v " + \
						"     FROM LLAttrData llmax " + \
						"     GROUP BY llmax.ID, llmax.DefID) mrevDocType " + \
						"   ON lldoctype.ID = mrevDocType.ID and lldoctype.VerNum = mrevDocType.v and lldoctype.DefID = mrevDocType.DefID " + \
						" inner join LLAttrData llref on llref.ID = dt.DataID and llref.DefID = %3 and llref.AttrID = %4 /* reference */ " + \
						" inner join LLAttrData llvend on llvend.ID = dt.DataID and llvend.DefID = %3 and llvend.AttrID = %5 /* vendor-employee */ " + \
						" INNER JOIN (SELECT llmax.ID, llmax.DefID, MAX(llmax.VerNum) AS v " + \
						"     FROM LLAttrData llmax " + \
						"     GROUP BY llmax.ID, llmax.DefID) mrevReq " + \
						"   ON llref.ID = mrevReq.ID AND llref.VerNum = mrevReq.v and llref.DefID = mrevReq.DefID " + \
						"   and llvend.ID = mrevReq.ID AND llvend.VerNum = mrevReq.v and llvend.DefID = mrevReq.DefID " + \
						" inner join KPO_FIN_InvoiceBinVendors vend on vend.Attr_RecordID = llvend.ValInt " + \
						" left join RM_DocXRef ref on ref.DataID = dt.DataID and ref.DocXRefTyp = N'SIGN_ORIGINAL' " + \
						" inner join DVersData vers on vers.DocID = dt.DataID " + \
						" inner join KUAF k on k.ID = vers.Owner " + \
						" inner join (select v.DocID, MAX(v.Version) as Version from DVersData v " + \
						" where isnull(v.VerType,'') != 'otthumb' " + \
						"   GROUP BY v.DocID) maxvers on maxvers.DocID = vers.DocID and maxvers.Version = vers.Version " + \
						" left join LLClassify cl on cl.ID = dt.DataID and cl.Status = 'accepted' and cl.CID = %6 " + \
						" where 1 = 1 " + \
						" and dt.SubType = 144 and dt.Deleted = 0 " + \
						" and isnull(vers.VerType,'') != 'otthumb'"
		query = Str.Format( query, 
							trsettings.categoryID, // 1
							trsettings.DocumentTypeAttrID, // 2
							settings.FinanceInvoicesCategoryID, // 3
							settings.ReferenceAttributeID, // 4
							settings.VendorCodeAttributeID, // 5
							settings.FinanceInvoicesClassificationID // 6
						)
		if 	IsDefined( self.fEnvelope.TravelRequestId ) //&& length(self.fEnvelope.TravelRequestId) > 0
			query += Str.Format( " and llref.ValStr = N'%1' ", self.fEnvelope.TravelRequestId)
		end
		
		if IsDefined(vendorCodeRecID)
			query += Str.Format( " and llvend.ValInt = %1 ", vendorCodeRecID)
		end
		
		if IsDefined(self.fEnvelope.DocumentType) //&& self.fEnvelope.DocumentType > 0
			query += Str.Format( " and lldoctype.ValInt = %1 ", self.fEnvelope.DocumentType)
		end
		
		query += " order by EmployeeID, TravelRequestId, DocumentType"
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !res.ok )
			logger.logError("REST/getTravelDocuments->SQL execute. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result( self, res )
			return
		end
		
		retVal.status = Str.Format( "Success!" )
		retVal.items = res.data
		logger.logInfo("REST/getTravelDocuments:Finish. RequestGuid: %guid%, rows: %rows%", assoc{'guid':requestGuid, 'rows': length(retVal.items)})
		.result( self, retVal )
	end
end
