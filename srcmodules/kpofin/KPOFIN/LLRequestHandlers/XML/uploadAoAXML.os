package KPOFIN::LLRequestHandlers::XML

public object uploadAoAXML inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "sessionID", StringType, "sessionID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		Assoc retVal = Assoc{"ok":false, "status":Undefined}
		String  sessionID = IsFeature(r, "sessionID") ? r.sessionID : Undefined
		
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
													settings.xmlTemplateParentID )
												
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
		string delSQL = "delete from [KPO_FIN_AoAAndXml] where [registrationNumber] like N'%%%1'"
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
		
		//******* <<< Parsing XML >>> *******
		res = $KPOFIN.Utils.ParseAoAXML(prgCtx, newNode, r.file)
		
		if !res.ok
			retVal.ok = false
			retVal.status = res.errMsg
			prgCtx.fDBConnect.EndTrans( false )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal))
		end
		
		string aoaItemStr =  Str.ValueToString(res.data(0))
		
		RecArray xmlInfo = RecArray.Create({"registrationNumber", "sessionID", "status", "errMsg", "xmlDataID", "xmlUploadDate", "content"})
				
		RecArray.AddRecord(xmlInfo, {registrationNumber, sessionID, 0, "", newNode.pID, Date.Now(), aoaItemStr})
		
		if Length(xmlInfo) == 0
			retVal.ok = false
			retVal.status = [KPOFIN_ERRORS.NotFoundRegisterNumberInXML]
			prgCtx.fDBConnect.EndTrans( false )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal))
		end
		//******* <<< Insert info to DB >>> *******
		res = $KPOFIN.Utils.AoAXMLInfoToDB(prgCtx, xmlInfo)
		
		if !res.ok
			retVal.ok = false
			retVal.status = res.errMsg
			prgCtx.fDBConnect.EndTrans( false )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal))
		end
		
		prgCtx.fDBConnect.EndTrans( true )
		
		retVal.ok = true
		retVal.status = [KPOFIN.UploadedNotProcessed]
		retVal.data = xmlInfo[1]
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
	end
end
