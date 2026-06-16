package KPOINTEGRATIONS::NodeCallbacks::RiskPoynt

public object NodeMove inherits KPOINTEGRATIONS::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {0, 144, 749}	//Document, e-mail
		
	override function Assoc CBCreate(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Assoc		createInfo,\
			Dynamic		context )
		
		Integer riskPoyntCategoryID, riskPointRootFolderID	
		Object 	prgCtx = dapiCtx.fPrgCtx		
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'RiskPoyntSettings' )
		
		// Check RiskPoynt settings
		if( isNotError(settings) && isDefined(settings) && isFeature(settings, "categoryID") && isDefined(settings.categoryID) )
			riskPoyntCategoryID = settings.categoryID
		else
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		if( !isFeature(settings, "facilityAttrID") || !isDefined(settings.facilityAttrID) )
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		if( !isFeature(settings, "titleAttrID") || !isDefined(settings.titleAttrID) )
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		if( !isFeature(settings, "requestAttrID") || !isDefined(settings.requestAttrID) )
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		if( isNotError(settings)&& isDefined(settings) && isFeature(settings, "rootfolder_ID") && isDefined(settings.rootfolder_ID) )
			riskPointRootFolderID = settings.rootfolder_ID
		else
			return assoc{"ok":true, "errMsg":"", "apiError":" "}
		end
		
		if (node.pPARENTID != riskPointRootFolderID)
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		
		// Get category data of a new node
		Dynamic attrData = .getCreatedAttrData(prgCtx, createInfo)
		
		if IsUndefined(attrData)
			return assoc{"ok":false, "errMsg":[KPOINTEGRATIONS_HTML_LABEL.RiskPoyntCategoryIsUndefined], "apiError":""}
		end
		
		// Check if category data contains RiskPoynt category
		List tmpCat
		Boolean catExists = false
		for tmpCat in Assoc.Keys(attrData.fData)
			if riskPoyntCategoryID in tmpCat
				catExists = true
				break
			end
		end
		
		if( !catExists)
			return assoc{"ok":true, "errMsg":"", "apiError":""}
		end
		
		// Get RiskPoynt attributes values
		assoc titleCategoryData =$KPOINTEGRATIONS.RiskPoyntUtils.getTitleValue( prgCtx, attrData, settings )
		if( !titleCategoryData.ok )
			return assoc{"ok":false, "errMsg":titleCategoryData.errMsg, "apiError":""}
		end
		string title = titleCategoryData.data
		string titleWithoutColon = Str.ReplaceAll(title, ":", "_")
		
		assoc requestCategoryData =$KPOINTEGRATIONS.RiskPoyntUtils.getRequestValue( prgCtx, attrData, settings )
		if( !requestCategoryData.ok )
			return assoc{"ok":false, "errMsg":requestCategoryData.errMsg, "apiError":""}
		end		
		string requestText = requestCategoryData.data
				
		assoc facilityCodeCategoryData =$KPOINTEGRATIONS.RiskPoyntUtils.getFacilityCodeValue( prgCtx, attrData, settings )
		if( !facilityCodeCategoryData.ok )
			return assoc{"ok":false, "errMsg":facilityCodeCategoryData.errMsg, "apiError":""}
		end		
		assoc facility = facilityCodeCategoryData.data
		string folderName = str.format("%1-%2-%3", facility.Code, requestText, titleWithoutColon)
		
		if (node.pSUBTYPE == 0)
			
			// Check new folder name
			if (length(folderName) > 248)
				//newNodeName = newNodeName[:248]
				return Assoc{ "ok": false, "errMsg" : str.format( "Folder name length more than 248 characters: '%1'", folderName ) }
			end
			
			$KPOINTEGRATIONS.AnaplanUtils.renameNode( prgCtx, node, folderName )
		else
			
			// Get RiskPoynt root folder node
			DAPINODE riskPoyntRootNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, riskPointRootFolderID )
			if( !IsDefined( riskPoyntRootNode ) || IsError( riskPoyntRootNode ) )
				return Assoc{ "ok": false, "errMsg" : str.format( "Error getting RiskPoynt root folder node by ID = %1", riskPointRootFolderID ) }
			end
			
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 0 )
			
			// Try to find subfolder in root folder with name like folderName	
			DAPINODE docFolderNode	
			string sqlstr = str.format( "select [DataID] from [DTree] where [Name]=N'%1' and ParentID = %2 and Deleted = 0", folderName, riskPointRootFolderID )
			Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( res.ok )
				if( length( res.data ) > 0 )
					Integer docFolderID = res.data[ 1 ].DataID
					docFolderNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, docFolderID )
					if( !IsDefined( docFolderNode ) || IsError( docFolderNode ) )
						return Assoc{ "ok": false, "errMsg" : str.format( "Error getting node by ID = %1", docFolderID ) }
					end	
					
					sqlstr = str.format( "select 1 from [DTree] where [Name]=N'%1' and ParentID = %2 and Deleted = 0", node.pNAME, docFolderID )
					res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
					if( length( res.data ) > 0 )
						return Assoc{ "ok": false, "errMsg" : str.format( "Document with the same name ('%1') already exists", node.pName ) }
					end
					
				else
				
					// Get RiskPoynt root node category 
					res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, riskPoyntRootNode, TRUE )
					If !res.OK
						return Assoc{ "ok": false, "errMsg" : str.format( "Error getting RiskPoynt root node category. Message: %1", res.errMsg ) }
					end
					
					Dynamic folderAttrData = res.AttrData
					$SSCOMMON.Utils.SetAttrValue(folderAttrData, riskPoyntCategoryID, settings.facilityAttrID, facility.ID)
					$SSCOMMON.Utils.SetAttrValue(folderAttrData, riskPoyntCategoryID, settings.titleAttrID, title)
					$SSCOMMON.Utils.SetAttrValue(folderAttrData, riskPoyntCategoryID, settings.requestAttrID, requestText)
					
					//Dynamic folderAttrData = Assoc.Copy(attrData)
					
					// Folder does not exist, create it
					dapinode newNode
					Assoc allocInfo = Assoc.CreateAssoc()
					dapinode inheritNode = riskPoyntRootNode
					allocInfo.inheritNode = inheritNode
					
					res = llnode.NodeAlloc( riskPoyntRootNode, folderName, allocInfo, undefined )
					if (res.ok)
						newNode = res.node
						inheritNode = res.inheritNode
					else
						return Assoc{ "ok": false, "errMsg" : str.format( "Can't allocate node in parent %1. Error: %2", riskPoyntRootNode.pID, Str.String( res.errMsg ) ) }
					end
					
					assoc crInfo
					crInfo.InheritNode = inheritNode
					crInfo.AttrDataObj = folderAttrData
					
					// Create the node (finally!)
					res = llnode.NodeCreate( newNode, riskPoyntRootNode, crInfo, FALSE, undefined )
					if ( !res.ok )
						return Assoc{ "ok": false, "errMsg" : str.format( "Can't create node in parent %1. Error: %2", riskPoyntRootNode.pID, Str.String( res.errMsg ) ) }
					end
					
					docFolderNode = newNode
				end
				
				// Check if node already created in appropriate folder
				if (docFolderNode.pID != node.pParentID)
					// Move node
					Assoc moveInfo
					moveInfo.ForcePermInherit = true
					
					res = llnode.NodeMove(node, docFolderNode, node.pName, moveInfo)
					if ( IsError( res ) )
						return assoc{"ok":false,"errMsg":"","apiError":""}
					end
				end
			else
				return assoc{"ok":false, "errMsg":res.errMsg}
			end
			
		end
		
		return assoc{"ok":true,"errMsg":"","apiError":""}
		
	end
	
	override function Assoc CBCategoriesUpdatePost(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Assoc		updateInfo,\
			Dynamic		context )
		
		Integer riskPoyntCategoryID, riskPointRootFolderID	
		Object 	prgCtx = dapiCtx.fPrgCtx
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'RiskPoyntSettings' )
		
		// Check RiskPoynt settings
		if( isNotError(settings) && isDefined(settings) && isFeature(settings, "categoryID") && isDefined(settings.categoryID) )
			riskPoyntCategoryID = settings.categoryID
		else
			return assoc{"ok":true, "errMsg":"", "apiError":""}
		end
		
		if( !isFeature(settings, "facilityAttrID") || !isDefined(settings.facilityAttrID) )
			return assoc{"ok":true, "errMsg":"", "apiError":""}
		end
		
		if( !isFeature(settings, "titleAttrID") || !isDefined(settings.titleAttrID) )
			return assoc{"ok":true, "errMsg":"", "apiError":""}
		end

		if( !isFeature(settings, "requestAttrID") || !isDefined(settings.requestAttrID) )
			return assoc{"ok":true, "errMsg":"", "apiError":""}
		end
		
		if( isNotError(settings)&& isDefined(settings) && isFeature(settings, "rootfolder_ID") && isDefined(settings.rootfolder_ID) )			
			riskPointRootFolderID = settings.rootfolder_ID
		else
			return assoc{"ok":true, "errMsg":"", "apiError":" "}
		end
		
		if (node.pPARENTID != riskPointRootFolderID)
			return assoc{"ok":true, "errMsg":"", "apiError":""}
		end
		
		// Get category data of a node	
		Dynamic attrData = updateInfo.attrData
		
		if IsUndefined(attrData)
			return assoc{"ok":true, "errMsg":"", "apiError":""}
		end
		
		// Check if category data contains RiskPoynt category
		List tmpCat
		Boolean catExists = false
		for tmpCat in Assoc.Keys(attrData.fData)
			if riskPoyntCategoryID in tmpCat
				catExists = true
				break
			end
		end
		
		if( !catExists)
			return assoc{"ok":true, "errMsg":"", "apiError":""}
		end
		
		// Get RiskPoynt attributes values
		assoc titleCategoryData =$KPOINTEGRATIONS.RiskPoyntUtils.getTitleValue( prgCtx, attrData, settings )
		if( !titleCategoryData.ok )
			return assoc{"ok":false, "errMsg":titleCategoryData.errMsg, "apiError":""}
		end
		string title = titleCategoryData.data
		string titleWithoutColon = Str.ReplaceAll(title, ":", "_")
		
		assoc requestCategoryData =$KPOINTEGRATIONS.RiskPoyntUtils.getRequestValue( prgCtx, attrData, settings )
		if( !requestCategoryData.ok )
			return assoc{"ok":false, "errMsg":requestCategoryData.errMsg, "apiError":""}
		end
		string requestText = requestCategoryData.data
		
		assoc facilityCodeCategoryData =$KPOINTEGRATIONS.RiskPoyntUtils.getFacilityCodeValue( prgCtx, attrData, settings )
		if( !facilityCodeCategoryData.ok )
			return assoc{"ok":false, "errMsg":facilityCodeCategoryData.errMsg, "apiError":""}
		end
		assoc facility = facilityCodeCategoryData.data
		string folderName = str.format("%1-%2-%3", facility.Code, requestText, titleWithoutColon)
		
		if (node.pSUBTYPE == 0)
			
			// Check new folder name
			if (length(folderName) > 248)
				//newNodeName = newNodeName[:248]
				return Assoc{ "ok": false, "errMsg" : str.Format( "%1: '%2'", [KPOINTEGRATIONS_HTML_LABEL.TooLongName],  folderName ) }
			end
				
			$KPOINTEGRATIONS.AnaplanUtils.renameNode( prgCtx, node, folderName )
			
			// Get all child nodes
			string sqlstr = str.format( "select t.DataID from DTreeAncestors a join DTree t on t.DataID = a.DataID where a.AncestorID = %1 and t.Deleted = 0 and t.DataID <> a.AncestorID", node.pID )
			Dynamic dbResults = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if !dbResults.ok
				return Assoc{ "ok": false, "errMsg" : dbResults.errMsg }
			end
			
			Dynamic rec
			Dynamic res
			for rec in dbResults.data
				
				// Get child node
				DAPINODE childNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, rec.DataID)
				
				// Get child node AttrData
				res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, childNode, TRUE )
				If !res.OK
					return Assoc{ "ok": false, "errMsg" : res.errMsg }
				end
				
				// Update attributes
				Dynamic childAttrData = res.AttrData
				$SSCOMMON.Utils.SetAttrValue(childAttrData, riskPoyntCategoryID, settings.facilityAttrID, facility.ID)
				$SSCOMMON.Utils.SetAttrValue(childAttrData, riskPoyntCategoryID, settings.titleAttrID, title)
				$SSCOMMON.Utils.SetAttrValue(childAttrData, riskPoyntCategoryID, settings.requestAttrID, requestText)
				
				//update category
				Object newllNode = $LLIAPI.LLNodeSubSystem.getItem( childNode.pSubType )
				res = newllnode.NodeCategoriesUpdate( childNode, childAttrData )
				
				if !res.OK
					return Assoc{ "ok": false, "errMsg" : str.Format("%1 (ID=%2): %3", [KPOINTEGRATIONS_HTML_LABEL.RiskPoyntCategoryUpdateError], Str.String(rec.DataID), res.errMsg) }					
				end
			end
			
		end
		
		return assoc{"ok":true,"errMsg":"","apiError":""}
		
	end
	
	function Dynamic getCreatedAttrData(Object prgCtx, Assoc createInfo)
		if( isFeature( createInfo, 'request') && IsFeature(createInfo.request, "categoryFrame"))
			return createInfo.request.categoryFrame
		elseif( isFeature( createInfo, 'AttrDataObj') )
			return createInfo.AttrDataObj
		elseif( isFeature( createInfo, 'request') \
					&& createInfo.request.HTTP_USER_AGENT	== 'Enterprise Connect' \
					&& IsFeature(createInfo, 'attrCacheID'))
			Assoc	attrCache = $LLIApi.CacheUtil.Load( prgCtx, createInfo.attrCacheID )
			if (attrCache.ok)
					return attrCache.objectValue
			else
					return Undefined
			end
		elseif( isFeature( createInfo, 'request') && IsFeature(createInfo, 'attrCacheID'))
			Assoc	attrCache = $LLIApi.CacheUtil.Load( prgCtx, createInfo.attrCacheID )
			if (attrCache.ok)
				return attrCache.objectValue
			else
				return Undefined
			end
		else
			return Undefined
		end
	end
	
end