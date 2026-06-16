package KPOINTEGRATIONS::RestAPIs2::Signing

public Object GetSignatureInfo inherits KPOINTEGRATIONS::RestAPIs2::Signing::RestAPIs2
	override	String	fAction = "GetSignatureInfo"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = { @prototypes,
			{ 'doc_id'		, IntegerType,	'docId'		, true }
		}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		Assoc retVal  = assoc{"ok": false, "errMsg": Undefined} 
		objRef	prgCtx = self.fPrgCtx
		integer doc_id = self.fEnvelope.doc_id
			
		String requestGuid = GUID.ToString(GUID.CreateRandom())
		String inputParams = Str.Format("RequestGuid: %1, DocID: %2", requestGuid, doc_id)
		Object logger = $kpointegrations.Logger
		Assoc loggerParams = assoc{'inputParams':inputParams, 'guid':requestGuid, 'nodeid':doc_id}
		logger.logInfo("REST/GetSignatureInfo:Start. %inputParams%", loggerParams)
		
		if( !doc_id )
			retVal.errMsg = "Parametr DocID skipped"
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/GetSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		
		if IsUndefined( settings ) or IsError( settings )
			retVal.errMsg = "Settings for EDS not set"
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/GetSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal)
			return
		end		
		
		assoc permData = $KPOINTEGRATIONS.Utils.checkPermission( prgCtx, doc_id )
		if( !permData.ok )
			loggerParams.errMsg = permData.errMsg 
			logger.logError("REST/GetSignatureInfo->checkPermission: %errMsg%, %inputParams%", loggerParams)
			.result( self, permData )
			return
		end
		
		string sqlStr = str.format( "select x.XDataID from RM_DocXRef x " + \
									" join DTree d on d.DataID = x.XDataID " + \
									" where x.DataID = %1 and x.DocXRefTyp=N'SIGN_ORIGINAL' " + \
									" order by d.CreateDate desc", doc_id )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		if!( res.ok && length( res.data ) > 0 )
			retVal.errMsg = "File wasn't signed"
			loggerParams.errMsg = retVal.errMsg
			logger.logWarning("REST/GetSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		integer		xNodeID = res.data[ 1 ].XDataID
		dynamic		xNode= DAPI.GetNodeByID(prgCtx.dApiSess(), DAPI.BY_DATAID, xNodeID)
		if( isError( xNode ) )
			retVal.errMsg = error.errorToString( xNode )
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/GetSignatureInfo->xNode: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		dynamic		origNode = DAPI.GetNodeByID(prgCtx.dApiSess(), DAPI.BY_DATAID, doc_id)
		if( isError( origNode ) )			
			retVal.errMsg = error.errorToString( origNode )
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/GetSignatureInfo->origNode: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		if length(Str.Elements(xNode.pName, "_")) < 2
			retVal.errMsg = "The signature file is corrupted"
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/GetSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		if Str.Elements(xNode.pName, "_")[1] != Str.String(origNode.pVersionNum)
			retVal.errMsg = "The version of the source document does not match the signature version"
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/GetSignatureInfo: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		assoc bytesData = $KPOINTEGRATIONS.Utils.getNodeBytes( xNode )
		if( !bytesData.ok )	
			retVal.errMsg = bytesData.errMsg
			loggerParams.errMsg = retVal.errMsg
			logger.logError("REST/GetSignatureInfo->bytesData: %errMsg%, %inputParams%", loggerParams)
			.result( self, retVal )
			return
		end
		
		string Base64Data = Bytes.ToBase64( bytesData.data.bytes )
		.result( self, assoc{ "ok":true, "data" : Base64Data } )
		loggerParams.SigNode = xNode.pName
		logger.logInfo("REST/GetSignatureInfo:Finish. %inputParams%, SigNode: %SigNode%", loggerParams)
		return
	end
	
end
