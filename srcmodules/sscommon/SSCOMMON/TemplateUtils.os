package SSCOMMON

public object TemplateUtils inherits SSCOMMON::SSCommonRoot

	function Assoc	generateTemplateDoc( Object prgCtx, Dynamic docNode, createInfo, context )
	
		Dynamic		actNode, bwNode, docAttrData, actAttrData, bwAttrData, allCatData, docVer, docAttrData2, parentBWNode, parentBWAttrData, item
		Object		docLLNode, actLLNode, bwLLNode, parentBWLLNode
		Boolean		ok = true, useCustom, withVersions = false
		String		errMsg, modPrefix, xmlfileName
		Assoc		fRet, ret, categoryRules, categoryRule, category, res
		Bytes		data
		List		vers
		
		if ( IsNotError( docNode ) && IsDefined( docNode ) ) //Get parent node, get document version
			
			actNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, docNode.pParentID )
			
			if ( IsError( actNode ) || IsUndefined( actNode ) )
				
				errMsg = 'Cannot get activity folder'
				ok = false
			else
				
				actLLNode = $LLIAPI.LLNodeSubsystem.GetItem( actNode.pSubType )
			end
			
			docLLNode = $LLIAPI.LLNodeSubsystem.GetItem( docNode.pSubType )
			
			vers = DAPI.ListVersions( docNode )
			
			if IsNotError( vers ) && Length( vers ) > 0
				
				withVersions = true	
				
				docVer = DAPI.GetVersion( docNode, DAPI.VERSION_GET_CURRENT )
				
				if IsError( docVer )
					
					ok = false
					errMsg = 'Cannot get node version'
				end	
			end
		end
		
		if ( ok ) //Get BW node
			
			bwNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, docNode.pVolumeID )
			
			if ( IsError( bwNode ) || IsUndefined( bwNode ) )
				
				errMsg = 'Cannot get contract'
				ok = false
			else
				
				bwLLNode = $LLIAPI.LLNodeSubsystem.GetItem( bwNode.pSubType )
			end
		end
		
		if ( ok ) //Get attributes data from documents
			
			docAttrData = docLLNode.NodeCategoriesGet( docNode )
			docAttrData2 = docLLNode.NodeCategoriesGet( docNode )
			
			if ( docAttrData.ok == true )
				
			else
				
				errMsg = docAttrData.errMsg
				ok = false
			end
		end
		
		if ( ok ) //Get attributes data from parent
			
			if ( actNode.pSubType == 136 )
				
				actAttrData = actLLNode.NodeCategoriesGet( actNode )
				
				if ( actAttrData.ok == true )
				else
					
					errMsg = actAttrData.errMsg
					ok = false
				end
			end
		end
		
		if ( ok ) //Get attributes data from BW
			
			bwAttrData = bwLLNode.NodeCategoriesGet( bwNode )
			
			if ( bwAttrData.ok == true )
				
			else
			
				errMsg = bwAttrData.errMsg
				ok = false
			end
		end
		
		if ( ok ) //Merge categroies from activity
			
			allCatData = docAttrData.AttrData
			
			if isDefined( actAttrData )
			
				ret = allCatData.Merge( actAttrData.AttrData )
				
				ok = ret.ok
				errMsg = ret.errMsg
			end
		end
		
		if ( ok ) //Merge categroies from BW
			
			ret =  allCatData.Merge( bwAttrData.AttrData )
			
			ok = ret.ok
			errMsg = ret.errMsg
		end
		
		// get related parent BW attributes
		if ( ok )
			//res = $otsapwksp.WorkspaceStructureInfo.ListParentNodes( prgCtx, bwNode.pID, {} )
			res = $otsapwksp.Utils.ListRelationships( prgCtx, bwNode.pID, {}, true, false )
			if ( res.ok )  &&  Length( res.Contents ) > 0
				for item in res.Contents
					parentBWNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, item.DataID ) 
					if IsNotError( parentBWNode ) && IsDefined( parentBWNode ) && .isDocumentCOC ( prgCtx, parentBWNode )
						parentBWLLNode = $LLIAPI.LLNodeSubsystem.GetItem( parentBWNode.pSubType )
						if IsNotError( parentBWLLNode )
							parentBWAttrData = parentBWLLNode.NodeCategoriesGet( parentBWNode )
							
							if ( parentBWAttrData.ok == true )
								// castomize parentBW attribute
								parentBWAttrData.AttrData = .CustomizeCategory(parentBWAttrData.AttrData,'_BW')
								
								ret =  allCatData.Merge( parentBWAttrData.AttrData )
								ok = ret.ok
								errMsg = ret.errMsg	
								break // no any processing
							else
								errMsg = parentBWAttrData.errMsg
								ok = false
							end
						end
					end
				end
			end 
		end
		
		if ( ok ) //Check if XML settings file exists 
			
			modPrefix = $Kernel.ModuleSubsystem.GetItem( "sscommon" ).PathPrefix()
			xmlfileName = modPrefix + "categories.xml"
			
			if !File.Exists(xmlfileName)
				
				ok = false
				errMsg = 'There is no file of category rules: ' + xmlfileName
			end
		end
		
		if ( ok ) //Parse XML setting file
			
			ret = .ParseXMLFile( prgCtx, xmlfileName)
			
			ok = ret.ok
			errMsg = ret.errMsg
		end
		
		if ( ok ) //Check if we have categories for template
			
			categoryRules = ret.data
			useCustom = false
			
			for categoryRule in categoryRules
				for category in allCatData.fDefinitions
					if (categoryRule.DisplayName == category.DisplayName)
						useCustom = true
					end
				end
			end
		end
		
		if ( ok ) && ( useCustom ) //Add version from template
			
			ret = .CreateDocumentFromTemplate(prgCtx, docNode, allCatData, categoryRules, createInfo) 
			
			if (ret.ok == true)
				
				//tempLoc = ret.location
				data = ret.data
				
				String verMimeType = $WEBDSP.MIMETypePkg.GetFileExtMIMEType( ret.Extension )
				ret = $LLIAPI.NodeUtil.StreamBytesToNode( docNode, data, docNode.pName, verMimeType )
				
				ok = ret.ok
				errMsg = ret.errMsg
			else
				
				ok = false
				errMsg = ret.errMsg
			end
		end
		
		if ( ok ) && ( useCustom ) //Add version attributes and delete first blank version
			
			Assoc addVerInfo
			
			addVerInfo.AttrHandling = true
			addVerInfo.AttrDataObj = docAttrData2.AttrData
			addVerInfo.AttrSourceType = 0
			addVerInfo.AttrCacheID = 0
			addVerInfo.CurrentVerNum = ret.version.pNumber
			addVerInfo.version = ret.version
			addVerInfo.dapiCtx = createInfo.dapiCtx
			
			ret = docLLNode.NodeAddVersionAttributes( docNode, addVerInfo, context )
			
			if ( withVersions == true )
			
				DAPI.DeleteVersion( docVer )
			end
			
			ok = ret.ok
			errMsg = ret.errMsg
		end
		
		fRet.ok = ok
		fRet.errMsg = errMsg
		
		return fRet
	end
	
	function Assoc	generateTemplateDocPME( Object prgCtx, Dynamic docNode, createInfo, context )
	
		Dynamic		docAttrData, allCatData, docVer
		Object		docLLNode
		Boolean		ok = true, useCustom, withVersions = false
		String		errMsg, modPrefix, xmlfileName
		Assoc		fRet, ret, categoryRules, categoryRule, category
		Bytes		data
		List		vers
		
		if ( IsNotError( docNode ) && IsDefined( docNode ) ) //Get document version, llnode
			
			docLLNode = $LLIAPI.LLNodeSubsystem.GetItem( docNode.pSubType )	
			
			vers = DAPI.ListVersions( docNode )
			
			if IsNotError( vers ) && Length( vers ) > 0
				
				withVersions = true
				
				docVer = DAPI.GetVersion( docNode, DAPI.VERSION_GET_CURRENT )
				
				if IsError( docVer )
					
					ok = false
					errMsg = 'Cannot get node version'
				end	
			end
		end
		
		if ( ok ) //Get node categories
			
			docAttrData = docLLNode.NodeCategoriesGet( docNode )
			
			if ( docAttrData.ok == true )
			else
				
				errMsg = docAttrData.errMsg
				ok = false
			end
		end
		
		if ( ok )
			
			allCatData = docAttrData.AttrData
		end
		
		
		if( length( assoc.keys( allCatData.fData ) ) == 0 )
			allCatData.fDefinitions = createInfo.fDefinitions
			allCatData.fData = createInfo.fData
		end
		
		if ( ok ) //Check if XML settings file exists 
			
			modPrefix = $Kernel.ModuleSubsystem.GetItem( "sscommon" ).PathPrefix()
			xmlfileName = modPrefix + "categories.xml"
			
			if !File.Exists(xmlfileName)
				
				ok = false
				errMsg = 'There is no file of category rules: ' + xmlfileName
			end
		end
		
		if ( ok ) //Check if we have categories for template
			
			ret = .ParseXMLFile( prgCtx, xmlfileName)
			
			ok = ret.ok
			errMsg = ret.errMsg
		end
		
		if ( ok ) //Check if we have categories for template
			
			categoryRules = ret.data
			useCustom = false
			
			for categoryRule in categoryRules
				for category in allCatData.fDefinitions
					if (categoryRule.DisplayName == category.DisplayName)
						useCustom = true
					end
				end
			end
		end
		
		if ( ok ) && ( useCustom ) //Add version from template
			
			ret = .CreateDocumentFromTemplate(prgCtx, docNode, allCatData, categoryRules, createInfo) 
			
			if (ret.ok == true)
				
				if( !isDefined( ret.Extension ) )
					return assoc{ "ok": false, "errMsg": "Error. Incorrect server response. May be application (WordTemplateManager unavailable or removed.)"}
				end
				//tempLoc = ret.location
				data = ret.data
				
				if( isUndefined( data ) )
					return assoc{ "ok": false, "errMsg": "Error. Undefined data from CreateDocumentFromTemplate." }
				end
				
				String verMimeType = $WEBDSP.MIMETypePkg.GetFileExtMIMEType( ret.Extension )
				String verFileExt = $WEBDSP.MIMETypePkg.GetMIMETypeFileExt( verMimeType )
				String verName = docNode.pName + "." + verFileExt
				
				ret = $LLIAPI.NodeUtil.StreamBytesToNode( docNode, data, verName, verMimeType )
				
				ok = ret.ok
				errMsg = ret.errMsg
				
				if ( ret.ok && isDefined( ret.version ) )
					
					ret.version.pFileType = verFileExt
					DAPI.UpdateVersion( ret.version )
				end
			else
				
				ok = false
				errMsg = ret.errMsg
			end
		end
		
		if ( ok ) && ( useCustom ) //Add version attributes and delete first blank version
			
			Assoc addVerInfo
			
			addVerInfo.AttrHandling = true
			addVerInfo.AttrDataObj = docAttrData.AttrData
			addVerInfo.AttrSourceType = 0
			addVerInfo.AttrCacheID = 0
			addVerInfo.CurrentVerNum = ret.version.pNumber
			addVerInfo.version = ret.version
			addVerInfo.dapiCtx = createInfo.dapiCtx
			
			ret = docLLNode.NodeAddVersionAttributes( docNode, addVerInfo, context )
			
			if ( withVersions == true )
				
				DAPI.DeleteVersion( docVer )
			end
			
			if( ret.ok )
				Dynamic changeMValues = $kpodictionaries.Utils.copyVersionMAttrValues( prgCtx, docAttrData, 1, 2 )
				ok = changeMValues.ok
				errMsg = changeMValues.errMsg
			else
				ok = ret.ok
				errMsg = ret.errMsg
			end	
		end
		
		fRet.ok = ok
		fRet.errMsg = errMsg
		
		return fRet
	end

	public function Assoc ParseXMLFile( Object prgCtx, String xmlFileName )
		
		Assoc result
		result.ok = true
		result.errMsg = ""
		
		Assoc data = .ReadXML(  xmlFileName )
		
		if IsUndefined( data ) || (Type(data) != Assoc.AssocType) || Length(data) == 0
			result.ok = false
			result.errMsg = "  ERROR: Error reading undefined data of xml file " + xmlFileName + ". Files are not imported"
			return result
		end
		
		Dynamic item, keys2
		Assoc tmp
		
		for item in Assoc.Keys( data )
			
			tmp = data.(item)
			
			for keys2 in  Assoc.Keys( tmp )
				
				if keys2 == 'Attributes'
					
					tmp.Attributes = Str.StringToValue( tmp.Attributes )
				end 
			end
		end
		
		result.data = data
		
		return result
	end
	
	public function Assoc ReadXML( String fileName )
		
		Assoc xmlData
		
		SAXParser 	parser = SAXParser.New()
		
		Object sax = $Xml.Import.New()
		parser.SetCharactersHandler( sax, sax.Characters )
		parser.SetEndDocumentHandler( sax, sax.EndDocument )
		parser.SetEndElementHandler( sax, sax.EndElement )
		parser.SetIgnorableWhitespaceHandler( sax, sax.IgnorableWhitespace )
		parser.SetProcessingInstructionHandler( sax, sax.ProcessingInstruction )
		parser.SetResetDocumentHandler( sax, sax.ResetDocument )
		parser.SetStartDocumentHandler( sax, sax.StartDocument )
		parser.SetStartElementHandler( sax, sax.StartElement )
		
		// setup customizations
		parser.SetDoValidation( false )
		parser.SetDoNamespaces( false )
		parser.SetExitOnFirstFatalError( false )
		parser.Parse( fileName )
		
		Dynamic root = sax.fNodeStack.Top()
		
		Assoc  tempData
		
		tempData = .XMLToAssoc( root, tempData, 1 )
		
		xmlData = tempData
		
		return xmlData
	end
	
	public function Dynamic XMLToAssoc( Object genericNode, Dynamic metaData, Integer i )
		
		Assoc	childDefinition, nodeDefinition
		
		Dynamic	childMetaData
		
		List	children
		Object	child
		
		if ( IsDefined( genericNode ) )
			
			nodeDefinition = .DetermineNode( genericNode )
			
			if ( nodeDefinition.fSimpleType )
				
				.AddValueToMetaData( metaData, nodeDefinition)
				
			else
				
				if nodeDefinition.TypeStr == "DocName"
					
					nodeDefinition.TypeStr = "String"
					nodeDefinition.Name = "DocName"
					.AddValueToMetaData( metaData, nodeDefinition)
					
					nodeDefinition.TypeStr = "String"
					nodeDefinition.Value = nodeDefinition.ValueStr
					nodeDefinition.Name = "DocType"	 
					.AddValueToMetaData( metaData, nodeDefinition)
					
					nodeDefinition.TypeStr = "Assoc"
				
				end
				
				children = genericNode.GetChildren( )
				
				if ( IsDefined( children ) )
					
					for child in children
						
						childDefinition = .DetermineNode( child )
						childMetaData = .CreateMetaData( childDefinition.TypeStr )
						
						if ( childDefinition.TypeStr == 'String' )
							
							MetaData.(childDefinition.Name) = childDefinition.ValueStr
						else	
							
							childMetaData = XMLToAssoc( child, childMetaData, i )
							metaData = .AddDataToMetaData( metaData, childMetaData, childDefinition.Name, i)
							i += 1
						end
					end
				end
			end
		end
		
		return metaData
	end
	
	public function Assoc DetermineNode( Object node )
		
		Assoc nodeParam
		Assoc nodeAttr
		
		nodeParam.Name			= node.fName
		nodeParam.TypeStr		= ""
		nodeParam.ValueStr		= ""
		nodeParam.Value			= Undefined
		nodeParam.fSimpleType	= false
		
		nodeAttr = node.GetAttributesValues()
		
		String tmpValue = ""
		
		if Type(node.fValue) == StringType && Str.Trim(node.fValue)
			tmpValue = Str.Trim(node.fValue)
		end	
		
		if IsDefined(nodeAttr) && length(nodeAttr)>0
			if IsFeature(nodeAttr, 'type')
				nodeParam.TypeStr = "DocName"
				nodeParam.Value = nodeAttr.name
				nodeParam.ValueStr = nodeAttr.type
			end
			if IsFeature(nodeAttr, 'actual')
				nodeParam.ValueStr = nodeAttr.actual
			end
		elseif tmpValue <> ""
			nodeParam.TypeStr = 'String'
			nodeParam.ValueStr = tmpValue
			nodeParam.Value = tmpValue
			nodeParam.fSimpleType	= true
		else
			nodeParam.TypeStr = "Assoc"	
		end
		
		return nodeParam
	end
	
	public function void AddValueToMetaData( Dynamic MetaData, Assoc ValueData )
		
		Switch Type(MetaData)
			case RecArray.RecordType
				
				List fieldNames = RecArray.FieldNames(MetaData)
				fieldNames = {@fieldNames, ValueData.Name}
				RecArray newMetaData = RecArray.Create( fieldNames )
				RecArray.InsertRecordAt( newMetaData, MetaData, 1 )
				MetaData = Str.StringToValue( Str.ValueToString( newMetaData[1] ) )
				MetaData.(ValueData.Name) = ValueData.Value
				
			end
			case Assoc.AssocType
				MetaData.(ValueData.Name) = ValueData.Value
			end
			case StringType
				MetaData.(ValueData.Name) = ValueData.Value
			end
		end	
	end
	
	public function Dynamic AddDataToMetaData( Dynamic MetaData, Dynamic Data, String newName, Integer i = 0 )
		
		Switch Type(MetaData)
			case RecArray.RecArrayType
				if RecArray.FieldNames(MetaData) == RecArray.FieldNames(Data)
					RecArray.InsertRecordAt( MetaData, Data, Length(MetaData)+1 )
					return MetaData
				else
					RecArray newMetaData = RecArray.Create( RecArray.FieldNames(Data) )
					RecArray.InsertRecordAt( newMetaData, Data, 1 )
					return newMetaData
				end
			end
			case Assoc.AssocType
				if Assoc.IsKey(MetaData, newName)
					newName = newName + Str.ValueToString(i)
				end
				
				MetaData.(newName) = Data
				return MetaData
			end
			case RecArray.RecordType
				
				List fieldNames = RecArray.FieldNames(MetaData)
				fieldNames = {@fieldNames, newName}
				RecArray newMetaData = RecArray.Create( fieldNames )
				RecArray.InsertRecordAt( newMetaData, MetaData, 1 )
				MetaData = Str.StringToValue( Str.ValueToString( newMetaData[1] ) )
				MetaData.(newName) = Data.(newName)
				return MetaData
			end
		end	
		return undefined
	end
	
	public function Dynamic CreateMetaData ( String nodeType)
		
		switch (nodeType)
			case "Record"
				return RecArray.CreateRecord()
			end
			case "RecArray"
				return RecArray.Create()
			end
			case "Assoc"
				return Assoc.CreateAssoc()
			end
			case "String"
				return ""
			end
			default
				return Assoc.CreateAssoc()
			end
		end
		
		return Undefined
	end
	
	public function Assoc ParseSystemAttrs(Dynamic docNode, Assoc createInfo, Assoc categoryRule)
		
		Assoc retVal
		String attrRule
		Object prgCtx = createInfo.dapiCtx.fPrgCtx
		
		for attrRule in categoryRule.Attributes
			if(attrRule[ : 7 ] == "System:")
				if (attrRule == "System:Created")
					Date createDate
					createDate = docNode.pCreateDate
					retVal.Created = createDate
				elseif (attrRule == "System:Created By")
					Integer userId
					userId = prgCtx.fUSession.fUserId
					retVal.CreatedBy = userId
				elseif (attrRule[ : 18 ] == "System:Description")
					String description_ru_RU = createInfo.comments.ru_RU
					String description_en = createInfo.comments.en
					String description = ""
					if(attrRule[ -2 : -1 ] == "en")
						description = description_en
						if((description == Undefined || Length(description) == 0) && !(description_ru_RU == Undefined || Length(description_ru_RU) == 0))
							description = description_ru_RU
						end	
						retval.("Description.en") = description
					elseif(attrRule[ -5 : -1 ] == "ru_RU")
						description = description_ru_RU
						if((description == Undefined || Length(description) == 0) && !(description_en == Undefined || Length(description_en) == 0))
							description = description_en
						end
						retval.("Description.ru_RU") = description
					end
				elseif (attrRule == "System:Node name") /* add 21.05.2018 */
					String nodeName
					nodeName = docNode.pName
					retVal.NodeName = nodeName
				end
			end
		end
		
		return retVal
	end
	
	public function Assoc CreateDocumentFromTemplate(
		Object prgCtx, Dynamic docNode, Dynamic allCatData, 
		Dynamic categoryRules, Dynamic createInfo )
		
		if( length( assoc.keys( allCatData.fData ) ) == 0 )
			allCatData.fDefinitions = createInfo.fDefinitions
			allCatData.fData = createInfo.fData
		end
		
		String		_guid
		Assoc		rtnVal, fRet
		Assoc		categoryRule
		Assoc		parsedCategories
		CAPICONNECT	LLConnect = prgCtx.fDBConnect.fConnection
		Dynamic		response, JSONResult
		
		.DeletePreviousTempFiles(prgCtx)
		
		for categoryRule in categoryRules
			Integer i
			for (i = 1; i <= length(allCatData.fDefinitions); i+=1)
				if (categoryRule.DisplayName == allCatData.fDefinitions[i].DisplayName)
					Assoc parseResult = .ParseCategory(allCatData.fDefinitions[i], allCatData.fData[i], categoryRule)
					Assoc parseResultSystemAttrs = .ParseSystemAttrs(docNode, createInfo, categoryRule)
					parsedCategories = Assoc.Merge(parsedCategories, parseResult)
					parsedCategories = Assoc.Merge(parsedCategories, parseResultSystemAttrs)
				end
			end	
		end
		
		String serverName
		fRet = .GetServerName(prgCtx)
		
		if ( fRet.ok == false )
			
			rtnVal.ok = false
			rtnVal.errMsg = fRet.errMsg
			return rtnVal
		else
			
			serverName = fRet.serverName
		end
		
		/*String url = "/api/values/document?attrs=" + Web.EncodeForURL($WEBLL.JSONUtils.ToJSON(parsedCategories))
		
		response = $KPOINTEGRATIONS.WebUtils.Request(fRet.protocol, serverName, Undefined, url, 'GET')
		
		if !response.ok
			rtnVal = assoc{"ok":false, "errMsg":response.errMsg}
			return rtnVal
		end
		
		if response.data.code != 200
			rtnVal = assoc{"ok":false, "errMsg":Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)}
			return rtnVal
		end*/
		
		String url = "/api/values/document"
		
		Assoc textFields
		textFields.attributes = Web.EncodeForURL($WEBLL.JSONUtils.ToJSON(parsedCategories))
		
		response = $KPOINTEGRATIONS.WebUtils.Request(fRet.protocol, serverName, Undefined, url, "POST", assoc{}, textFields, assoc{})
		
		if !response.ok
			rtnVal = assoc{"ok":false, "errMsg":response.errMsg}
			return rtnVal
		end
		
		//if response.data.code != 200
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			rtnVal = assoc{"ok":false, "errMsg":Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)}
			return rtnVal
		end
		
		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			rtnVal.ok = false
			rtnVal.errMsg = JSONResult.ErrorMessage
			return rtnVal
		end
		
		_guid = JSONResult.Result
		
		if (_guid != 'XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX')
			String sqlTemplate = "select t.Data, t.Extension from SAPDM_DOC_TEMP_AUX t where t.Guid = CONVERT(uniqueidentifier,'" + _guid + "')"
			
			Dynamic result = CAPI.Exec(LLConnect, sqlTemplate)
			
			Bytes data
			String ext
			
			if (IsNotError(result) && Length(result) == 1)
				data = result[1].Data
				ext = result[1].Extension
			end
			
			rtnVal.ok = true
			rtnVal.data = data
			rtnVal.Extension = ext
			
			/*String tempLocation = .GetTempFileLocation(guid)
			
			Boolean fileCreated = File.Create(tempLocation)
			
			if (fileCreated)
				File newFile = File.Open(tempLocation, File.WriteBinMode)
				File.WriteBytes(newFile, data)
				File.Close(newFile)
				
				sqlTemplate = "update SAPDM_DOC_TEMP_AUX set Processed = 1 where Guid = CONVERT(uniqueidentifier, '" + guid + "')"
				result = CAPI.Exec(LLConnect, sqlTemplate)
				
				rtnVal.ok = true
				rtnVal.location = tempLocation
			end*/
		else
			rtnVal.ok = false
			rtnVal.errMsg = 'There was a problem generating a document. Please contact your Administrator.'
			rtnVal.apiError = undefined
			
			return rtnVal
		end
		
		return rtnVal
	end
	
	public function Assoc ParseCategory( Assoc categoryDefinition, Assoc categoryData, Assoc categoryRule )
		
		Assoc retVal, attrValue, attrDef
		String attrRule
		
		for attrValue in categoryData.Values[1]
			if (length(attrValue.Values) == 1 && attrValue.Values[1] != undefined)
				for attrDef in categoryDefinition.Children
					if (attrDef.ID == attrValue.ID)
						for attrRule in categoryRule.Attributes
							if (attrRule == attrDef.DisplayName)
								retVal.(attrDef.DisplayName) = attrValue.Values[1]
							end
						end
					end
				end
			end
		end
		
		return retVal
	end
	
	public function Dynamic CustomizeCategory(Dynamic allCatData, String prefix = '_NEW')
		Integer i
		Assoc   retVal
		Assoc   newCatDef, newCatData, attrValue, attrDef
		List	attrGroup, newGroup
		
		for attrGroup in Assoc.Keys( allCatData.fData )
			
			newGroup = attrGroup
			newGroup[1] *= 100
			
			newCatData.(newGroup) = allCatData.fData.(attrGroup)
			newCatDef.(newGroup) = allCatData.fDefinitions.(attrGroup)
			
			newCatDef.(newGroup).DisplayName += prefix
			
			for attrDef in newCatDef.(newGroup).Children
				if (attrDef.ID == attrValue.ID)
					retVal.(attrDef.DisplayName) = attrValue.Values[1]
				end
			end
			
			for (i = 1; i <= length(newCatDef.(newGroup).Children); i+=1)
				newCatDef.(newGroup).Children[i].DisplayName +=  prefix
			end
		end
		
		allCatData.fData = newCatData
		allCatData.fDefinitions = newCatDef
		
		return allCatData
	end
	
	public function DeletePreviousTempFiles( Object prgCtx )
		
		CAPICONNECT	LLConnect = prgCtx.fDBConnect.fConnection
		String sqlTemplate = "select t.Guid from SAPDM_DOC_TEMP_AUX t where t.Processed = 1"
		
		Dynamic result = CAPI.Exec(LLConnect, sqlTemplate)
		
		if (IsNotError(result))
			Integer i
			for ( i = 1; i <= length(result); i += 1 )
				String _guid = Str.Strip(Str.ValueToString(result[i][1]), "@[]")
				Boolean fileDeleted = File.Delete(.GetTempFileLocation(_guid))
				if (fileDeleted)
					String _sqlTemplate = "delete from SAPDM_DOC_TEMP_AUX where Guid = CONVERT(uniqueidentifier, '" + _guid + "')"
					result = CAPI.Exec(LLConnect, _sqlTemplate)
				end
			end
		end
	end
	
	public function String GetTempFileLocation( String _guid )
		
		//String tempFolder = $Kernel.FileUtils.GetTempDir() //depricated
		String tempFolder = $Kernel.FileUtils.GetTempDirWithName( 'sscommon' )
		String tempDoc = _guid + ".docx"
		String tempLocation = tempFolder + tempDoc
		
		return tempLocation	
	end
	
	public function Assoc GetServerName(Object prgCtx)
		
		Assoc ret
		CAPICONNECT	LLConnect = prgCtx.fDBConnect.fConnection
		String serverName, protocol
		String sqlTemplate = "select ss.VALUE from SAPDM_SETTINGS ss where ss.[KEY] = (select sp.SYSTEM_ID from SAPDM_PARAMETERS sp where sp.PARAMNAME = 'WordTemplateManagerUrl')"
		Dynamic result = CAPI.Exec(LLConnect, sqlTemplate)
		
		if IsNotError( result ) && ( Length( result ) > 0 )
			
			serverName = result[1].Value
			if (Str.Locate(serverName, "https://") != undefined)
				serverName = Str.Replace(serverName, "https://", "")
				protocol = 'https'
			end
			if (Str.Locate(serverName, "http://") != undefined)
				serverName = Str.Replace(serverName, "http://", "")
				protocol = 'http'
			end
			if (Str.Locate(serverName, "/") != undefined)
				serverName = Str.Replace(serverName, "/", "")
			end
			
			ret.ok = true
			ret.errMsg = ''
			ret.protocol = protocol
			ret.serverName = serverName
		else
			
			ret.ok = false
			ret.errMsg = 'Cannot get SAPDM settings for server URL'
		end
		
		return ret
	end
	
	public function Assoc GetServerApp(Object prgCtx)
		
		Assoc ret
		CAPICONNECT	LLConnect = prgCtx.fDBConnect.fConnection
		String serverApp
		String sqlTemplate = "select ss.VALUE from SAPDM_SETTINGS ss where ss.[KEY] = (select sp.SYSTEM_ID from SAPDM_PARAMETERS sp where sp.PARAMNAME = 'WordTemplateManagerApp')"
		Dynamic result = CAPI.Exec(LLConnect, sqlTemplate)
		
		if IsNotError( result ) && ( Length( result ) > 0 )
			
			serverApp = result[1].Value
			
			ret.ok = true
			ret.errMsg = ''
			ret.serverApp = serverApp
		else
			
			ret.ok = false
			ret.errMsg = 'Cannot get SAPDM settings for server URL'
		end
		
		return ret
	end
	
	public function Boolean isDocumentCOC ( Object prgCtx, Dynamic docNode )
		
		Dynamic	cRet, cl, clssif
		
		if IsNotError( docNode ) && IsDefined( docNode )
			if ( docNode.pSubType <> 848 )
				return false
			else
				cRet = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
				if IsNotError( cRet ) && IsDefined( cRet )
					if IsFeature( cRet, 'classCOC' ) && IsDefined( cRet.classCOC )
						clssif = $Doctemplates.Util.GetClassifications( prgCtx, docNode, true )
						if ( clssif.ok )
							for cl in clssif.data
								if ( cl.pID == cRet.classCOC )
									return true
								end
							end
						end
					end
				end
			end
		end
		return false
	end
	
end
