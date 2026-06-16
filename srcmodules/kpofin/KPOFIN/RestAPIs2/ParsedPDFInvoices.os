package KPOFIN::RestAPIs2

public Object ParsedPDFInvoices inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override String	fAction = "ParsedPDFInvoices"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'sessionID'		, StringType	, 'sessionID'	, false },
						{ 'ok'				, BooleanType	, 'ok'		, false },
						{ 'errMsg'			, StringType	, 'errMsg'	, false },
						{ 'dataIDs'			, IntegerType	, 'dataIDs'	, false, {}, true},
						{ 'testMode' 		, BooleanType	, 'test mode without create compounds', true, false }
					 }
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		Object logger = $kpofin.Logger
		String inputParams = .getInputParamsAsString(self)
		logger.logInfo("REST/ParsedPDFInvoices:Start. %message%", assoc{'message':inputParams, 'guid':self.fEnvelope.sessionID})
							
		Assoc retVal = Assoc{"ok":true, "status":Undefined}
		Assoc updateInfo  = Assoc{"status":Undefined, "statusText":Undefined, "parsedDate": Date.Now(), "completeDate": Undefined, \
																		"dataIDs":self.fEnvelope.dataIDs, "sessionID": self.fEnvelope.sessionID}
		if IsFeature(self.fEnvelope, "testMode") && self.fEnvelope.testMode
			//do nothing, we just parsed the file
		else
			if !self.fEnvelope.ok
				updateInfo.status = -1
				updateInfo.statusText = self.fEnvelope.errMsg
				$KPOFIN.Utils.UpdateParsePDFInvoices(prgCtx, updateInfo)
				logger.logError("REST/ParsedPDFInvoices. %message%.", assoc{'message':inputParams, 'guid':self.fEnvelope.sessionID})
				.result( self, retVal )
				return
			else
				String sessionID = self.fEnvelope.sessionID
				List   dataIDs = self.fEnvelope.dataIDs
				Assoc res
				Assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
				
				updateInfo.status = 0
				updateInfo.statusText = Str.Format("Total %1 files", length(dataIDs))
				$KPOFIN.Utils.UpdateParsePDFInvoices(prgCtx, updateInfo)
				
				.fSettings = settings
				Integer dataID
				Integer index = 0
				for dataID in dataIDs
					index += 1
					res = .processInvoice(prgCtx, sessionID, dataID)
					
					if !res.ok
						updateInfo.status = -1
						updateInfo.statusText = Str.Format("DocID = %1 : %2", dataID, res.status)
						logger.logError("REST/ParsedPDFInvoices. %message%. %inputParams%", assoc{'message':updateInfo.statusText, 'inputParams':inputParams, 'guid':self.fEnvelope.sessionID})
						$KPOFIN.Utils.UpdateParsePDFInvoices(prgCtx, updateInfo)
						break
					else
						updateInfo.status = 0
						updateInfo.statusText = Str.Format("Processing... %1 of %2 files", index, length(dataIDs))
						$KPOFIN.Utils.UpdateParsePDFInvoices(prgCtx, updateInfo)
					end
				
				end
				
				if res.ok
					updateInfo.status = 1
					updateInfo.statusText = Str.Format("Completed! Processed %1 files.", length(dataIDs))
					updateInfo.completeDate = Date.Now()
					$KPOFIN.Utils.UpdateParsePDFInvoices(prgCtx, updateInfo)
					
					._removeGuidFolder(prgCtx, sessionID)
					._removeSrcPDFFile(prgCtx, sessionID)
				end
			end
		end
		
		logger.logInfo("REST/ParsedPDFInvoices:Finish. SessionID: %guid%, Status: %message%", assoc{'message':updateInfo.statusText, 'inputParams':inputParams, 'guid':self.fEnvelope.sessionID})
		.result( self, retVal )
		return
	end
	
	function assoc processInvoice(Object prgCtx, String sessionID, Integer dataID)
		Assoc retVal = assoc{"ok":false, "status":Undefined}
		DAPINODE pdfFileNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													dataID)
		if IsError(pdfFileNode) || IsUndefined(pdfFileNode)
			retVal.status = [KPOFIN_ERRORS.InvoiseNotFound] + " " + Str.String(pdfFileNode)
			return retVal
		end
		
		DAPINODE parentNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													.fSettings.invRegistratorsParentID )
		
		if IsError(parentNode) || IsUndefined(parentNode)
			retVal.status = [KPOFIN_ERRORS.InvParentNotFound] + " " + Str.String(parentNode)
			return retVal
		end
		
		assoc newInvoiceFolderData = $KPOFIN.Utils.getStatusFolder( prgCtx, parentNode.pID, .fSettings, "New Invoice" )
		if( !newInvoiceFolderData.ok )
			return newInvoiceFolderData
		end
		
		String nodeName = pdfFileNode.pName
		//******* <<< Only create node  >>> *******
		string parentInvoiceName = Str.Elements( nodeName, '.' )[1]
		// check exist already uploaded invoices by RegNum
		assoc invIsExist = $KPOFIN.Utils.checkExistInvoice( prgCtx, .fSettings, parentInvoiceName ) 
		if( invIsExist.ok )
			retVal.status = invIsExist.errMsg
			return retVal
		end
		assoc invoiceParent = $KPOFIN.Utils.getParentInvoice( prgCtx, newInvoiceFolderData.node, parentInvoiceName, .fSettings )
		if( !invoiceParent.ok )
			return invoiceParent
		end
		
		//move pdfFileNode to invoiceParent.node
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
		Assoc res = llNode.NodeMove( pdfFileNode, invoiceParent.node, pdfFileNode.pName )
		if !res.ok
			retVal.status = res.errMsg
			return retVal
		end
		
			
		//String registrationNumber = Str.Catenate(Str.Elements(nodeName, ".")[:-2]) //trim .pdf
		String registrationNumber = Str.Trim(nodeName)[:-5] //trim .pdf
		
		//String url = $KPOFIN.Utils.getNodeCatUrl(newNode.pID, .Url())
		
		Assoc invInfo = assoc{	"invDataID":pdfFileNode.pID,
								"sessionID":sessionID,
								"status":0,
								"registrationNumber":registrationNumber,
								"errMsg":"Not processed.",
								"invUploadDate":Date.Now(),
								"url":"#" }
		
		//******* <<< Insert info to DB  >>> *******
		res = $KPOFIN.Utils.INVInfoToDB( prgCtx, invInfo )
		
		if !res.ok
			retVal.status = res.errMsg
			return retVal
		end
		
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, pdfFileNode.pID, { .fSettings.FinanceInvoicesClassificationID }, { 199, 196 } )
		
		if !res.ok
			retVal.status = res.errMsg
			return retVal
		end
		
		retVal.ok = true
		retVal.status = [KPOFIN.UploadedNotProcessed]
		retVal.data = invInfo
	
		
		return retVal
	end
	
	function Assoc _removeGuidFolder(Object prgCtx, String _guid)
		string sqlStr = "select dt.DataID from DTreeCore dt where dt.ParentID = %1 and UPPER(dt.Name) = UPPER('%2')"
		sqlStr = str.format( sqlStr, .fSettings.pdfParsingTempFolderID, _guid)
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if ( !res.ok || length( res.data ) == 0 )
			return assoc{"ok":false, "errMsg": "Cant remove GUID folder: not found"}
		end
		
		DAPINODE guidFolder = DAPI.GetNodeById( prgCtx.DapiSess(),\
												DAPI.BY_DATAID,\
												res.data[1].DataID )
											
		if IsError(guidFolder) || IsUndefined(guidFolder)
			return assoc{"ok":false, "errMsg": "Cant remove GUID folder: not found"}
		end
		
		
		sqlStr = Str.Format("select * from DTreeCore dt where dt.ParentID = %1", guidFolder.pID)
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if ( !res.ok || length( res.data ) > 0 )
			return assoc{"ok":false, "errMsg": "Cant remove GUID folder: not empty"}
		end
			
		if IsError(DAPI.DeleteNode(guidFolder))
			return assoc{"ok":false, "errMsg": "Cant remove GUID folder"}
		end
		
		return assoc{"ok":true}
		
	end
	
	function Assoc _removeSrcPDFFile(Object prgCtx, String _guid)
		
		GUID theGuid = Str.StringToValue(Str.Format("@[%1]", _guid))
		
		DAPINODE srcFile = DAPI.GetNodeByGUID( prgCtx.DapiSess(), theGuid)
											
		if IsError(srcFile) || IsUndefined(srcFile)
			return assoc{"ok":false, "errMsg": "Cant remove sourse file: not found"}
		end
					
		if IsError(DAPI.DeleteNode(srcFile))
			return assoc{"ok":false, "errMsg": "Cant remove sourse file"}
		end
		
		return assoc{"ok":true}
		
	end
	
end
