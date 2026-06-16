package KPOINTEGRATIONS::Utils

public object AnaplanUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	function Assoc getDepartments( Object prgCtx )
		
		string sqlStr = "select [Attr_RecordID] departmentID, [Attr_Abbreviation] abbreviation, [Attr_Name] departmentName from [KPO_Anaplan_Departments] order by [Attr_Name] desc"
		Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		return Assoc{ "ok":( res.ok && Length( res.data ) > 0 ), "data":(res.ok && Length( res.data ) > 0) ? res.data: {} }
	end
	
	function dynamic  getSettings( Object prgCtx )
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'AnaplanSettings' )
		return settings
	end
	
	function assoc getYearNode( object prgCtx, assoc settings, dynamic attrData )
		
		dynamic cat
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.Year.CategoryID )
				break
			end
		end
		integer yearID = attrData.fData.( cat ).Values[ 1 ].( settings.Year.AttributeID ).Values[ 1 ]
		string sqlStr = str.format( "select [Attr_Year] year from [KPO_Anaplan_Years] where [Attr_RecordID]=%1", yearID )
		Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok || length( res.data ) <= 0 )
			return assoc{"ok":false, "errMsg":"Can't get Year attribute value"}
		end
		string year = res.data[1].year
		if( !isDefined( year ) || year == "" )
			return assoc{"ok":false, "errMsg":"Wrong value Year in dictionary."}
		end
		// check exist Year folder
		integer parentID = settings.rootFolderID
		integer yearFolderID
		dapinode yearNode
		sqlstr = str.format( "select [DataID] from [DTree] where [Name]=N'%1' and ParentID = %2 and Deleted = 0", year, parentID )
		res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			if( length( res.data ) > 0 )
				yearFolderID = res.data[ 1 ].DataID
				yearNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, yearFolderID )
				if( !IsDefined( yearNode ) || IsError( yearNode ) )
					return Assoc{ "ok": false, "errMsg" : str.format( "Error getting node by ID = %1", yearFolderID ) }
				end
				return assoc{"ok":true, "data":yearNode, "errMsg":res.errMsg}
			else
				// Year folder in't exist, need crete it.
				dapinode newNode
				dapinode parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, parentID )
				if( !IsDefined( parentNode ) || IsError( parentNode ) )
					return Assoc{ "ok": false, "errMsg" : str.format( "Error getting node by ID = %1", parentID ) }
				end
				// Allocate the node
				Assoc allocInfo = Assoc.CreateAssoc()
				dapinode	inheritNode = parentNode
				allocInfo.inheritNode = inheritNode
				
				object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 0 )
				String tempName = year
				res = llnode.NodeAlloc( parentNode, tempName, allocInfo, undefined )
				
				if (res.ok)
					newNode = res.node
					inheritNode = res.inheritNode
				else
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't allocate node in parent %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				assoc createInfo
				createInfo.InheritNode = inheritNode
				// Get AttrData of original
				res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, inheritNode, TRUE )
				If !res.ok
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't categories for original node %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				createInfo.AttrDataObj = res.AttrData
				
				// Create the node (finally!)
				res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
				if ( !res.ok )
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't create node in parent %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				res = .setCommonRigths( prgCtx, newNode, settings )
				if ( !res.ok )
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't update permissions of node %1. Error: %2", newNode.pID, Str.String( res.errMsg ) ) }
				end
				return assoc{"ok":true, "data":newNode, "errMsg":res.errMsg}
			end
		else
			return assoc{"ok":false, "errMsg":res.errMsg}
		end
		return assoc{"ok":true}
	end
	
	function assoc getRevisionNode( object prgCtx, assoc settings, dynamic attrData, dapinode parentNode )
		
		dynamic cat
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.Revision.CategoryID )
				break
			end
		end
		integer revisionID = attrData.fData.( cat ).Values[ 1 ].( settings.Revision.AttributeID ).Values[ 1 ]
		string sqlStr = str.format( "select [Attr_Budget_Revision] revision from [KPO_Anaplan_Budget_Revisions] where [Attr_RecordID]=%1", revisionID )
		Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok || length( res.data ) <= 0 )
			return assoc{"ok":false, "errMsg":"Can't get Revision attribute value"}
		end
		string revision = res.data[1].revision
		if( !isDefined( revision ) || revision == "" )
			return assoc{"ok":false, "errMsg":"Wrong value Revision in dictionary."}
		end
		// check exist Year folder
		integer revisionFolderID
		dapinode revisionNode
		integer parentID = parentNode.pID
		sqlstr = str.format( "select [DataID] from [DTree] where [Name]=N'%1' and ParentID = %2 and Deleted = 0", revision, parentID )
		res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			if( length( res.data ) > 0 )
				revisionFolderID = res.data[ 1 ].DataID
				revisionNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, revisionFolderID )
				if( !IsDefined( revisionNode ) || IsError( revisionNode ) )
					return Assoc{ "ok": false, "errMsg" : str.format( "Error getting node by ID = %1", revisionFolderID ) }
				end
				return assoc{"ok":true, "data":revisionNode, "errMsg":res.errMsg}
			else
				// Year folder in't exist, need crete it.
				dapinode newNode
				if( !IsDefined( parentNode ) || IsError( parentNode ) )
					return Assoc{ "ok": false, "errMsg" : str.format( "Error getting node by ID = %1", parentID ) }
				end
				// Allocate the node
				Assoc allocInfo = Assoc.CreateAssoc()
				dapinode	inheritNode = parentNode
				allocInfo.inheritNode = inheritNode
				
				object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 0 )
				String tempName = revision
				res = llnode.NodeAlloc( parentNode, tempName, allocInfo, undefined )
				
				if (res.ok)
					newNode = res.node
					inheritNode = res.inheritNode
				else
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't allocate node in parent %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				assoc createInfo
				createInfo.InheritNode = inheritNode
				// Get AttrData of original
				res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, inheritNode, TRUE )
				If !res.ok
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't categories for original node %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				createInfo.AttrDataObj = res.AttrData
				
				// Create the node (finally!)
				res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
				if ( !res.ok )
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't create node in parent %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				res = .setCommonRigths( prgCtx, newNode, settings )
				if ( !res.ok )
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't update permissions of node %1. Error: %2", newNode.pID, Str.String( res.errMsg ) ) }
				end
				return assoc{"ok":true, "data":newNode, "errMsg":res.errMsg}
			end
		else
			return assoc{"ok":false, "errMsg":res.errMsg}
		end
		return assoc{"ok":true}
	end
	
	function assoc getPackageTypeNode( object prgCtx, assoc settings, dynamic attrData, dapinode parentNode )
		
		dynamic cat
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.PackageType.CategoryID )
				break
			end
		end
		integer packageTypeID = attrData.fData.( cat ).Values[ 1 ].( settings.PackageType.AttributeID ).Values[ 1 ]
		string sqlStr = str.format( "select [Attr_Package_Type] packageType from [KPO_Anaplan_Package_Types] where [Attr_RecordID]=%1", packageTypeID )
		Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok || length( res.data ) <= 0 )
			return assoc{"ok":false, "errMsg":"Can't get Package Type attribute value"}
		end
		string packageType = res.data[1].packageType
		if( !isDefined( packageType ) || packageType == "" )
			return assoc{"ok":false, "errMsg":"Wrong value Package Type in dictionary."}
		end
		// check exist Year folder
		integer packageTypeFolderID
		dapinode packageTypeNode
		integer parentID = parentNode.pID
		sqlstr = str.format( "select [DataID] from [DTree] where [Name]=N'%1' and ParentID = %2 and Deleted = 0", packageType, parentID )
		res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			if( length( res.data ) > 0 )
				packageTypeFolderID = res.data[ 1 ].DataID
				packageTypeNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, packageTypeFolderID )
				if( !IsDefined( packageTypeNode ) || IsError( packageTypeNode ) )
					return Assoc{ "ok": false, "errMsg" : str.format( "Error getting node by ID = %1", packageTypeFolderID ) }
				end
				return assoc{"ok":true, "data":packageTypeNode, "errMsg":res.errMsg}
			else
				// Year folder in't exist, need crete it.
				dapinode newNode
				if( !IsDefined( parentNode ) || IsError( parentNode ) )
					return Assoc{ "ok": false, "errMsg" : str.format( "Error getting node by ID = %1", parentID ) }
				end
				// Allocate the node
				Assoc allocInfo = Assoc.CreateAssoc()
				dapinode	inheritNode = parentNode
				allocInfo.inheritNode = inheritNode
				
				object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 0 )
				String tempName = packageType
				res = llnode.NodeAlloc( parentNode, tempName, allocInfo, undefined )
				
				if (res.ok)
					newNode = res.node
					inheritNode = res.inheritNode
				else
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't allocate node in parent %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				assoc createInfo
				createInfo.InheritNode = inheritNode
				// Get AttrData of original
				res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, inheritNode, TRUE )
				If !res.ok
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't categories for original node %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				createInfo.AttrDataObj = res.AttrData
				
				// Create the node (finally!)
				res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
				if ( !res.ok )
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't create node in parent %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				res = .setCommonRigths( prgCtx, newNode, settings )
				if ( !res.ok )
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't update permissions of node %1. Error: %2", newNode.pID, Str.String( res.errMsg ) ) }
				end
				return assoc{"ok":true, "data":newNode, "errMsg":res.errMsg}
			end
		else
			return assoc{"ok":false, "errMsg":res.errMsg}
		end
		return assoc{"ok":true}
	end
	
	function assoc getDepartmentNode( object prgCtx, assoc settings, dynamic attrData, dapinode parentNode )
		
		dynamic cat
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.Department.CategoryID )
				break
			end
		end
		integer DepartmentID = attrData.fData.( cat ).Values[ 1 ].( settings.Department.AttributeID ).Values[ 1 ]
		Assoc res = .getStringDepartmentFromDB(prgCtx, DepartmentID)
		if !res.ok
			return res
		end
		string department = res.data
		
		// check exist Year folder
		integer departmentFolderID
		dapinode departmentNode
		integer parentID = parentNode.pID
		string sqlstr = str.format( "select [DataID] from [DTree] where [Name]=N'%1' and ParentID = %2 and Deleted = 0", department, parentID )
		res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			if( length( res.data ) > 0 )
				departmentFolderID = res.data[ 1 ].DataID
				departmentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, departmentFolderID )
				if( !IsDefined( departmentNode ) || IsError( departmentNode ) )
					return Assoc{ "ok": false, "errMsg" : str.format( "Error getting node by ID = %1", departmentFolderID ) }
				end
				return assoc{"ok":true, "data":departmentNode, "errMsg":res.errMsg}
			else
				// Year folder in't exist, need crete it.
				dapinode newNode
				if( !IsDefined( parentNode ) || IsError( parentNode ) )
					return Assoc{ "ok": false, "errMsg" : str.format( "Error getting node by ID = %1", parentID ) }
				end
				// Allocate the node
				Assoc allocInfo = Assoc.CreateAssoc()
				dapinode	inheritNode = parentNode
				allocInfo.inheritNode = inheritNode
				
				object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 0 )
				String tempName = department
				res = llnode.NodeAlloc( parentNode, tempName, allocInfo, undefined )
				
				if (res.ok)
					newNode = res.node
					inheritNode = res.inheritNode
				else
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't allocate node in parent %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				assoc createInfo
				createInfo.InheritNode = inheritNode
				// Get AttrData of original
				res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, inheritNode, TRUE )
				If !res.ok
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't categories for original node %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				createInfo.AttrDataObj = res.AttrData
				
				// Create the node (finally!)
				res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
				if ( !res.ok )
					return Assoc{ "ok": false, "errMsg" : str.format( "Can't create node in parent %1. Error: %2", parentID, Str.String( res.errMsg ) ) }
				end
				.setCommonRigths( prgCtx, newNode, settings )
				return assoc{"ok":true, "data":newNode, "errMsg":res.errMsg}
			end
		else
			return assoc{"ok":false, "errMsg":res.errMsg}
		end
		return assoc{"ok":true}
	end
	
	function assoc getBugetCategoryValue( object prgCtx, dynamic attrData, assoc settings )
		
		dynamic cat
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.BugetCategory.CategoryID )
				break
			end
		end
		integer bugetCategoryID = attrData.fData.( cat ).Values[ 1 ].( settings.BugetCategory.AttributeID ).Values[ 1 ]
		string sqlStr = str.format( "select [Attr_Category] category from [KPO_Anaplan_Budget_Categories] where [Attr_RecordID]=%1", bugetCategoryID )
		Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok || length( res.data ) <= 0 )
			return assoc{"ok":false, "errMsg":"Can't get Package Type attribute value"}
		end
		string bugetCategory = res.data[1].category
		return assoc{"ok":true, "data":bugetCategory, "errMsg":""}
	end
	
	function assoc getDepartamentAbriveatureValue( object prgCtx, dynamic attrData, assoc settings )
		
		dynamic cat
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.Department.CategoryID )
				break
			end
		end
		integer departamentID = attrData.fData.( cat ).Values[ 1 ].( settings.Department.AttributeID ).Values[ 1 ]
		string sqlStr = str.format( "select [Attr_Abbreviation] abr from [KPO_Anaplan_Departments] where [Attr_RecordID]=%1", departamentID )
		Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok || length( res.data ) <= 0 )
			return assoc{"ok":false, "errMsg":"Can't get Package Type attribute value"}
		end
		string departamentAbr = res.data[1].abr
		return assoc{"ok":true, "data":departamentAbr, "errMsg":""}
	end
	
	function assoc getTitleValue( object prgCtx, dynamic attrData, assoc settings )
		
		dynamic cat
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.DocumentTitle.CategoryID )
				break
			end
		end
		string title = attrData.fData.( cat ).Values[ 1 ].( settings.DocumentTitle.AttributeID ).Values[ 1 ]
		
		if( !isDefined( title ) && title != "" )
			return assoc{"ok":false, "errMsg":"Can't get title attribute value"}
		end
		return assoc{"ok":true, "data":title, "errMsg":""}
	end
	
	public function void renameNode(Object prgCtx, DAPINODE node, String newNodeName)
	
		if( newNodeName && node.pNAME != newNodeName )
			
			Object llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
			Assoc extendedData, nodeRetInfo
			Dynamic l
			assoc _name = assoc{
				"fullname" : node.pNAME,
				"mlNames" : assoc{ 
					//"en" : "tmpName",
					//"ru_RU" : "tmpName"
				},
				"name" : node.pNAME,
				"nameFormat" : ":name:",
				"ok":true 
			}
			nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
			Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
			if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
				
				Assoc newNames
				for l in Assoc.Keys( multilingualName.names )
					newNames.( l ) = newNodeName
				end
				
				llnode.NodeRename( node, newNames )
			else
			
				llnode.NodeRename( node, newNodeName )
			end	
			// update the node for restoring "extendedData"
			// other wise we have some problems (extendedData.name.name is undefined )
			extendedData = node.pExtendedData 
			nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
			
			if( extendedData )
				extendedData.name = _name
				multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
				if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
					for l in Assoc.Keys( multilingualName.names )
						extendedData.name.mlNames.( l ) = newNodeName
					end	
				else
					extendedData.name.mlNames.( "en" ) = newNodeName
				end
			end
			node.pExtendedData = extendedData 
			DAPI.UpdateNode( node )
		end
	end
	
	public function assoc setNodePermissions( object prgCtx, dapinode node, dynamic attrData, assoc settings )
		dynamic cat
		assoc res
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.Department.CategoryID )
				break
			end
		end
		integer DepartmentID = attrData.fData.( cat ).Values[ 1 ].( settings.Department.AttributeID ).Values[ 1 ]
		if!( DepartmentID > 0 )
			return assoc{"ok":false, "errMsg":"Wrong value in Department attribute in settings."}
		end
		res = .getStringDepartmentFromDB(prgCtx, DepartmentID)
		if !res.ok
			return res
		end
		String DepartmentName = res.data
		
		// get role for department
		/*if!( isFeature( settings, "permRows") && length( settings.permRows ) > 0 )
			return assoc{"ok":false, "errMsg":"Wrong permissions settings."}
		end*/
		Integer departmentDictionary = settings.departmentDictionary
		res =  .getRolesForDepartment(prgCtx, departmentDictionary, DepartmentID)
		if !res.ok
			return assoc{"ok": false, "errMsg":res.errMsg + '"' + DepartmentName + '"'}
		end
		RecArray rolesForDepartment = res.data
		
		//check for user access this department
		RecArray usersGroups = UAPI.RightsListByID( prgCtx.fUSession.fSession, prgCtx.fUserID)
		boolean userAccess = false
		Integer groupID
		for groupID in RecArray.ColumnToList(usersGroups, "ID")
			if groupID in RecArray.ColumnToList(rolesForDepartment, "RoleID")
				userAccess = true
				break
			end
		end
		
		if !userAccess
			return assoc{"ok": false, "errMsg":Str.Format('You have no permissions to create document for "%1" department', DepartmentName)}
		end
		
		integer i
		//dynamic row
		list	requiredPerms
		if!( isFeature( settings, "adminGroupID") && isDefined( settings.adminGroupID ) )
			return assoc{"ok":false, "errMsg":"Wrong value in Admim role in settings."}
		end
		requiredPerms = list.setAdd( requiredPerms, settings.adminGroupID )
		
		Record role
		for role in rolesForDepartment
				requiredPerms=list.setAdd( requiredPerms, role.RoleID )
		end
		
		//we need to change prgCtx to admin and get node by admin context
		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pID )
		
		res = $SAPDMUTILS.AccessUtils.PermissionsClearAll(prgCtx, node)
		if IsUndefined( res ) or IsError( res ) or !res.ok
			return assoc{ "ok" : false, "errMsg" : "Cannot clear permissions, nodeID = " + Str.String( node.pID ) }
		end
		
		Object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		/*
		if ( node.pUserID != UAPI.RIGHTID_DISABLED ) // already removed
			// remove owner perms
			res = llnode.NodeRightRemove( node, DAPI.PERMTYPE_USER )
			if IsUndefined( res ) or IsError( res ) or !res.ok
				return Assoc{"ok": false, "errMsg": "Error clearing owner permissions"}
			end
		end
		*/
		Object	dapiCtx	= prgCtx.DSession()
		res = $LLIApi.NodeUtil.WorldPermDisable( dapiCtx, node )
		
		list changeList
		for( i = 1; i <= length( requiredPerms ); i+=1 )
			
			assoc addEntry = Assoc.CreateAssoc()
			addEntry.Type = $LLIApi.UpdateRightAdd		//	Add ACL.
			addEntry.PermType = DAPI.PERMTYPE_ACL
			addEntry.RightID = requiredPerms[ i ]
			if( i == 1 )
				addEntry.Permissions = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PDeleteVersions | $PCheckout | $PDelete
			else
				addEntry.Permissions = $PSee | $PSeeContents | $PCreateNode | $PRemoveNode
			end
			
			changeList = { @changeList, addEntry }
		end
		//object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		res = llnode.NodeRightsUpdate( node, changeList )
		if IsUndefined( res ) or IsError( res ) or !res.ok
			return Assoc{"ok": false, "errMsg": "Error node rights update: " + Str.String(res)}
		end
		return assoc{"ok":true}
	end
	
	function Assoc setCommonRigths( object prgCtx, dapinode node, assoc settings )
		//we need to change prgCtx to admin and get node by admin context
		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pID )
		
		assoc res = $SAPDMUTILS.AccessUtils.PermissionsClearAll(prgCtx, node)
		if IsUndefined( res ) or IsError( res ) or !res.ok
			return Assoc{"ok": false, "errMsg": "Error clearing permissions"}
		end
		
		Object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		if ( node.pUserID != UAPI.RIGHTID_DISABLED ) // already removed
			// remove owner perms
			res = llnode.NodeRightRemove( node, DAPI.PERMTYPE_USER )
			if IsUndefined( res ) or IsError( res ) or !res.ok
				return Assoc{"ok": false, "errMsg": "Error clearing owner permissions"}
			end
		end
		
		Object	dapiCtx	= prgCtx.DSession()
		res = $LLIApi.NodeUtil.WorldPermDisable( dapiCtx, node )
		if IsUndefined( res ) or IsError( res ) or !res.ok
			return Assoc{"ok": false, "errMsg": "Error clearing world permissions"}
		end
		
		integer i
		list changeList
		list requiredPerms = { settings.adminGroupID, settings.commonGroupID }
		dynamic perms
		for( i = 1; i <= length( requiredPerms ); i+=1 )
			if( i == 1 )
				perms = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PDeleteVersions | $PCheckout | $PDelete
			else
				perms = $PSee | $PSeeContents | $PCreateNode | $PRemoveNode
			end
			assoc addEntry = Assoc.CreateAssoc()
			addEntry.Type = $LLIApi.UpdateRightAdd		//	Add ACL.
			addEntry.PermType = DAPI.PERMTYPE_ACL
			addEntry.RightID = requiredPerms[ i ]
			addEntry.Permissions = perms
	
			changeList = { @changeList, addEntry }
		end
		//object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		res = llnode.NodeRightsUpdate( node, changeList )
		if IsUndefined( res ) or IsError( res ) or !res.ok
			return Assoc{"ok": false, "errMsg": "Error node rights update: " + Str.String(res)}
		end
		
		return Assoc{"ok": true, "errMsg": Undefined}
	end
	
	function Assoc getStringDepartmentFromDB(Object prgCtx, Integer DepartmentID)
		string sqlStr = str.format( "select [Attr_Name] department from [KPO_Anaplan_Departments] where [Attr_RecordID]=%1", DepartmentID )
		Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok || length( res.data ) <= 0 )
			return assoc{"ok":false, "errMsg":"Can't get Department attribute value"}
		end
		string department = res.data[1].department
		if( !isDefined( department ) || department == "" )
			return assoc{"ok":false, "errMsg":"Wrong value Department in dictionary."}
		end
		return assoc{"ok":true, "data":department}
	end
	
	function Assoc getRolesForDepartment(Object prgCtx, Integer DictionaryID, Integer RecordID)
		string sqlStr = str.format( "select [RoleID], [RoleType] from [KPO_DictsRecordsRights] where [DictionaryID]=%1 and [RecordID]=%2", DictionaryID,  RecordID)
		Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if !res.ok
			return res
		end
		if length( res.data ) <= 0
			return assoc{"ok":false, "errMsg":"Can't find access roles for department "}
		end
		return assoc{"ok":true, "data":res.data}
	end
end