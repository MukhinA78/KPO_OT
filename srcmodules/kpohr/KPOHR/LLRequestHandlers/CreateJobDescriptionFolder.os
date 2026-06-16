package KPOHR::LLRequestHandlers

public object CreateJobDescriptionFolder inherits KPOHR::#'KPOHR LLRequestHandler'#
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Dynamic res
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined}		

		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'CreatePositionFoldersAgent' )
				
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings kpohr:CreateJobDescriptionFolder"
			return retVal
		end		
		
		Integer rootFolderID = res.RootFolder
		Integer templateFolderID = res.TemplateFolder
				
		DAPINODE parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, rootFolderID)
		if IsError( parentNode )
			retVal.ok = false
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetParentNode] + " " + Str.String(parentNode)
			return retVal
		end
		
		//Get template folder
		DAPINODE templateNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, templateFolderID)
		if IsError( templateNode )
			retVal.ok = false
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetTemplateNode] + " " + Str.String(templateNode)
			return retVal
		end
		
		res = $KPOHR.Utils.CreateFolder(prgCtx, r.Name, parentNode, templateNode, r.ID )
			
		/*if !res.ok && IsUndefined(Str.LocateI(res.errMsg, "Folder already exists"))
			retVal.ok = false
			retVal.errMsg = res.errMsg
		else
			retVal.ok = true
			retVal.errMsg = ""	
		end*/
		
			retVal.ok = true
			retVal.errMsg = ""			
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		
	end	
end
