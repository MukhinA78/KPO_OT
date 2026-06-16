package KPOFIN::RestAPIs2

public Object UploadESF inherits KPOFIN::RestAPIs2::FinRestAPIs2
	override 	String	fAction = "UploadESF"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{ 'esf',				StringType,		'esf',				false },
			{ 'fileContent', 		StringType,		'File content in base64', false },
			{ 'fileName', 			StringType, 	'File name', 		false },
			{ 'fileType', 			StringType, 	'File mime type', 	false }
		}
		return prototypes
	end
	
	override script SubclassExecute
		
		function void SubclassExecute( ObjRef self )
			
			objRef	prgCtx = self.fPrgCtx
			assoc retVal = Assoc{ "ok" : false, "errMsg":Undefined, "status" : Undefined }
			Assoc res
			String requestGuid = GUID.ToString(GUID.CreateRandom())
			String inputParams = Str.Format("RequestGuid: %1, %2", requestGuid, .getInputParamsAsString(self))			
			Object logger = $kpofin.Logger
			
			Assoc	BTPIntegrationSettings = $KPOFIN.Utils.getBTPIntegrationSettings( prgCtx )
			Dynamic attrsMapping = Web.FromJson(BTPIntegrationSettings.attrsMapping)
			if isUndefined(attrsMapping) or Type(attrsMapping) != ListType
				res.errMsg = 'Incorrect attributes mapping setup'
				logger.logError("REST/UploadESF->attrsMapping. %message%. %inputParams%", assoc{'message': res.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':res.compoundID}) 
				.result( self, res )
				return
			end
			
			inputParams += ", " + .getBTPInputValuesStr(self.fEnvelope, attrsMapping)
					
			logger.logInfo("REST/UploadESF:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid})
					
			/*
			res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
			
			if !res.ok
				logger.logError("REST/UploadESF->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
				.result( self, res )
				return
			end
			
			prgCtx = res.data 
			*/
			Assoc	settings = $KPOFIN.Utils.getSettings( prgCtx )
			.fSettings = settings 			
			String esf = Str.Upper(self.fEnvelope.esf)
			res = $kpofin.Utils.checkExistInvoice( prgCtx, settings, esf)
			if res.ok
				// Alredy exists compound
				logger.logError("REST/UploadESF->checkExistInvoice. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':res.compoundID}) 
				res.ok = false
				.result( self, res )
				return
			else
				// create new compound
				CAPICONNECT	con = prgCtx.fDbConnect.fConnection
				CAPI.StartTransaction( con )		
				DAPINODE parentNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
															DAPI.BY_DATAID,\
															settings.invRegistratorsParentID )
				
				if IsError(parentNode) || IsUndefined(parentNode)
					retVal.errMsg = [KPOFIN_ERRORS.InvParentNotFound] + Str.String(parentNode)
					logger.logError("REST/UploadESF->getRegistratorFolder. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid}) 
					.result( self, retVal )
					CAPI.EndTransaction( con, CAPI.rollback )
					return
				end
				
				assoc newInvoiceFolderData = $KPOFIN.Utils.getStatusFolder( prgCtx, parentNode.pID, settings, "New Invoice" )
				if( !newInvoiceFolderData.ok )
					retVal.errMsg = newInvoiceFolderData.status
					logger.logError("REST/UploadESF->getNewInvoiceFolder. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid}) 
					.result( self, retVal )
					CAPI.EndTransaction( con, CAPI.rollback )
					return
				end
							
				string parentInvoiceName = esf
				assoc invoiceCompound = $KPOFIN.Utils.getParentInvoice( prgCtx, newInvoiceFolderData.node, parentInvoiceName, settings )
				if( !invoiceCompound.ok )
					retVal.errMsg = invoiceCompound.status
					logger.logError("REST/UploadESF->getParentInvoice. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid}) 
					.result( self, retVal )
					CAPI.EndTransaction( con, CAPI.rollback )
					return
				end
				
				if IsFeature(self.fEnvelope, "fileContent") && self.fEnvelope.fileContent
					Bytes data = Bytes.FromBase64( self.fEnvelope.fileContent )
					res  = .CreateAttachment( prgCtx, invoiceCompound.node, self.fEnvelope.fileName, self.fEnvelope.fileType, data)
					if !res.ok
						retVal = res
						logger.logError("REST/UploadESF->CreateAttachment. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
						.result( self, retVal )
						CAPI.EndTransaction( con, CAPI.rollback )
						return
					end
				end
				
				dapinode newNode = res.data
				
				res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, newNode.pID, { settings.FinanceInvoicesClassificationID }, { 199, 196 } )
				if( !res.ok )
					logger.logError("REST/UploadESF->ApplyClassifications. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':newNode.pID}) 
					.result( self, res )
					CAPI.EndTransaction( con, CAPI.rollback )
					return
				end
				
				object llnode = $LLIAPI.LLNodeSubsystem.GetItem( newNode.pSubType )
				res = llnode.NodeCategoriesGet( newNode )
								
				if( !res.ok )
					logger.logError("REST/UploadESF->getNodeCaregories. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':newNode.pID}) 
					.result( self, res )
					CAPI.EndTransaction( con, CAPI.rollback )
					return
				end
				
				dynamic itemAttrData = res.AttrData
				integer financeInvoicesCategoryID = settings.FinanceInvoicesCategoryID
				
				$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.ESFRegNumAttributeID, esf )
				$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.IsInvoiceAttributeID, true )
				
				res = .fillAttrData(prgCtx, itemAttrData, self.fEnvelope, attrsMapping)
				if( !res.ok )
					logger.logError("REST/UploadESF->fillAttrData. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':newNode.pID}) 
					.result( self, res )
					CAPI.EndTransaction( con, CAPI.rollback )
					return
				end
				
				res = llNode.NodeCategoriesUpdate( newNode, itemAttrData )
				if( !res.ok )
					retVal.errMsg = "Cant update categories for node " + newNode.pName + ": " + Str.String( res.errMsg )
					logger.logError("REST/UploadESF->NodeCategoriesUpdate. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':newNode.pID}) 
					.result( self, retVal )
					CAPI.EndTransaction( con, CAPI.rollback )
					return
				end
				
				retVal.ok = true
				retVal.status = "Success"
				retVal.nodeID = newNode.pID
				logger.logInfo("REST/UploadESF:Finish. RequestGuid: %guid%. %status%", assoc{'guid':requestGuid, 'nodeid': newNode.pID, 'status':retVal.status, 'nodeid':newNode.pID})
				.result( self, retVal )
				CAPI.EndTransaction( con, CAPI.COMMIT )
				return
			end
			
			return
		end
	
	endscript
			
end
