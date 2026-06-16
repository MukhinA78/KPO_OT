package KPOINTEGRATIONS::RestAPIs2::Signing

public Object AddSignatureInfo inherits KPOINTEGRATIONS::RestAPIs2::Signing::RestAPIs2
	override	String	fAction = "AddSignatureInfo"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = { @prototypes,
			{ 'doc_id'		, IntegerType,	'docId'		, true },
			{ 'bytesData'	, StringType,	'content'	, true },
			{ 'guid'		, StringType,	'guid'		, true }
		}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		objRef	prgCtx = self.fPrgCtx
		Assoc retVal  = assoc{"ok": false, "errMsg": Undefined} 
		integer doc_id = self.fEnvelope.doc_id
		string	_guid = self.fEnvelope.guid
		
		String requestGuid = GUID.ToString(GUID.CreateRandom())
		String inputParams = Str.Format("RequestGuid: %1, DocID: %2, guid: %3", requestGuid, doc_id, _guid)
		Object logger = $kpointegrations.Logger
		Assoc loggerParams = assoc{'inputParams':inputParams, 'guid':requestGuid, 'nodeid':doc_id}
		logger.logInfo("REST/AddSignatureInfo:Start. %inputParams%", loggerParams)
		
		if( !doc_id )
			retVal.errMsg = "Parametr DocID skipped"
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/AddSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		if( !( isDefined( _guid ) && Str.Trim( _guid ) != '' ) )
			retVal.errMsg = "Parametr guid skipped."
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/AddSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		if IsUndefined( settings ) or IsError( settings )
			retVal.errMsg = "Settings for EDS not set"
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/AddSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal)
			return
		end
		
		string base64Data = self.fEnvelope.bytesData
		
		if( !( isDefined( base64Data ) && Str.Trim( base64Data ) != '' ) )
			retVal.errMsg = "Parametr bytesData skipped."
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/AddSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		Bytes data = Bytes.FromBase64( base64Data )
		dynamic origNode = DAPI.GetNodeByID(prgCtx.dApiSess(), DAPI.BY_DATAID, doc_id )
		if( isError( origNode ) )
			retVal.errMsg = error.errorToString( origNode )
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/AddSignatureInfo->origNode: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		assoc permData = $KPOINTEGRATIONS.Utils.checkPermission( prgCtx, doc_id )
		if( !permData.ok )
			loggerParams.errMsg = permData.errMsg 
			logger.logError("REST/AddSignatureInfo->checkPermission: %errMsg%, %inputParams%", loggerParams)
			.result( self, permData )
			return
		end
		
		assoc res = $KPOINTEGRATIONS.SignUtils.CreateAttachment( prgCtx, settings.rootfolder_ID, origNode, data )
		if !res.ok
			retVal.errMsg = "Create attachment : " + Str.String( res.errMsg )
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/AddSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		dapinode signNode = res.data
		
		res = $KPOINTEGRATIONS.SignUtils.CreateXReference(prgCtx, origNode.pID, signNode.pID, "SIGN_ORIGINAL", _guid )
		if !res.ok
			//DAPI.DeleteNode(signNode)
			retVal.errMsg = "Create Xref : " + Str.String( res.errMsg )
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/AddSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		.result( self, assoc{ "ok":true } )
		loggerParams.SigNodeID = signNode.pID
		loggerParams.SigNodeName = signNode.pName
		logger.logInfo("REST/AddSignatureInfo:Finish. %inputParams%, SigNodeID: %SigNodeID%, SigNodeName: %SigNodeName%", loggerParams)
		return
	end
end
