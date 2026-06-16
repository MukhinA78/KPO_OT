package KPOINTEGRATIONS::LLRequestHandlers::EDS

public Object VerifySignature2 inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
				
	override	Dynamic	fPrototype = {\
					{ "origNodeID", IntegerType, "origNodeID", TRUE, Undefined },
					{ "signNodeID", IntegerType, "signNodeID", TRUE, Undefined }
					}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined}
		Dynamic res
		Assoc files = assoc{} 
		
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		if IsUndefined( settings ) or IsError( settings )
			retVal.ok = false
			retVal.errMsg = "Settings for EDS not set "  + Str.String( settings )
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )	
		end
		
		//original
		res = $KPOINTEGRATIONS.Utils.fetchNodeToFile(prgCtx, r.origNodeID)
		
		if !res.ok 	
			retVal.ok = false
			retVal.errMsg = Str.Format("Fetching node %1 : %2", r.origNodeID,  res.errMsg)
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		
		files.SourceFile = res.data
		
		//signatured
		res = $KPOINTEGRATIONS.Utils.fetchNodeToFile(prgCtx, r.signNodeID)
		
		if !res.ok 	
			retVal.ok = false
			retVal.errMsg = Str.Format("Fetching node %1 : %2", r.signNodeID,  res.errMsg)
			retVal.message = .generateMessage(retVal)
			File.Delete(files.SourceFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		
		files.SignatureFile = res.data
			
		String url = settings.host_port + "/Api/verifying/Verify"
		Assoc headers = assoc{"accept": "*/*", "X-API-KEY": settings.api_key}
		Assoc textFields = assoc{ "IgnoreDateCertificateValidation": "true" }
		
		res = $KPOINTEGRATIONS.WebUtils.Request(Undefined, Undefined, Undefined, url, "POST", headers, textFields, files)
		
		if !res.ok
			retVal.ok = false
			retVal.errMsg = Str.Format("Verify service error: %1", res.errMsg)
			retVal.message = .generateMessage(retVal)
			File.Delete(files.SourceFile)
			File.Delete(files.SignatureFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )	
		end
				
		if res.data.code > 200
			retVal.ok = false
			retVal.errMsg = Str.Format("Verify service error: %1 %2: %3", res.data.code, res.data.codeDescr, res.data.Body)
			retVal.message = .generateMessage(retVal)
			File.Delete(files.SourceFile)
			File.Delete(files.SignatureFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )	
		end
		
		File.Delete(files.SourceFile)
		File.Delete(files.SignatureFile)
		
		// get guid from comment xref
		String query = "SELECT x.DocXRefComment FROM RM_DocXRef x " + \
						" where x.DocXRefTyp = 'SIGN_ORIGINAL' and x.DataID = " + Str.String(r.origNodeID) + \
						"and x.XDataID = " + Str.String(r.signNodeID)
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false) 
		if !res.ok
			retVal.ok = false
			retVal.errMsg = Str.Format("Can't get xReference for nodes: %1 %2", r.origNodeID, r.signNodeID)
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )	
		end
		
		if length(res.data) == 0
			retVal.ok = false
			retVal.errMsg = Str.Format("Can't get xReference for nodes: %1 %2", r.origNodeID, r.signNodeID)
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )	
		end
		
		if length(res.data[1].DocXRefComment) < 32
			retVal.ok = false
			retVal.errMsg = Str.Format("Can't get xReference for nodes: %1 %2", r.origNodeID, r.signNodeID)
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )	
		end
		
		String signID = res.data[1].DocXRefComment
		url = Str.Format("%1/info/%2/signers", settings.host_port, signID)
		headers = assoc{"accept": "*/*", "X-API-KEY": settings.api_key}
		
		//signature info
		// we can get info json from /api/info/%1/signers, but now we just insert iframe html of info/%1/signers
				
		retVal.infoSigners = url
		
		retVal.ok = true
		retVal.data = Undefined
		retVal.errMsg = ""
		
		retVal.message = .generateMessage(retVal, "<b>Success!</b>")
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
	end
	
	function String generateMessage(Assoc retVal, String success = Undefined)
		String value
		if IsDefined(retVal.errMsg) && length(retVal.errMsg) > 0
			value = "<b>Error:</b> " + retVal.errMsg
		else
			if retVal.ok
				if IsDefined(success)
					value = success
				else
					value = "<b>Success!</b>"
				end
			else
				value = "<b>Error!</b>"
			end
		end
		Assoc	options = Assoc{"type" : "Messages",
								"style" : retVal.ok ? "success" : "error",
								"values" : { value } }
		return .HTMLControl( options ) 
	end
end
