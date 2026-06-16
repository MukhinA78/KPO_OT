package KPOHR::NodeCallbacks::Workspaces

public object ChangeClassificationsPemisions inherits KPOHR::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144,848} // Document, Workspace
	
	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		//if dapiCtx.fSession.Login.UserID == 1000
		//	return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		//end
		
		if Math.Abs(node.pVolumeID) == Math.Abs($Doctemplates.fDocTemplateVolID)
			return assoc{ "ok":true, "errMsg":"" } //we check if this node is template
		end
		
		//Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object prgCtx = dapiCtx.fPrgCtx
		Dynamic res
		List	newAsignClassifications, deletedOldAsignClassifications
		//first of all, check if the category exists
		res = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx ) 
			
		if IsUndefined( res ) or IsError( res )
			return assoc{ "ok":false, "errMsg":"Cannot read settings 'kpohr > Employee register settings'"}
		end
		
		Assoc	settings = Assoc.Copy(res)
		Integer	categoryID 	= settings.categoryID
		deletedOldAsignClassifications = settings.allMappingClassifications
		
		Dynamic attrData = IsFeature(updateInfo, "attrData") ? updateInfo.attrData : updateInfo.attrDataObj
		
		Boolean catExists = $KPOHR.Utils.isExistEmployeeCategory( prgCtx, attrData.fData, categoryID )
		
		if (!catExists)
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		//do logic
		
		Dynamic row, documentType = Undefined
		//dynamic result = $LLIAPI.CacheUtil.Load( prgCtx, parm.request.nodeSizeCheckID )
		if Length(updateInfo.valueChanges) > 0
			
			//find classification attribute
			for row in updateInfo.valueChanges
				if row.AttrID == settings.AttrClassificationID
					if row.Old != row.New
						documentType = row.New
					end
					break
				end
			end
		end
		if( !isDefined( documentType ) )
			//this case if we update category by program
			Assoc categoryValues = $SSCOMMON.Utils.GetAttrValues( attrData, settings.categoryID )
			documentType = categoryValues.( settings.AttrClassificationID )[1]
		end
		
		if( Length( deletedOldAsignClassifications ) > 0 )
			res = $Classification.ClassificationUtils.RemoveClassifications(prgCtx,	node.pID, FALSE, deletedOldAsignClassifications, {199, 196})
		end 
		
		if ( !res.ok )
			return assoc{ "ok":false, "errMsg":res.errMsg }
		end	
		
		newAsignClassifications = $KPOHR.Utils.getAsignClassifications( documentType, settings, node )
			
		//add new classification
		res = $Classification.ClassificationUtils.ApplyClassifications( prgCtx, node.pID, newAsignClassifications, {199, 196} )
		
		if ( !res.ok )
			return assoc{ "ok":false, "errMsg":res.errMsg }
		end	
	
		res = $KPOHR.Utils.ChangeEmployeePermissions( prgCtx, node, attrData, undefined, settings )
		if !res.ok
			return assoc{ "ok":false, "errMsg":res.errMsg }
		end
		
		$KPOHR.Utils.doRenameEmployee( prgCtx, node, attrData, settings )
		
		return assoc{ "ok":true, "errMsg":"" }
	end
	
	
	override function Assoc CBCreate(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Assoc		createInfo,\
			Dynamic		context )
			
		//if dapiCtx.fSession.Login.UserID == 1000
		//	return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		//end
		
		//Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object prgCtx = dapiCtx.fPrgCtx
		
		Dynamic res
		res = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx )
			
		if IsUndefined( res ) or IsError( res )
			return assoc{ "ok":false, "errMsg":"Cannot read settings 'kpohr > Employee register settings'"}
		end
		
		string nodeName = node.pNAME
		Assoc	settings = Assoc.Copy(res)
		if( node.pSubType == 144 )
			assoc _ch = .CreateCategoryIfEpty(	dapiCtx,	node,	createInfo,	context, settings, nodeName )
			if( _ch.ok )
				createInfo.fData = _ch.fData
				createInfo.fDefinition = _ch.fDefinition
				createInfo.AttrCacheID = 0
				//node = createInfo.node;
			end
			
			.CBCreateFillDocumentMetaData( dapiCtx, node, createInfo, context )
		end
		if Math.Abs(node.pVolumeID) == Math.Abs($Doctemplates.fDocTemplateVolID)
			return assoc{ "ok":true, "errMsg":"" } //we check if this node is template
		end
		//if( !( isFeature( createInfo, 'attrCacheID' ) && createInfo.attrCacheID > 0 ) )
			// is not Wizard
		//	return assoc{ "ok":true, "errMsg":"" }
		//end
		
		List	newAsignClassifications
		
		Integer	categoryID 	= settings.categoryID
		
		if !(IsFeature(createInfo, "request") && IsFeature(createInfo.request, "categoryFrame"))
			return assoc{ "ok":true, "errMsg":"" }
		end
		Boolean catExists = $KPOHR.Utils.isExistEmployeeCategory( prgCtx, createInfo.request.categoryFrame.fData, categoryID )
		
		if (!catExists)
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		//do logic
		
		Dynamic row, documentType = Undefined//settings.DefaultClassifForMapping
		
		if Length(createInfo.valueChanges) > 0
			
			//find classification attribute
			for row in createInfo.valueChanges
				if row.AttrID == settings.AttrClassificationID
					if row.Old != row.New
						documentType = row.New
					end
					break
				end
			end
		end
		if( !isDefined( documentType ) )
			//this case if we update category by program
			Assoc categoryValues = .GetAttrValues( createInfo.fData, createInfo.fDefinitions, settings.categoryID )
			if( isFeature( categoryValues, settings.AttrClassificationID ) )
				documentType = categoryValues.( settings.AttrClassificationID )[1]
			else
				list keys = assoc.keys( createInfo.AttrDataObj.fData )
				documentType = createInfo.AttrDataObj.fData.( keys[ 1 ] ).values[ 1 ].( settings.AttrClassificationID ).Values[ 1 ]
			end
			if( !isDefined( documentType ) )
				documentType = settings.DefaultClassifForMapping
			end
			
		end
		
		//add new classification to cache
		
		newAsignClassifications = $KPOHR.Utils.getAsignClassifications( documentType, settings, node )
		
		integer i
		list classifications
		for( i = 0; i <= length( newAsignClassifications ); i += 1 )
			classifications = list.setAdd( classifications, assoc{"classid" : newAsignClassifications[ i ], "bottomUp" : '' } )
		end
		
		$KPOHR.Utils.putToClassificationCache( prgCtx, classifications, node.pID )
		
		Object	llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
		
		if( isNotError( llNode ) )
			dynamic AttrDataObj 
			if( isFeature( createInfo, 'AttrDataObj' ) && isDefined( createInfo.AttrDataObj ) )
				AttrDataObj = createInfo.AttrDataObj
			else
				Assoc	nodeData = llnode.NodeCategoriesGet( node )
				AttrDataObj = nodeData.attrData
			end
			
			$KPOHR.Utils.doRenameEmployee( prgCtx, node, AttrDataObj, settings )
			
			res = $KPOHR.Utils.ChangeEmployeePermissions( prgCtx, node, AttrDataObj,
						{ DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, newAsignClassifications[1] ) },
						settings )
			if !res.ok
				return assoc{ "ok":false, "errMsg":res.errMsg }
			end
		end
		
		return assoc{ "ok":true, "errMsg":"" }
	end
	
	function assoc CreateCategoryIfEpty(\
			Object		dapiCtx,\
			DAPINODE	node,\
			assoc		createInfo,\
			dynamic		context,
			assoc		settings,
			string		nodeName )
		
		Object prgCtx = dapiCtx.fPrgCtx
		
		// parent
		Dynamic		parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, math.abs( node.pParentID ) )
		Object llparentNode = $LLIApi.LLNodeSubsystem.GetItem( parentNode.pSubType )
		Object llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		dynamic nodeParentData = llparentNode.NodeCategoriesGet( parentNode )
		dynamic nodeData = llparentNode.NodeCategoriesGet( node )
		
		if !(isFeature(nodeParentData, "AttrData") && isFeature(nodeParentData.AttrData, "fData"))
			return assoc{ "ok":false, "errMsg":"" }
		end
		
		Boolean catExists = $KPOHR.Utils.isExistEmployeeCategory( prgCtx, nodeParentData.AttrData.fData, settings.categoryID )
		
		if (!catExists)
			return assoc{ "ok":false, "errMsg":"" }
		end
		if( !nodeParentData.ok || createInfo.fDefinitions != assoc{} )
			return assoc{ "ok":false, "errMsg":"" }
		end
		nodeData.AttrData.fData = nodeParentData.AttrData.fData
		nodeData.AttrData.fDefinitions = nodeParentData.AttrData.fDefinitions
		assoc res = llNode.NodeCategoriesUpdate ( node, nodeData.AttrData )
		if !res.ok
			return res
		end
		
		Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
		assoc _name = assoc{	"fullname" : nodeName,
								"mlNames" : assoc{
										//"en" : "tmpName",
										//"ru_RU" : newName
								},
								"name" : nodeName,
								"nameFormat" : ":name:",
								"ok":true }
		
		Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			Dynamic l
			for l in Assoc.Keys( multilingualName.names )
				_name.mlNames.( l ) = nodeName
			end	
		else
			_name.mlNames.( "en" ) = nodeName
		end
		
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			Assoc newNames
			Dynamic l
			for l in Assoc.Keys( multilingualName.names )
				newNames.( l ) = nodeName
			end
			llNode.NodeRename( node, newNames )
		else
			llNode.NodeRename( node, nodeName )
		end
		
		return assoc{"ok":true,
			"fData":nodeParentData.AttrData.fData,
			"fDefinition":nodeParentData.AttrData.fDefinitions,
			"node": node}
	end
	
	function Assoc GetAttrValues( assoc fData, assoc fDefinitions, Integer categoryID)
		Assoc	retVal = Assoc.CreateAssoc()
		
		Dynamic	catDefList, attrValueToSet
		//Loop over node categories
		for catDefList in Assoc.Keys( fDefinitions )
					
			// Check if category is right category to update
			if ( categoryID in catDefList)
			
				// Loop over category attributes
				for attrValueToSet in fData.( catDefList ).Values[ 1 ]
					retVal.(attrValueToSet.ID) = attrValueToSet.Values
				end
			end
		end
		return retVal
	end
	
	function Assoc CBCreateFillDocumentMetaData(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Assoc		createInfo,\
			Dynamic		context )
		
		if Math.Abs(node.pVolumeID) == Math.Abs($Doctemplates.fDocTemplateVolID)
			return assoc{ "ok":true, "errMsg":"" } //we check if this node is template
		end
		if( isFeature( createInfo, 'attrCacheID' ) && createInfo.attrCacheID > 0 )
			// is Wizard 
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		//Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object prgCtx = dapiCtx.fPrgCtx
		Dynamic erSettings
		
		erSettings = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx )
		
		if IsUndefined( erSettings ) or IsError( erSettings )
			return assoc{ "ok":false, "errMsg":"Cannot read settings 'kpohr > Employee register settings'"}
		end
		
		Dynamic migrSettings = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx ) 
		
		string sqlCheck = "select * from DTreeAncestors a  where a.DataID = %1 and a.AncestorID = %2"
		sqlCheck = Str.Format(sqlCheck, node.pID, migrSettings.data.dstFolder_ID)
		Dynamic dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck, false )
		if( !dbRes.ok )
			return assoc{ "ok":false, "errMsg":"Cannot check is document in Employee folder'"}
		end
		
		if length( dbRes.data ) == 0 
			// not Employee document
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		//do logic
		// parts of name
		string nodeName
		
		if( node.pCOMMENT )
			nodeName = node.pCOMMENT
		else
			nodeName = node.pName
		end
		// parts of name
		
		list nameParts = str.elements( nodeName, '|')
		string documentTypeStr = Str.Trim(( Length( nameParts ) > 1 ) ? nameParts[2] : undefined)
		string officialDocumentNumberStr = Str.Trim(( Length( nameParts ) > 2 ) ? nameParts[3] : undefined)
		string issueDateStr = Str.Trim(( Length( nameParts ) > 3 ) ? str.elements( nameParts[4], '.' )[1] : undefined)
		date issueDate = date.StringToDate( issueDateStr, '%Y-%m-%d')
		if isUndefined(issueDate)
			issueDate = date.StringToDate( issueDateStr, '%d-%m-%Y')
		end
		
		// parent
		Dynamic		parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, math.abs( node.pParentID ) )
		Object llparentNode = $LLIApi.LLNodeSubsystem.GetItem( parentNode.pSubType )
		dynamic nodeParentData = llparentNode.NodeCategoriesGet( parentNode )
		if( !nodeParentData.ok )
			return assoc{ "ok":false, "errMsg":"Cannot get employee parent category" }
		end
		
		Dynamic attrParentData = nodeParentData.AttrData
		
		//node attr data
		Object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		Assoc nodeData = llnode.NodeCategoriesGet( node )
		if( !nodeData.ok || IsError( node ) )
			return assoc{ "ok":false, "errMsg":"Cannot get node category" }
		end
		//copy parent category data to new node
		nodeData.AttrData.fData = Assoc.Copy(attrParentData.fData)
		nodeData.AttrData.fDefinitions = Assoc.Copy(attrParentData.fDefinitions)
		
		Assoc attrData = nodeData.AttrData.fData
		Assoc attrDataDefinitions = nodeData.AttrData.fDefinitions
		
		List catKeys = Assoc.Keys( attrData )
		Dynamic key, child
		boolean changed = false
		
		for key in catKeys
			if( key[ 1 ] != erSettings.categoryID )
				continue
			end
			for child in attrDataDefinitions.( key ).Children
				if( child.ID == erSettings.AttrDocumentTypeID && isDefined( documentTypeStr ) && documentTypeStr != "" )
					// is dictionary attribute
					string sqlStr = str.format( "select [%1] from [%2] where [Attr_Type] = N'%3'",
													child.CurrentPrimaryKey,
													child.DictionaryTableName,
													documentTypeStr )
					assoc sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
					if( sqlRes.ok && length( sqlRes.data ) > 0 ) 
						dynamic __v = sqlRes.data[1].( child.CurrentPrimaryKey )
						//__v = Str.StringToInteger( ( __v ) ? Str.ValueToString( __v ) : "0" )
						integer __v1 = __v
						nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = { __v1 }
					else
						nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = {0} //DEFAULT	Default Document Type
					end
					changed = true
				elseif( child.ID == erSettings.AttrOfficialDocumentNumberID && isDefined( officialDocumentNumberStr ) && officialDocumentNumberStr != "" )
					nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = {officialDocumentNumberStr}
					changed = true
				elseif( child.ID == erSettings.AttrIssueDateID && isDefined( issueDate ) && Type( issueDate ) == DateType )
					nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = {issueDate}
					changed = true
				//else
					//nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = attrParentData.fData.( key ).Values[1].( child.ID ).Values
				end
			end
		end
		if( changed )
			return llnode.NodeCategoriesUpdate ( node, nodeData.AttrData )
		end
		return assoc{ "ok":true, "errMsg":"" }
	end
	
	override function Assoc CBDeletePre(\
		DAPINODE		node,\
		Dynamic			deleteInfo		= UNDEFINED,\
		Dynamic			context			= UNDEFINED )
		
		Assoc   rtnVal
		String  errMsg
		Dynamic apiError
		
		Integer status = DAPI.OK
		Boolean ok = TRUE
		Boolean reallyDelete = TRUE
		
		if IsUndefined( rtnVal.OK )
			
			rtnVal.OK = ok
			rtnVal.ReallyDelete = reallyDelete
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			rtnVal.Status = status
		end
		
		return rtnVal
	end
end