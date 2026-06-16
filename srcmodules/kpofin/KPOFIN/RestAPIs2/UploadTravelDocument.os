package KPOFIN::RestAPIs2

public Object UploadTravelDocument inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "UploadTravelDocument"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{ 'EmployeeID',			StringType,		'EmployeeID',		false },
			{ 'TravelRequestId',	StringType,		'TravelRequestId',	false },
			{ 'DocumentType',		IntegerType,	'DocumentType',		false },
			{ 'userAcc',			StringType,		'user account',		false },
			{ 'fileContent', 		StringType,		'File content in base64', false },
			{ 'fileName', 			StringType, 	'File name', 		false },
			{ 'fileType', 			StringType, 	'File mime type', 	false },
			{ 'displayName', 		StringType,		'displayName', 		true, Undefined}
		}
		return prototypes
	end
	
	override script SubclassExecute
		
		function void SubclassExecute( ObjRef self )
			
			objRef	prgCtx = self.fPrgCtx
			assoc retVal = Assoc{ "ok" : true, "status" : Undefined }
			String requestGuid = GUID.ToString(GUID.CreateRandom())
			String inputParams = Str.Format("RequestGuid: %1, %2", requestGuid, .getInputParamsAsString(self))
			Object logger = $kpofin.Logger
			logger.logInfo("REST/UploadTravelDocument:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid})
			
			
			Assoc res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
			
			if !res.ok
				logger.logError("REST/UploadTravelDocument->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				.result( self, res )
				return
			end
			
			prgCtx = res.data
			
			Assoc	settings = $KPOFIN.Utils.getSettings( prgCtx )
			Assoc 	trsettings = $KPOFIN.Utils.getTRSettings( prgCtx )
			
			//check EmployeeID
			res = $kpofin.TRUtils.getVendorCode( prgCtx, self.fEnvelope.EmployeeID )
			if !res.ok
				logger.logError("REST/UploadTravelDocument->getVendorCode. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				.result( self, res )
				return
			end
			Integer vendorCodeRecID = res.data.Attr_RecordID
			String vendorName = res.data.VendorName
			
			//checkDocumentType
			res = .checkDocumentType(prgCtx, self.fEnvelope.DocumentType)
			if !res.ok
				logger.logError("REST/UploadTravelDocument->checkDocumentType. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				.result( self, res )
				return
			end
			string _documentType = res.data[ 1 ].Attr_DocType
			//check existing
			res = .checkParentExists(prgCtx, settings, self.fEnvelope.EmployeeID, self.fEnvelope.TravelRequestId)
			
			if !res.ok
				logger.logError("REST/UploadTravelDocument->checkParentExists. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				.result( self, res )
				return
			end
			
			Integer parentID = res.DataID
			DAPINODE parent = Undefined
			Integer mainDocID = Undefined
			
			
			CAPICONNECT	con = prgCtx.fDbConnect.fConnection
			CAPI.StartTransaction( con )
			
			if isUndefined(parentID)
				String parentInvoiceName = Str.Format("Travel Request 00%1 | %2 | %3", self.fEnvelope.EmployeeID, vendorName, self.fEnvelope.TravelRequestId)
				res = $KPOFIN.TRUtils.createParentForTR( prgCtx, settings, parentInvoiceName )
				if !res.ok
					.result( self, res )
					CAPI.EndTransaction( con, CAPI.rollback )
					logger.logError("REST/UploadTravelDocument->createParentForTR. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
					return
				end
				parent = res.data
			else
				parent = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentID )
				if( isUndefined( parent ) || isError( parent ) )
					retVal.ok = false
					retVal.errMsg = "Can't get container node: " + Str.String(parent)
					.result( self, retVal )
					CAPI.EndTransaction( con, CAPI.rollback )
					logger.logError("REST/UploadTravelDocument->GetNodeByID. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
					return
				end
			end
			
			res = $KPOFIN.Utils.getMainDocOfCompound(prgCtx, parent.pID)
					
			if res.ok
				mainDocID = res.data.DataID
			end 
			
			res = $KPOFIN.TRUtils.addTRCategory(prgCtx, parent, trsettings)
			if !res.ok
				retVal = res
				.result( self, retVal )
				CAPI.EndTransaction( con, CAPI.rollback )
				logger.logError("REST/UploadTravelDocument->addTRCategory. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				return
			end
			
			DAPINODE newFile
			
			//rename node self.fEnvelope.DocumentType
			String nodeName
			if isDefined(self.fEnvelope.displayName) && length(self.fEnvelope.displayName) > 0
				nodeName = self.fEnvelope.displayName
			else
				if( self.fEnvelope.DocumentType > 0)
					
					nodeName = getNewDisplayName(
						prgCtx,
						self.fEnvelope.fileName,
						undefined,//newFile.pID,
						self.fEnvelope.TravelRequestId,
						str.string( self.fEnvelope.EmployeeID ),
						_documentType )
				else
					
					nodeName = self.fEnvelope.fileName
				end
			end
			if IsFeature(self.fEnvelope, "fileContent") && self.fEnvelope.fileContent
				
				Bytes data = Bytes.FromBase64( self.fEnvelope.fileContent )
				
				res  = .CreateAttachment( prgCtx, parent, nodeName/*self.fEnvelope.fileName*/, self.fEnvelope.fileType, data)
				if !res.ok
					retVal = res
					.result( self, retVal )
					CAPI.EndTransaction( con, CAPI.rollback )
					logger.logError("REST/UploadTravelDocument->CreateAttachment. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
					return
				end
				newFile = res.data
			else	
				retVal.ok = false
				retVal.errMsg = "Error. Recived file content is empty."
				.result( self, retVal )
				CAPI.EndTransaction( con, CAPI.rollback )
				logger.logError("REST/UploadTravelDocument:fileContent. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				return
			end
			
			if( isUndefined( newFile ) )
				retVal.ok = false
				retVal.errMsg = "Error. Process creating attachment finished with errors."
				.result( self, retVal )
				CAPI.EndTransaction( con, CAPI.rollback )
				logger.logError("REST/UploadTravelDocument->newFile. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				return
			end
			
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem( newFile.pSubType )
			/*
			assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, newFile.pID )
			assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, newFile.pID )
			if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
				
				Assoc newNames
				dynamic l
				for l in Assoc.Keys( multilingualName.names )
					newNames.( l ) = nodeName
				end
				
				llnode.NodeRename( newFile, newNames )
			else	
				llnode.NodeRename( newFile, nodeName )
			end
			*/
			
			// update categories values
			assoc nodeData = llnode.NodeCategoriesGet( newFile )
			if IsUndefined(mainDocID) 
				// if we create new compound, new uploaded first document become the "main" document
				list classIDs = { settings.FinanceCompoundInvoicesClassificationID, settings.FinanceInvoicesClassificationID }
				$CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, newFile.pID, classIDs, { 199, 196 } )
				
				$SSCOMMON.Utils.SetAttrValue(
					nodeData.attrData,
					settings.FinanceInvoicesCategoryID,
					settings.InvoicesTypeAttributeID,
					settings.InvoicesTypeTravelRequestValue )
		
				$SSCOMMON.Utils.SetAttrValue(
					nodeData.attrData,
					settings.FinanceInvoicesCategoryID,
					settings.VendorCodeAttributeID,
					vendorCodeRecID )
				
				$SSCOMMON.Utils.SetAttrValue(
					nodeData.attrData,
					settings.FinanceInvoicesCategoryID,
					settings.ReferenceAttributeID,
					self.fEnvelope.TravelRequestId )
			else		
				// we add file to exist compound
				res = $KPOFIN.TRUtils.addTRCategory(prgCtx, newFile, trsettings)
				if !res.ok
					retVal = res
					.result( self, retVal )
					CAPI.EndTransaction( con, CAPI.rollback )
					logger.logError("REST/UploadTravelDocument->addTRCategory. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
					return
				end
			end
			
			$SSCOMMON.Utils.SetAttrValue(
					nodeData.attrData,
					trsettings.CategoryID,
					trsettings.DocumentTypeAttrID,
					self.fEnvelope.DocumentType )
			
			res =  llnode.NodeCategoriesUpdate( newFile, nodeData.attrData )
			if( !res.ok )
				retVal.ok = false
				retVal.errMsg = res.errMsg
				.result( self, retVal )
				CAPI.EndTransaction( con, CAPI.rollback )
				logger.logError("REST/UploadTravelDocument->NodeCategoriesUpdate. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				return
			end
			
			CAPI.EndTransaction( con, CAPI.COMMIT )
			retVal.DataID = newFile.pID
			retVal.status = Str.Format("Success! DocID: %1, Parent: %2 (%3)", newFile.pID, parent.pID, parent.pName )
			logger.logInfo("REST/UploadTravelDocument:Finish. RequestGuid: %guid%. %status%", assoc{'guid':requestGuid, 'nodeid': newFile.pID, 'status':retVal.status})
			.result( self, retVal )
			return
		end
		
		function string getNewDisplayName( \
			object prgCtx, \
			string orignFileName, \
			integer createdNodeID, \
			string reference, \
			string vendorCode, \
			string documentType )
			
			string ext = ""
			list nameParts = Str.Elements( orignFileName, "." )
			if( length( nameParts ) > 1 )
				ext = "." + nameParts[ length( nameParts ) ]
			end
			
			string newName
			string documentTypeDisplayVal = Str.ReplaceAll(documentType, "Travel ", "")
			if( createdNodeID )
				// newName = Str.Format( "%1_Empl %2_% Tr %3_%4%5", documentType, vendorCode, reference, createdNodeID, ext )
				newName = Str.Format( "Trip.%1 %2 Empl.%3_%4%5", reference, documentTypeDisplayVal, vendorCode, createdNodeID, ext )
			else
				// newName = Str.Format( "%1_Empl %2_% Tr %3%4", documentType, vendorCode, reference, ext )
				newName = Str.Format( "Trip.%1 %2 Empl.%3%4", reference, documentTypeDisplayVal, vendorCode, ext )
			end
			
			return newName
		end
	endscript
end

