package KPOMARKETING::Functions

public Object WorkUtils inherits KPOMARKETING::KPOMarketingRoot
	
	public function Assoc GetWorkAttrInitiationName(\
		Object prgCtx, \
		Integer workID, \
		Assoc attrPkg)
		
		Assoc defsName
		Assoc defsID
		Assoc defsAttr
		
		Assoc attr
		for attr in attrPkg.Children
			if (IsDefined(attr.DisplayName) && attr.Name == 'Initiation_Name')
				defsName.(attr.DisplayName) = attr.ID
				defsID.(attr.ID) = attr.DisplayName
				defsAttr.(attr.DisplayName) = attr
			end
		end
		
		return .OK( Assoc{"defsName": defsName, "defsID": defsID, "defsAttr": defsAttr})
	end
	
	public function Assoc UpdateWorkAttrValues(\
		Object prgCtx, \
		RecArray workData, \
		Assoc attrValues, \
		Boolean silent = FALSE)
		
		Object pkgType = $WFMain.WFPackageSubsystem.GetItemByName("WFAttributes")
		Boolean found = FALSE
		
		Dynamic pkg
		for pkg in workData
			if ({pkg.TYPE, pkg.SUBTYPE} == {pkgType.fType, pkgType.fSubType})
				found = TRUE
				break
			end
		end
		
		if (!found)
			return .ERR(Str.Format([KPOMARKETING.CantFindAttributesPackage], ""))
		end
		
		Assoc attrPkg = pkg.USERDATA.Content.RootSet
		Assoc attrData = attrPkg.ValueTemplate.Values[1]
		
		Assoc res = .GetWorkAttrInitiationName(prgCtx, UNDEFINED, attrPkg)
		if (!res.ok)
			return res
		end
		
		Assoc attrNames = res.value.defsName
		
		String attrName
		for attrName in Assoc.Keys(attrValues)
			if IsFeature(attrNames, attrName)
				Integer attrID = attrNames.(attrName)
				if IsFeature(attrData, attrID)
					attrData.(attrID).Values[1] = attrValues.(attrName)
				end
			elseif (!silent)
				return .ERR(Str.Format([KPOMARKETING.CantGetWorkAttribute], attrName))
			end
		end
		
		pkg.USERDATA.Content.RootSet.ValueTemplate.Values[1] = attrData
		return .OK(workData)
	end
	
	string Template_InitiationItemAttrValues_CacheKey = "%1_InitiationItemAttrValues"
	
	public function Assoc UpdateWFDraftForm( Record mapInfo, Dynamic node, Assoc nodeClassification )
		
		Assoc res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		if(!IsDefined(node))
			return $KPOMARKETING.ERR(Str.Format([KPOMARKETING.ArgIsUndefined], "node" ))
		end
		
		if (Type(node) == IntegerType)
			node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, node)
			if IsError(node)
				return .ERR('Could not get Initiated Item Node')
			end	
		end
		
		res = $KPOMARKETING.NodeUtils.HasMarketingClassification(prgCtx, nodeClassification)
		if(!res.ok)
			return res
		end
		
		RecArray workData = mapInfo.WORK_PACKAGES
		Assoc updateData = Assoc{"Initiation Name": node.pName}
		
		res = .UpdateWorkAttrValues(prgCtx, workData, updateData)
		if (res.ok)
			mapInfo.WORK_PACKAGES = res.value
		end
		
		return .OK(mapInfo)
	end
	
	public function Assoc GetWfAttrValueByName(Object prgCtx, \
		WAPIWORK	work, \
		Integer		workID, \
		String 	attrName )
		
		Dynamic attrValue
		
		Assoc res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
		if(!res.OK)
			return .ERR(res.errMsg)
		end
		
		Assoc  attrVals = res.value
		
		if ( IsDefined( attrVals ) && IsFeature( attrVals, attrName ) && \
				IsDefined( attrVals.( attrName ) ) && Length( attrVals.( attrName ) ) > 0 )
			attrValue  = attrVals.( attrName )[1]	
		end
		
		return .OK(attrValue)
	end
	
	function Assoc UpdateWFAttrValueByName( \
		Object		prgCtx, \
		WAPIWORK	work, \
		Integer		workID,
		string attrName,
		Dynamic attrValue )
		
		Assoc 		data
		boolean		attrsIsFound = false
		recarray array = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		Object		wapiCtx = prgCtx.WSession()
		
		data.Id = workID
		if !isError( array ) && isDefined( array ) && Length( array ) > 0
			dynamic r
			for r in array
				Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
				if ( IsDefined( dataType ) )
					
					if( dataType.OSName == 'WFAttributes' )
						
						dynamic child, uData = r.USERDATA
						
						for child in uData.Content.RootSet.Children
							if ( child.Name == attrName )
								attrsIsFound = true
								r.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( child.ID ).Values[1] = attrValue
							end
						end
					end
				end
				if( attrsIsFound )
					data.content = r.USERDATA.Content
					break
				end
			end
		end
		
		if ( attrsIsFound )
			Object pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
			assoc updateRes
			string errMsg
			
			if ( IsDefined( pkgType ) )
				updateRes = pkgType._UpdateAttributes( prgCtx, data )
				errMsg = updateRes.errsg
			end
			
			if ( !wapiCtx.EndTrans( updateRes.ok ) )
				return .ERR(errMsg)
			end
		end
		
		return .OK()
	end
	
	function Assoc TagServiceGenerateTemplateDoc( \
		Object		prgCtx, \
		Integer		workID, \
		Integer		subWorkID, \
		Integer 	taskID, \
		WAPIWORK	work )
		
		Assoc		retVal
		Dynamic		response, JSONResult
		
		retVal.ok = TRUE
		retval.errMsg = ''
		
		Assoc		res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
		if ( !res.ok )
			return res
		end
		
		Assoc			attrVals = res.value
		String			folderAttrName = 'Service Folder Name'
		String			folderName = ''
		Integer			folderID
		String			fileName = ''
		String			attrFileName = 'Initiation Name'
		String			attrTemplateName = 'TemplateName'
		String			templateName = ''
		
		if ( IsDefined( attrVals ) && IsFeature( attrVals, folderAttrName ) && \
				IsDefined( attrVals.( folderAttrName ) ) && Length( attrVals.( folderAttrName ) ) > 0 )
			
			folderName = Str.String( attrVals.( folderAttrName )[1] )
			
			RecArray	workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			Object		pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
			Dynamic		pkgWF
			Integer		attachID = Undefined
			
			for pkgWF in workData
				
				if ( { pkgWF.TYPE, pkgWF.SUBTYPE } == { pkgType.fType, pkgType.fSubType } )
					
					attachID = pkgWF.UserData
					break
				end
			end
			
			if ( IsDefined( attachID ) )
				
				DAPINODE	node = DAPI.GetNodeByID( PrgCtx.DSession().fSession, DAPI.BY_DATAID, attachID )
				Assoc		attachments
				Dynamic		attachment
				
				attachments = pkgType.GetAllWorkflowAttachments( prgCtx, node )
				
				for attachment in attachments
					
					if ( attachment.pSUBTYPE == $TypeFolder ) && ( attachment.pNAME == folderName )
						
						folderID = attachment.pID
					end
				end
			end
		end
		
		if ( IsFeature( attrVals, attrFileName ) && IsDefined( attrVals.( attrFileName ) ) && Length( attrVals.( attrFileName ) ) > 0 )
			
			fileName = Str.String( attrVals.( attrFileName )[1] )
		end
		
		if ( IsFeature( attrVals, attrTemplateName ) && IsDefined( attrVals.( attrTemplateName ) ) && Length( attrVals.( attrTemplateName ) ) > 0 )
			
			templateName = Str.String( attrVals.( attrTemplateName )[1] )
		end
		
		Assoc			params = Assoc{ "Template Type": templateName }
		Assoc			resAttributes = $KPOMARKETING.WfAttrUtils.GetAssocAllAttributes(
												workID,
												subWorkID,
												taskID )
		
		if ( resAttributes.ok )
			
			Assoc.Merge( params, resAttributes.value )
		else
			
			retVal.ok = FALSE
			retVal.errMsg = resAttributes.errMsg
			return retVal
		end
		
		$SSCommon.TemplateUtils.DeletePreviousTempFiles( prgCtx )
		
		String			serverName
		Assoc			fRet
		
		fRet = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		
		if ( fRet.ok == FALSE )
			
			retVal.ok = FALSE
			retVal.errMsg = fRet.errMsg
			return retVal
		else
			
			serverName = fRet.serverName
		end
		
		String url = "/api/values/document"
		
		Assoc textFields
		textFields.attributes = Web.EncodeForURL($WEBLL.JSONUtils.ToJSON(params))
		
		response = $KPOINTEGRATIONS.WebUtils.Request(fRet.protocol, serverName, Undefined, url, "POST", assoc{}, textFields, assoc{})
		
		if !response.ok
			retVal = assoc{"ok":false, "errMsg":response.errMsg}
			return retVal
		end
		
		//if response.data.code != 200
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			retVal = assoc{"ok":false, "errMsg":Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)}
			return retVal
		end
		
		String			_guid
		CAPICONNECT		LLConnect = prgCtx.fDBConnect.fConnection
		Bytes			data
		String			ext
		
		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			retVal.ok = false
			retVal.errMsg = JSONResult.ErrorMessage
			return retVal
		end
		
		_guid = JSONResult.Result
		
		if ( _guid != 'XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX' )
			
			String		  sqlTemplate = "select t.Data, t.Extension from SAPDM_DOC_TEMP_AUX t where t.Guid = CONVERT(uniqueidentifier,'" +
				 
				_guid + 
				"')"
			
			Dynamic		 result = CAPI.Exec( LLConnect, sqlTemplate )
			
			if ( IsNotError( result ) && Length( result ) == 1 )
				
				data = result[1].Data
				ext = result[1].Extension
			else
				
				retVal.ok = FALSE
				retVal.errMsg = [KPOMARKETING.ProblemGeneratingDocument]
				retVal.apiError = undefined
				
				return retVal
			end
		else
			
			retVal.ok = FALSE
			retVal.errMsg = [KPOMARKETING.ProblemGeneratingDocument]
			retVal.apiError = undefined
			
			return retVal
		end
		
		prgCtx = $CMBASE.Utils.GetAdminPrgCtx(prgCtx)
		
		if ( retVal.ok )
			
			Dynamic		parentNode = DAPI.GetNodeById( prgCtx.dSession().fSession, DAPI.BY_DATAID, folderID )
			String		fullFileName = fileName + '.' + ext
			Assoc		nameUnique = $LLIAPI.NodeUtil.IsNameUnique( fullFileName, parentNode )
			Dynamic		docNode
			
			if ( nameUnique.ok )
				
				Assoc	   nodeInfo
				Dynamic	 checkVal
				Object	  llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeDocument )
				
				checkVal = llNode.NodeAlloc ( parentNode, fullFileName, nodeInfo )
				
				if ( checkVal.ok == TRUE )
					
					docNode = checkVal.Node
					checkVal = llNode.NodeCreate ( docNode, parentNode, nodeInfo )
				end
			else
				
				Object	  dapiCtx
				RecArray	recs
				Assoc	   resCtx
				Dynamic	 docID
				
				resCtx = $LLIAPI.NodeUtil.FindDAPICtx( parentNode )
				
				if ( resCtx.ok == TRUE )
					
					dapiCtx = resCtx.DapiCtx
				else
					
					retVal.ok = FALSE
					retVal.errMsg = resCtx.errMsg
					retVal.apiError = resCtx.apiError
				end
				
				recs = CAPI.Exec(
						dapiCtx.fDbConnect.fConnection,
						'SELECT DataID FROM DTree WHERE OwnerID=:A1 AND ParentID=:A2 AND Name=:A3',
						parentNode.pVolumeID,
						parentNode.pID,
						fullFileName )
				
				docID = recs[1].DataID
				docNode = DAPI.GetNodeByID( prgCtx.dSession().fSession, DAPI.BY_DATAID, docID )
			end
			
			String 			verMimeType = $WEBDSP.MIMETypePkg.GetFileExtMIMEType( ext )
			Assoc			ret = $LLIAPI.NodeUtil.StreamBytesToNode( docNode, data, docNode.pName, verMimeType )
			
			retVal.ok = ret.ok
			retVal.errMsg = ret.errMsg
		end
		
		return retVal
	end	
	
	function Assoc TagServiceGenerateTemplateDocPost( \
		Object		prgCtx, \
		Integer		workID, \
		Integer		subWorkID, \
		Integer 	taskID, \
		WAPIWORK	work )
		
		Assoc		retVal
		Dynamic		response, JSONResult
		
		retVal.ok = TRUE
		retval.errMsg = ''
		
		Assoc res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
		if ( !res.ok )
			return res
		end
		
		Assoc			attrVals = res.value
		String			folderAttrName = 'Service Folder Name'
		String			folderName = ''
		Integer			folderID
		String			fileName = ''
		String			attrFileName = 'Initiation Name'
		String			attrTemplateName = 'TemplateName'
		String			templateName = ''
		
		if ( IsDefined( attrVals ) && IsFeature( attrVals, folderAttrName ) && \
				IsDefined( attrVals.( folderAttrName ) ) && Length( attrVals.( folderAttrName ) ) > 0 )
			
			folderName = Str.String( attrVals.( folderAttrName )[1] )
			
			RecArray	workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			Object		pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
			Dynamic		pkgWF
			Integer		attachID = Undefined
			
			for pkgWF in workData
				
				if ( { pkgWF.TYPE, pkgWF.SUBTYPE } == { pkgType.fType, pkgType.fSubType } )
					
					attachID = pkgWF.UserData
					break
				end
			end
			
			if ( IsDefined( attachID ) )
				
				DAPINODE	node = DAPI.GetNodeByID( PrgCtx.DSession().fSession, DAPI.BY_DATAID, attachID )
				Assoc		attachments
				Dynamic		attachment
				
				attachments = pkgType.GetAllWorkflowAttachments( prgCtx, node )
				
				for attachment in attachments
					
					if ( attachment.pSUBTYPE == $TypeFolder ) && ( attachment.pNAME == folderName )
						
						folderID = attachment.pID
					end
				end
			end
		end
		
		if ( IsFeature( attrVals, attrFileName ) && IsDefined( attrVals.( attrFileName ) ) && Length( attrVals.( attrFileName ) ) > 0 )
			
			fileName = Str.String( attrVals.( attrFileName )[1] )
		end
		
		if ( IsFeature( attrVals, attrTemplateName ) && IsDefined( attrVals.( attrTemplateName ) ) && Length( attrVals.( attrTemplateName ) ) > 0 )
			
			templateName = Str.String( attrVals.( attrTemplateName )[1] )
		end
		
		Assoc			params = Assoc{ "Template Type": templateName }
		Assoc			resAttributes = $KPOMARKETING.WfAttrUtils.GetAssocAllAttributes(
												workID,
												subWorkID,
												taskID )
		
		if ( resAttributes.ok )
			
			Assoc.Merge( params, resAttributes.value )
		else
			
			retVal.ok = FALSE
			retVal.errMsg = resAttributes.errMsg
			
			return retVal
		end
		
		$SSCommon.TemplateUtils.DeletePreviousTempFiles( prgCtx )
		
		String			serverName
		Assoc			fRet
		
		fRet = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		
		if ( fRet.ok == FALSE )
			
			retVal.ok = FALSE
			retVal.errMsg = fRet.errMsg
			
			return retVal
		else
			
			serverName = fRet.serverName
		end
		
		String url = "/api/values/document"
		
		Assoc textFields
		textFields.attributes = Web.EncodeForURL($WEBLL.JSONUtils.ToJSON(params))
		
		response = $KPOINTEGRATIONS.WebUtils.Request(fRet.protocol, serverName, Undefined, url, "POST", assoc{}, textFields, assoc{})
		
		if !response.ok
			retVal = assoc{"ok":false, "errMsg":response.errMsg}
			return retVal
		end
		
		//if response.data.code != 200
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			retVal = assoc{"ok":false, "errMsg":Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)}
			return retVal
		end
		
		String			_guid
		CAPICONNECT		LLConnect = prgCtx.fDBConnect.fConnection
		Bytes			data
		String			ext
		
		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			retVal.ok = false
			retVal.errMsg = JSONResult.ErrorMessage
			return retVal
		end
		
		_guid = JSONResult.Result
		
		if ( _guid != 'XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX' )
			
			String		sqlTemplate = "select t.Data, t.Extension from SAPDM_DOC_TEMP_AUX t where t.Guid = CONVERT(uniqueidentifier,'" + _guid + "')"
			
			Dynamic		result = CAPI.Exec( LLConnect, sqlTemplate )
			
			if ( IsNotError( result ) && Length( result ) == 1 )
				
				data = result[1].Data
				ext = result[1].Extension
			else
				
				retVal.ok = FALSE
				retVal.errMsg = [KPOMARKETING.ProblemGeneratingDocument]
				retVal.apiError = undefined
				
				return retVal
			end
		else
			
			retVal.ok = FALSE
			retVal.errMsg = [KPOMARKETING.ProblemGeneratingDocument]
			retVal.apiError = undefined
			
			return retVal
		end
		
		prgCtx = $CMBASE.Utils.GetAdminPrgCtx(prgCtx)
		
		if ( retVal.ok )
			
			Dynamic		parentNode = DAPI.GetNodeById( prgCtx.dSession().fSession, DAPI.BY_DATAID, folderID )
			String		fullFileName = fileName + '.' + ext
			Assoc		nameUnique = $LLIAPI.NodeUtil.IsNameUnique( fullFileName, parentNode )
			Dynamic		docNode
			
			if ( nameUnique.ok )
				
				Assoc		nodeInfo
				Dynamic		checkVal
				Object		llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeDocument )
				
				checkVal = llNode.NodeAlloc ( parentNode, fullFileName, nodeInfo )
				
				if ( checkVal.ok == TRUE )
					
					docNode = checkVal.Node
					checkVal = llNode.NodeCreate ( docNode, parentNode, nodeInfo )
				end
			else
				
				Object		dapiCtx
				RecArray	recs
				Assoc		resCtx
				Dynamic		docID
				
				resCtx = $LLIAPI.NodeUtil.FindDAPICtx( parentNode )
				
				if ( resCtx.ok == TRUE )
					
					dapiCtx = resCtx.DapiCtx
				else
					
					retVal.ok = FALSE
					retVal.errMsg = resCtx.errMsg
					retVal.apiError = resCtx.apiError
				end
				
				recs = CAPI.Exec(
						dapiCtx.fDbConnect.fConnection,
						'SELECT DataID FROM DTree WHERE OwnerID=:A1 AND ParentID=:A2 AND Name=:A3',
						parentNode.pVolumeID,
						parentNode.pID,
						fullFileName )
				
				docID = recs[1].DataID
				
				docNode = DAPI.GetNodeByID( prgCtx.dSession().fSession, DAPI.BY_DATAID, docID )
			end
			
			String			verMimeType = $WEBDSP.MIMETypePkg.GetFileExtMIMEType( ext )
			Assoc			ret = $LLIAPI.NodeUtil.StreamBytesToNode( docNode, data, docNode.pName, verMimeType )
			
			retVal.ok = ret.ok
			retVal.errMsg = ret.errMsg
		end
		
		return retVal
	end
	
	function Assoc TagServiceGeneratePDFDoc( \
		Object		prgCtx, \
		Integer		workID, \
		Integer		subWorkID, \
		Integer 	taskID, \
		WAPIWORK	work )
		
		Assoc		retVal
		Dynamic		response
		
		retVal.ok = TRUE
		retval.errMsg = ''
		
		Assoc	res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
		
		if ( !res.ok )
			
			return res
		end
		
		Assoc			attrVals = res.value
		String			folderAttrName = 'Service Folder Name'
		String			folderName = ''
		Integer			folderID
		
		if ( IsDefined( attrVals ) && IsFeature( attrVals, folderAttrName ) && \
				IsDefined( attrVals.( folderAttrName ) ) && Length( attrVals.( folderAttrName ) ) > 0 )
			
			folderName = Str.String( attrVals.( folderAttrName )[1] )
			
			RecArray		workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			Object			pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
			Dynamic			pkgWF
			Integer			attachID = Undefined
			
			for pkgWF in workData
				
				if ( { pkgWF.TYPE, pkgWF.SUBTYPE } == { pkgType.fType, pkgType.fSubType } )
					
					attachID = pkgWF.UserData
					break
				end
			end
			
			if ( IsDefined( attachID ) )
				
				DAPINODE	node = DAPI.GetNodeByID( PrgCtx.DSession().fSession, DAPI.BY_DATAID, attachID )
				Assoc		attachments
				Dynamic		attachment
				
				attachments = pkgType.GetAllWorkflowAttachments( prgCtx, node )
				
				for attachment in attachments
					
					if ( attachment.pSUBTYPE == $TypeFolder ) && ( attachment.pNAME == folderName )
						
						folderID = attachment.pID
					end
				end
			end
		end
		
		String		serverName
		Assoc		fRet
		
		fRet = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		
		if ( fRet.ok == FALSE )
			
			retVal.ok = FALSE
			retVal.errMsg = fRet.errMsg
			
			return retVal
		else
			
			serverName = fRet.serverName
		end
		
		String url = "/Action/ConvertWordInFolderToPdf?folderId=" + Str.String( folderID )
		response = $KPOINTEGRATIONS.WebUtils.Request(fRet.protocol, serverName, Undefined, url, 'POST')
		
		if !response.ok
			retVal = assoc{"ok":false, "errMsg":response.errMsg}
			return retVal
		end
		
		//if response.data.code != 200
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			retVal = assoc{"ok":false, "errMsg":Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)}
			return retVal
		end
		
		Dynamic		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			retVal.ok = false
			retVal.errMsg = JSONResult.ErrorMessage
			return retVal
		end
		
		
		return retVal
	end
	
	function Assoc TagServiceGeneratePDFXls( \
		Object		prgCtx, \
		Integer		workID, \
		Integer		subWorkID, \
		Integer 	taskID, \
		WAPIWORK	work )
		
		Assoc		retVal
		Dynamic		response
		
		retVal.ok = TRUE
		retval.errMsg = ''
		
		Assoc			res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
		
		if ( !res.ok )
			
			return res
		end
		
		Assoc			attrVals = res.value
		String			folderAttrName = 'Service Folder Name'
		String			folderName = ''
		Integer			folderID
		
		if ( IsDefined( attrVals ) && IsFeature( attrVals, folderAttrName ) && \
				IsDefined( attrVals.( folderAttrName ) ) && Length( attrVals.( folderAttrName ) ) > 0 )
			
			folderName = Str.String( attrVals.( folderAttrName )[1] )
			
			RecArray		workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			Object			pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
			Dynamic			pkgWF
			Integer			attachID = Undefined
			
			for pkgWF in workData
				
				if ( { pkgWF.TYPE, pkgWF.SUBTYPE } == { pkgType.fType, pkgType.fSubType } )
					
					attachID = pkgWF.UserData
					break
				end
			end
			
			if ( IsDefined( attachID ) )
				
				DAPINODE	node = DAPI.GetNodeByID( PrgCtx.DSession().fSession, DAPI.BY_DATAID, attachID )
				Assoc		attachments
				Dynamic		attachment
				
				attachments = pkgType.GetAllWorkflowAttachments( prgCtx, node )
				
				for attachment in attachments
					
					if ( attachment.pSUBTYPE == $TypeFolder ) && ( attachment.pNAME == folderName )
						
						folderID = attachment.pID
					end
				end
			end
		end
		
		String			serverName
		Assoc			fRet
		
		fRet = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		
		if ( fRet.ok == FALSE )
			
			retVal.ok = FALSE
			retVal.errMsg = fRet.errMsg
			
			return retVal
		else
			
			serverName = fRet.serverName
		end
		
		String			url = "/Action/ConvertExcelInFolderToPdf?folderId=" + Str.String( folderID )
		
		response = $KPOINTEGRATIONS.WebUtils.Request(fRet.protocol, serverName, Undefined, url, 'POST')
		
		if !response.ok
			retVal = assoc{"ok":false, "errMsg":response.errMsg}
			return retVal
		end
		
		//if response.data.code != 200
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			retVal = assoc{"ok":false, "errMsg":Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)}
			return retVal
		end
		
		Dynamic		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			retVal.ok = false
			retVal.errMsg = JSONResult.ErrorMessage
			return retVal
		end
		
		return retVal
	end
	
	function Assoc TagServiceGeneratePDFXlsBySpire( \
		Object		prgCtx, \
		Integer		workID, \
		Integer		subWorkID, \
		Integer 	taskID, \
		WAPIWORK	work )
		
		Assoc		retVal
		Dynamic		response
		
		retVal.OK = TRUE
		retval.errMsg = ''
		
		Assoc			res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
		
		if ( !res.ok )
			
			return res
		end
		
		Assoc			attrVals = res.value
		String			folderAttrName = 'Service Folder Name'
		String			folderName = ''
		Integer			folderID
		
		if ( IsDefined( attrVals ) && IsFeature( attrVals, folderAttrName ) && \
				IsDefined( attrVals.( folderAttrName ) ) && Length( attrVals.( folderAttrName ) ) > 0 )
			
			folderName = Str.String( attrVals.( folderAttrName )[1] )
			
			RecArray		workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			Object			pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
			Dynamic			pkgWF
			Integer			attachID = Undefined
			
			for pkgWF in workData
				
				if ( { pkgWF.TYPE, pkgWF.SUBTYPE } == { pkgType.fType, pkgType.fSubType } )
					
					attachID = pkgWF.UserData
					break
				end
			end
			
			if ( IsDefined( attachID ) )
				
				DAPINODE	node = DAPI.GetNodeByID( PrgCtx.DSession().fSession, DAPI.BY_DATAID, attachID )
				Assoc		attachments
				Dynamic		attachment
				
				attachments = pkgType.GetAllWorkflowAttachments( prgCtx, node )
				
				for attachment in attachments
					
					if ( attachment.pSUBTYPE == $TypeFolder ) && ( attachment.pNAME == folderName )
						
						folderID = attachment.pID
					end
				end
			end
		end
		
		String			serverName
		Assoc			fRet
		
		fRet = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		
		if ( fRet.ok == FALSE )
			
			retVal.ok = FALSE
			retVal.errMsg = fRet.errMsg
			
			return retVal
		else
			
			serverName = fRet.serverName
		end
		
		String	url = "/Action/ConvertExcelInFolderToPdfBySpire?folderId=" + Str.String( folderID )
		
		response = $KPOINTEGRATIONS.WebUtils.Request(fRet.protocol, serverName, Undefined, url, 'POST')
		
		if !response.ok
			retVal = assoc{"ok":false, "errMsg":response.errMsg}
			return retVal
		end
		
		//if response.data.code != 200
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			retVal = assoc{"ok":false, "errMsg":Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)}
			return retVal
		end
		
		Dynamic		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			retVal.ok = false
			retVal.errMsg = JSONResult.ErrorMessage
			return retVal
		end
		
		return retVal
	end	
	
	function Assoc TagServiceGeneratePDFXlsAttachBySpire( \
		Object		prgCtx, \
		Integer		workID, \
		Integer		subWorkID, \
		Integer 	taskID, \
		WAPIWORK	work )
		
		Assoc		retVal
		Dynamic		response
		
		retVal.OK = TRUE
		retval.errMsg = ''
		
		RecArray	workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		Object		pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
		Dynamic		pkgWF
		Integer		attachID = Undefined
		
		
		for pkgWF in workData
			
			if ( { pkgWF.TYPE, pkgWF.SUBTYPE } == { pkgType.fType, pkgType.fSubType } )
				
				attachID = pkgWF.UserData
				break
			end
		end
		
		String		serverName
		Assoc		fRet
		
		fRet = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		
		if ( fRet.ok == FALSE )
			
			retVal.ok = FALSE
			retVal.errMsg = fRet.errMsg
			
			return retVal
		else
			
			serverName = fRet.serverName
		end
		
		
		String		url = "/Action/ConvertExcelInFolderToPdfBySpire?folderId=" + Str.String( attachID )
		
		response = $KPOINTEGRATIONS.WebUtils.Request(fRet.protocol, serverName, Undefined, url, 'POST')
		
		if !response.ok
			retVal = assoc{"ok":false, "errMsg":response.errMsg}
			return retVal
		end
		
		//if response.data.code != 200
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			retVal = assoc{"ok":false, "errMsg":Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)}
			return retVal
		end
		
		Dynamic		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			retVal.ok = false
			retVal.errMsg = JSONResult.ErrorMessage
			return retVal
		end
		
		return retVal
	end
	
	function Assoc TagServiceGeneratePDFXlsSheetBySpire( \
		Object		prgCtx, \
		Integer		workID, \
		Integer		subWorkID, \
		Integer 	taskID, \
		WAPIWORK	work )
		
		Assoc		retVal
		Dynamic		response
		
		retVal.OK = TRUE
		retval.errMsg = ''
		
		Assoc			res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
		
		if ( !res.ok )
			
			return res
		end
		
		Assoc			attrVals = res.value
		String			SheetAttrName = 'ConvertSheetName'
		String			SheetName = ''
		
		if ( IsDefined( attrVals ) && IsFeature( attrVals, SheetAttrName ) && \
				IsDefined( attrVals.( SheetAttrName ) ) && Length( attrVals.( SheetAttrName ) ) > 0 )
			
			SheetName = Str.String( attrVals.( SheetAttrName )[1] )
		end
		
		RecArray	workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		Object		pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
		Dynamic		pkgWF
		Integer		attachID = Undefined
		
		for pkgWF in workData
			
			if ( { pkgWF.TYPE, pkgWF.SUBTYPE } == { pkgType.fType, pkgType.fSubType } )
				
				attachID = pkgWF.UserData
				break
			end
		end
		
		String			serverName
		Assoc			fRet
		
		fRet = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		
		if ( fRet.ok == FALSE )
			
			retVal.ok = FALSE
			retVal.errMsg = fRet.errMsg
			
			return retVal
		else
			
			serverName = fRet.serverName
		end
		
		String url = "/Action/ConvertExcelInFolderToPdfBySpire?folderId=%1&sheetName=%2"
		url = str.format( url,  attachID, SheetName )
		url = Str.ReplaceAll( url, ' ', '%20' )
		
		response = $KPOINTEGRATIONS.WebUtils.Request(fRet.protocol, serverName, Undefined, url, 'POST')
		
		if !response.ok
			retVal = assoc{"ok":false, "errMsg":response.errMsg}
			return retVal
		end
		
		//if response.data.code != 200
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			retVal = assoc{"ok":false, "errMsg":Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)}
			return retVal
		end
		
		Dynamic		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			retVal.ok = false
			retVal.errMsg = JSONResult.ErrorMessage
			return retVal
		end
		
		return retVal
	end	
	
	public function Assoc GetWfAttrAllValueByName(Object prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			String 	attrName )
			
		Dynamic val
		Assoc res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
		
		if(!res.OK)
			return .ERR(res.errMsg)
		end
		Assoc  attrVals = res.value
		
		List resultValues = {}
		if ( IsDefined( attrVals ) && IsFeature( attrVals, attrName ) && \
				IsDefined( attrVals.( attrName ) ) && Length( attrVals.( attrName ) ) > 0 )
			List values = attrVals.( attrName )
			if(Length(values) > 0)
				for val in values
					resultValues = {@resultValues, val}	
				end
			end
		end
		
		return .OK( resultValues )
	end
	
	function string GetWordTemplateManagerServerApp(Object prgCtx)
		
		String serverApp
		Assoc fRet = $SSCommon.TemplateUtils.GetServerApp(prgCtx)
		
		if ( !fRet.ok )
			
			serverApp = "wordtemplatemanager"
		else
			
			serverApp = fRet.serverApp
		end
		
		return serverApp
	end
	
	function Assoc GetNodeAttachments(Object prgCtx, WAPIWORK work, Integer workID, Object pkgType )
		
		RecArray workData = $WFMain.WAPIPkg.LoadWorkData(prgCtx, work)
		Dynamic		 pkgWF
		Integer		 attachID = Undefined
		
		for pkgWF in workData
			
			if ( { pkgWF.TYPE, pkgWF.SUBTYPE } == { pkgType.fType, pkgType.fSubType } )
				
				attachID = pkgWF.UserData
				break
			end
		end
		
		if ( IsDefined( attachID ) )
			
			DAPINODE	node = DAPI.GetNodeByID( PrgCtx.DSession().fSession, DAPI.BY_DATAID, attachID )
			return .OK(node)
		end
		
		return .ERR( str.Format([KPOMARKETING.CantGetWfAttachments], workID ) )
	end
	
	function Assoc SetInitiatedWorkflows( Object  prgCtx, 
										  Integer workID, \
										  Integer subWorkID, \
										  Integer taskID )
		
		Object  dapiCtx	= prgCtx.DSession()	
		Object  wapiCtx = prgCtx.WSession()
		Dynamic	dapiResult, taskInfo = wapiCtx.LoadTaskStatus( \
									workID, \
									subWorkID, \
									taskID )
		String initiatedWorkflowsName = $KPOMARKETING.NodeUtils.ExtendedData_InitiatedWorkflows_Name
		List initiatedWorkflows = {}
		
		if IsError(taskInfo)
			return Assoc{"ok":false, "errMsg": Str.String(taskInfo)}
		end
		
		Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
		DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID) 
		
		if isUndefined( mainDoc ) or isError ( mainDoc )
			return .ERR("Cant get mainDoc node: " + Str.String(mainDoc))
		end
		
		if( !IsDefined(mainDoc.pExtendedData) || Type( mainDoc.pExtendedData ) != Assoc.AssocType)
			return .ERR("Invalid value extendedData: " + Str.String(mainDoc.pExtendedData))
		end
		
		Assoc extendedData = mainDoc.pExtendedData
		
		if IsFeature(extendedData, initiatedWorkflowsName) && IsDefined(extendedData.(initiatedWorkflowsName))
			
			initiatedWorkflows = extendedData.(initiatedWorkflowsName)
		end
		
		Assoc workInfo
		workInfo.workId = workID
		workInfo.subWorkID = subWorkID
		initiatedWorkflows = {@initiatedWorkflows, workInfo}
		
		extendedData.InitiatedWorkflows = initiatedWorkflows
		mainDoc.pExtendedData = extendedData
		
		dapiResult = DAPI.UpdateNode(mainDoc, false)
		
		if IsError(dapiResult)
			
			return .ERR("Can't update mainDoc node: " + Str.String(dapiResult))
			
		end
		
		return .OK()
		
	end
	
	function string _GetInitiationItemAttrValues_CacheKey(Dynamic draftProcessId)
		return Str.Format(.Template_InitiationItemAttrValues_CacheKey, draftProcessId)
	end
	
	public function Assoc CacheInitiationItemAttrs( Dynamic draftProcessId, Dynamic node, Assoc nodeClassification )
		
		Assoc res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		String errorMessage
		
		if(!IsDefined(node))
			return $KPOMARKETING.ERR(Str.Format([KPOMARKETING.ArgIsUndefined], "node" ))
		end
		
		if (Type(node) == IntegerType)
			node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, node)
			if IsError(node)
				return .ERR('Could not get Initiated Item Node')
			end	
		end
		
		res = $KPOMARKETING.NodeUtils.HasMarketingClassification(prgCtx, nodeClassification)
		if(!res.ok)
			return res
		end
		
		res = $KPOMARKETING.NodeUtils.GetCategoryAttributes(node)
		if(!res.ok)	
			errorMessage = Str.Format("Can't get attrValues from initiationItem (id = %1)", node.pId)
			.LOG(errorMessage)
			return .ERR(errorMessage)
		end	
		Assoc attValues = res.value
		
		$LLIAPI.MemcachedUtil.AddValue( prgCtx, $KPOMARKETING.CacheNamespaceName,
										._GetInitiationItemAttrValues_CacheKey(draftProcessId),
										attValues, 60)
		return .OK()
	end
	
	function void CopyCachedAttrsToWfForm( Dynamic draftProcessId, List forms)
		
		Object  prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic	form, attrSchema, newValue
		Assoc   res, attValues
		String  name, attrValuesCachKey = ._GetInitiationItemAttrValues_CacheKey(draftProcessId)
		Integer i, j
		
		//try get attrValues
		res = $LLIAPI.MemcachedUtil.GetValue(prgCtx, $KPOMARKETING.CacheNamespaceName, attrValuesCachKey)
		if( !res.ok || !IsDefined(res.value))
			return
		end
		attValues = res.value
		
		if !IsDefined(forms) || Length(forms) == 0
			$LLIAPI.MemcachedUtil.DeleteKey(prgCtx, $KPOMARKETING.CacheNamespaceName, attrValuesCachKey)
		end
		
		form = forms[1]
		
		if !isDefined(form.schema) || !isDefined(form.schema.properties) || Length( form.schema.properties ) == 0
			return
		end
		
		for i = 1 to Length(form.schema.properties)
			attrSchema = form.schema.properties[i]
			if isDefined(attrSchema) && isDefined(attrSchema.properties)
			
				Dynamic childSchema
				for j = 1 to Length(attrSchema.properties)
					
					childSchema = attrSchema.properties[j]
					name = Str.Format( "%1.%2", attrSchema.Title, childSchema.Title)
					newValue = attValues.(name)
					if(IsDefined(newValue))
						(form.data[i])[j] = newValue
					end	
					newValue = undefined
				
				end
			else
				name = attrSchema.Title
				newValue = attValues.(name)
				if(IsDefined(newValue))
					form.data[i] = newValue
				end
				newValue = undefined
			end
		end
		
		$LLIAPI.MemcachedUtil.DeleteKey(prgCtx, $KPOMARKETING.CacheNamespaceName, attrValuesCachKey)
	end
	
	function void RecreateDraftCache( Dynamic oldDraftProcessId, Dynamic newDraftProcessId )
		
		Object  prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc   res, attValues
		String  oldCachKey = ._GetInitiationItemAttrValues_CacheKey(oldDraftProcessId)
		String  newCachKey = ._GetInitiationItemAttrValues_CacheKey(newDraftProcessId)
		
		//try get attrValues
		res = $LLIAPI.MemcachedUtil.GetValue(prgCtx, $KPOMARKETING.CacheNamespaceName, oldCachKey)
		if( !res.ok || !IsDefined(res.value))
			return
		end
		attValues = res.value
		
		if(IsDefined(attValues))
			$LLIAPI.MemcachedUtil.AddValue( prgCtx, $KPOMARKETING.CacheNamespaceName, newCachKey, attValues, 60)
		end
		
	end
	
	function void _TestSetInitiatedWorkflows()
	
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .SetInitiatedWorkflows(prgCtx, 7480005, 7480005, 3)
		
		if(!res.ok)
			echo('Complete SetInitiatedWorkflows fail.')
		end
		
		echo('Complete SetInitiatedWorkflows successfully.')
	end
	
	function void _TestWorkCustomDataUpdate()
		
		Integer		workID = 8963140
		Integer		pdfID = 1
		String		pdfName = '1.pdf'
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object		wapiCtx = prgCtx.WSession()
		WAPIWORK	tmpWork = wapiCtx.AllocWork()
		//Dynamic		data = wapiCtx.LoadWorkStatus( workID, workID )
		Dynamic		taskInfo = wapiCtx.LoadTaskStatus( workID, workID, 1 )
		Assoc		subWorkCustomData, workCustomData
		Dynamic		status
		
		subWorkCustomData = taskInfo[1].SubWork_CustomData
		workCustomData = taskInfo[1].Work_CustomData

		if !( isFeature(subWorkCustomData, "wfinitiation") )
			subWorkCustomData.wfinitiation = Assoc.CreateAssoc()
		end
		
		if !( isFeature(workCustomData, "wfinitiation") )
			workCustomData.wfinitiation = Assoc.CreateAssoc()
		end
		
		subWorkCustomData.wfinitiation.pdfID = pdfID
		subWorkCustomData.wfinitiation.pdfName = pdfName
		
		workCustomData.wfinitiation.pdfID = pdfID
		workCustomData.wfinitiation.pdfName = pdfName
		
		status = WAPI.UpdateSubWorkAttribute( \
											tmpWork, \
											workID, \
											workID, \
											WAPI.SUBWORK_CUSTOMDATA, \
											subWorkCustomData )
											
		if !isError(status)
			echo('subwork +')
		else
			echo('subwork -')
		end
											
		status = WAPI.UpdateWorkAttribute( \
											tmpWork, \
											workID, \
											WAPI.WORK_CUSTOMDATA, \
											workCustomData )
											
		if !isError(status)
			echo('work +')
		else
			echo('work -')
		end
		
		WAPI.FreeWork( tmpWork )

	end
	
	function void _TestTableUpdate()
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object		dbConnect = prgCtx.fDbConnect
		
		Dynamic		status = CAPI.Exec(
						dbConnect.fConnection,
						"Update CDTS_Integration Set IsDone=1 where CDTS_Id = 220" )
		echo(status)
	end
end
