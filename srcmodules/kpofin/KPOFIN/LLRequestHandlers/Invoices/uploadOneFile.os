package KPOFIN::LLRequestHandlers::Invoices

public Object uploadOneFile inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		Assoc retVal = Assoc{"ok":false, "status":Undefined}
		//String  sessionID = IsFeature(r, "sessionID") ? r.sessionID : Undefined
		
		Assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		
		if !(IsFeature(r, "file") && IsDefined(r.file) && Length(r.file) > 0)
			retVal.status = [KPOFIN_ERRORS.FileNotUploadToServer]
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
			
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : r.file_filename }
		
		DAPINODE parentNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													settings.pdfParsingTempFolderID )
												
		if IsError(parentNode) || IsUndefined(parentNode)
			retVal.status = [KPOFIN_ERRORS.XmlParentNotFound] + Str.String(parentNode)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		
		string fileName = r.file_filename
		integer len = length( Str.Elements( r.file_filename, '\\' ) )
		if( len > 0 )
			fileName = Str.Elements( r.file_filename, '\\' )[ len ]
		end
		String nodeName = Date.DateToString(Date.Now(), "%Y%m%d%H%M%S") + "_" + fileName
		
		string registrationNumber = Str.Catenate( Str.Elements(fileName, ".")[:-2] )
		string delSQL = "delete from [KPO_FIN_InvoiceAndXml] where [registrationNumber] like N'%%%1'"
		delSQL = str.format( delSQL, registrationNumber )
		$SSCOMMON.Utils.execSQL( prgCtx, this, delSQL, false )
		
		prgCtx.fDbConnect.StartTrans()
		//******* <<< Only create node >>> *******
		Assoc res = $KPOFIN.Utils.CreateNode(prgCtx, parentNode, nodeName, fileInfo)
		
		if !res.ok
			retVal.ok = false
			retVal.status = res.errMsg
			prgCtx.fDBConnect.EndTrans( false )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal))
		end
		
		DAPINODE newNode = res.value
								
		prgCtx.fDBConnect.EndTrans( true )
		retVal.dataID = newNode.pID
		retVal.rootID = settings.pdfParsingTempFolderID
		retVal.sessionID = Str.Format("%1", newNode.pGUID)				
		retVal.ok = true
		retVal.status = [KPOFIN.UploadedNotProcessed]
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )

	end
end
