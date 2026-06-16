package KPOFIN::RestAPIs2

public Object UploadInvoiceDocumentByReference inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override	String	fAction = "UploadInvoiceDocumentByReference"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'Reference'		, StringType	, 'PostingYear'	, false },
						{ 'userAcc'			, StringType	, 'user account'		, false },
						{ 'fileContent'		, StringType	, 'File content in base64'		, false },
						{ 'fileName'		, StringType	, 'File name'		, false },
						{ 'fileType'		, StringType	, 'File mime type'		, false }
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
		logger.logInfo("REST/UploadInvoiceDocumentByReference. %message%", assoc{'message':inputParams, 'guid':requestGuid})
		
		Assoc res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !res.ok
			retVal = res
			logger.logError("REST/UploadInvoiceDocumentByReference->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result( self, retVal )
			return
		end
		
		prgCtx = res.data
		
		res = $KPOFIN.Utils.getInvoiceByReference( prgCtx, self.fEnvelope.Reference, 136)
		if !res.ok
			retVal = res
			logger.logError("REST/UploadInvoiceDocumentByReference->getInvoiceByReference. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result( self, retVal )
			return
		end
		
		Record compoundRec = res.data
		
		if IsFeature(self.fEnvelope, "fileContent") && self.fEnvelope.fileContent
			Bytes data = Bytes.FromBase64( self.fEnvelope.fileContent )
			res  = .CreateAttachment( prgCtx, compoundRec.DataID, self.fEnvelope.fileName, self.fEnvelope.fileType, data)
			if !res.ok
				retVal = res
				logger.logError("REST/UploadInvoiceDocumentByReference->CreateAttachment. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				.result( self, retVal )
				return
			end
		end
		
		if( Str.Locate( Str.Lower( res.data.pName ), "cover sheet" ) ||
			Str.Locate( Str.Lower( res.data.pName ), "cover_sheet" )
		)
			assoc mdRes = $KPOFIN.Utils.getMainDocOfCompound( prgCtx, compoundRec.DataID )
			integer invID
			if( mdRes.ok && length( mdRes.data ) > 0 )
				
				invID = mdRes.data.DataID
				assoc mergeRes = $kpofin.Utils.mergeDocuments( prgCtx, invID, {res.data.pID } )
				
				if( mergeRes.ok )
					
					dapinode invNode = DAPI.GetNodeByID(  prgCtx.DSession().fSession, DAPI.BY_DATAID, invID )
					String nodeName = "With_CS_" + invNode.pName
					
					object llnode = $LLIAPI.LLNodeSubsystem.GetItem( invNode.pSubType )
					assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, invNode.pID )
					assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, invNode.pID )
					if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
						
						Assoc newNames
						dynamic l
						for l in Assoc.Keys( multilingualName.names )
							newNames.( l ) = nodeName
						end
						
						llnode.NodeRename( invNode, newNames )
					else	
						llnode.NodeRename( invNode, nodeName )
					end
					
					dapinode createdNode = DAPI.GetNodeByID(  prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data.pID )
					
					assoc delRes = llnode.NodeDelete( createdNode )
					if ( delRes.ok )
						logger.logInfo("REST/UploadInvoiceDocumentByReference: Cover Sheet merged, uploaded file deleted. RequestGuid: %guid%", assoc{'guid':requestGuid})
					else
						logger.logError("REST/UploadInvoiceDocumentByReference->DeleteCoverSheet. %message%. %inputParams%", assoc{'message':delRes.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
					end
				else
					logger.logError("REST/UploadInvoiceDocumentByReference->MergeCoverSheet. %message%. %inputParams%", assoc{'message':mergeRes.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid': res.data.pID})
				end
			else
				logger.logError("REST/UploadInvoiceDocument->getMainDocOfCompound. %message%. %inputParams%", assoc{'message':mdRes.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid': compoundRec.DataID})		
			end
		end
		
		retVal.status = Str.Format("Success! DocID: %1, Parent: %2 (%3)", res.data.pID, compoundRec.DataID, compoundRec.Name )
		logger.logInfo("REST/UploadInvoiceDocumentByReference:Finish. RequestGuid: %guid%. %status%", assoc{'guid':requestGuid, 'nodeid': res.data.pID, 'status':retVal.status})
		.result( self, retVal )
		return
	end
end