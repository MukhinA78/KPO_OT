package KPOPOSTPREAWARD::Utils

public Object Utils inherits KPOPOSTPREAWARD::KPOPostPreAwardRoot
	
	public function Assoc HttpsRequest(	String host="", 
											String url="https://orgcharttst/Int/GetUserById/100000006", 
											String user="KIOAKSAI\\OrgChartService", 
											String password="CQ$9%QNg" )
		
		Socket	sock = Socket.Create()
				sock.pStreaming = true
		
		string	errMsg,
				auth =  "Basic " + Str.ToBase64( user + ":" + password )
		
		JavaObject wsClient
		wsClient = JavaObject.New( "ru.kpopackage.RestCall", {} )
		if IsError(wsClient)
			errMsg = "JAVA ERROR. " + Str.String( wsClient )
			return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + errMsg }
		end 
		Dynamic jRes = wsClient.InvokeMethod( "call", { url, auth } )
		if IsError(jRes)
			return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + Str.String( jRes ) }
		else
			return Assoc{"ok":true, "errMsg":"", "data": jRes }
		end
	end
	
	function integer getUMRoleGroup(
		object prgCtx = $SSCommon.Utils.getAdminPrgCtx(),
		integer depG = 8589131, //Procurement : MIVQ Feedbacks : Users : Warehouse and Materials
		integer umID = 2767312,//MukhiAl//1451781, //Yussupov P
		dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx ) )
		
		//umID = 1451781 //for test
		.log( str.format("call start getUMRoleGroup( prgCtx, %1, %2, settings )", depG, umID ) )
		
		UAPISESSION	uSession = prgCtx.USession().fSession
		
		integer umGrID = .getManagerGroup( prgCtx, depG ) //Parent group
		if( umGrID <= 0 )
			.log( str.format("Error: Can't get UM Group by DepGroup=%1", depG ) )
			return -1
		end
		dynamic umGroup = UAPI.GetByID( $SSCommon.Utils.getAdminPrgCtx().Usession().fSession, umGrID )
		if( isError( umGroup ) || !umGroup || length( umGroup )<= 0 )
			.log( str.format("Error: Can't get UM Group by UMGroup=%1", umGrID ) )
			return -1
		end
		string umGroupName = umGroup[ 1 ].Name
		dynamic user = UAPI.GetUserByID( $SSCommon.Utils.getAdminPrgCtx().Usession().fSession, umID )
		if( isError( user ) || !user || length( user )<= 0 )
			.log( str.format("Error: Can't get UM by UMID=%1", umID ) )
			return -1
		end
		
		string	userLogin = user[ 1 ].Name
		string	url = str.format( cs.ServiceURLForGetRoleOfPosition, userLogin )
		string	login = cs.LoginServiceForGetRoleOfPosition
		string	password = cs.PasswordServiceForGetRoleOfPosition
		assoc	exres, rres = .HttpsRequest("", url, login, password )
		dynamic data
		
		if( !rres.ok || length( rres.data ) <= 0 )
			.log( str.format("call %1 Error: %2", url, rres.errMsg ) )
			return -1
		end
		
		data = Web.FromJSON( rres.data )
		if( length( data.Result ) <= 0 )
			.log( str.format("call %1 Error: Empty data." ) )
			return -1
		end
		
		string uMRoleGroupName = str.format( "%1_%2_%3",
			umGroupName,
			data.Result[ 1 ].( "Item1" ).( "PositionName" ),
			data.Result[ 1 ].( "Item1" ).( "PositionNumber" ) )
		
		// Check exist 
		string	sqlStr = "select k.* from KUAFChildren c " + \ 
				"inner join KUAF k on k.ID = c.ChildID " + \
				"where c.ID = %1 and k.Name = N'%2'"
		sqlStr = str.format( sqlStr, umGrID, uMRoleGroupName )
		exres = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !exres.ok )
			.log( str.format("SQL Error: %1, SQL: %2", sqlStr, exres.errMsg ) )
			return -1
		end
		
		integer roleGroupID
		if( Length( exres.data ) > 0 )
			
			roleGroupID = exres.data[ 1 ].ID
		else
			
			dynamic result
			result = UAPI.Create(
						uSession,
						UAPI.Group,
						0,
						uMRoleGroupName )
			roleGroupID = result
			result = UAPI.AddToByIDs( uSession, roleGroupID, umGrID )
		end
		dynamic item
		
		dynamic usersOfRole = UAPI.ChildrenListByID( uSession, roleGroupID )
		for item in usersOfRole
			user = UAPI.GetUser( $SSCommon.Utils.getAdminPrgCtx().Usession().fSession, item.Name )
			if( length( user ) > 0 )
				UAPI.DeleteFromByIDs( uSession, user[ 1 ].ID, roleGroupID )
			end
		end
		
		for item in data.Result
			
			user = UAPI.GetUser( $SSCommon.Utils.getAdminPrgCtx().Usession().fSession, item.Item2.AccountName )
			if( length( user ) > 0 )
				UAPI.AddToByIDs(  uSession, user[ 1 ].ID, roleGroupID )
			end
		end
		
		.log( str.format("call successfuly finished getUMRoleGroup( prgCtx, %1, %2, settings )", depG, umID ) )
		return roleGroupID
	end
	
	function integer getManagerGroup( object prgCtx, integer depGrID )
		string sqlStr	=	"select ku.ID from KUAFChildren ch " + \
							"inner join KUAF ku on ku.ID = ch.ChildID " +\
							"where ch.ID = %1 and ku.Name like N'%%%Managers'"
		sqlStr = str.format( sqlStr, depGrID )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok && length( res.data ) > 0 )
			return res.data[ 1 ].ID
		else
			return -1
		end
	end
	
	function void executeStartSQL()
		
		object prgCtx = $SSCommon.utils.getAdminPrgCtx()
		assoc	cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		string sqlStr = .getStartSQL( prgCtx, cs )
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
	end
	
	function boolean checkUserInGroup( object prgctx, integer userID, integer groupID )
		
		string sqlStr = "with Recursive( ID,  Name ) as ( " + \
			"select k.ID, k.Name from KUAF k " + \
			"inner join KUAFChildren c on c.ID = k.ID and c.ChildID = %1 " + \
			"union all " + \
			"select k.ID, k.Name from KUAFChildren c " + \
			"join Recursive r on r.ID = c.ChildID " + \
			"inner join KUAF k on k.ID = c.ID " + \
		") " + \
		"select * from Recursive where ID = %2"
		sqlStr = str.format( sqlStr, userID, groupID )
		
		assoc res  = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok && length( res.data ) > 0 )
			return true
		end
		
		return false
	end
	
	function assoc runRemoveDelegationAgent( object prgCtx, integer agentID = undefined )
		
		.log( "RemoveDelegationAgent Start." )
		string		sqlStr = "select * from [KPO_PPA_UMDelegates] where GETDATE() > [DelegateTo]"
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return .err( str.format( "KPOPOSTPREAWARD::Utils::Utils->runRemoveDelegationAgent[ Find objects ]: SQL( %1 ). Error: ( %2 ) ",
						sqlStr, res.errMsg ) )
		end
		if( length( res.data ) == 0 )
			.log( "Delegates isn't find." )
			.log( "RemoveDelegationAgent Finish." )
			return .ok()
		end
		integer i = 1
		for( i = 1; i<=length( res.data ); i+=1 )
			sqlStr = "delete from [KPO_PPA_UMDelegates] where ID = %1"
			sqlStr = str.format( sqlStr, res.data[ i ].ID )
			assoc rem_res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if( !rem_res.ok )
				.log( "RemoveDelegationAgent Finish." )
				return .err( str.format( "KPOPOSTPREAWARD::Utils::Utils->runRemoveDelegationAgent[ Remove from Table ]: SQL( %1 ). Error: ( %2 ) ",
							sqlStr, rem_res.errMsg ) )
			end
			// Remove from Group (if not exist other not expired delegations to this user to this group )
			sqlStr = "select * from [KPO_PPA_UMDelegates] where GETDATE() > [DelegateTo] and UMID = %1 and	DeputyID = %2"
			sqlStr = str.format( sqlStr, res.data[ i ].UMID, res.data[ i ].DeputyID )
			assoc ch_res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if( ch_res.ok && length( ch_res.data ) == 0 )
				integer deputyID = res.data[ i ].DeputyID
				dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
				integer depGrID = $KPOPostPreAward.Utils.getPerformerDepartment( prgCtx, cs, deputyID ),
						gM = $KPOPostPreAward.Utils.getManagerGroup( prgCtx, depGrID )
				object admPrgCtx =  $SSCommon.utils.getAdminPrgCtx()
				UAPISESSION	uSession = admPrgCtx.USession().fSession
				dynamic _res = UAPI.DeleteFromByIDs( uSession, deputyID, gM )
				if( isError( _res ) )
					.log( "RemoveDelegationAgent Finish." )
					return .err( str.format( "KPOPOSTPREAWARD::Utils::Utils->runRemoveDelegationAgent[ DeleteFromByIDs ]: SQL( %1 ). Error: ( %2 ) ",
								sqlStr, Error.ErrorToString( _res ) ) )
				end
			end
		end
		.log( "RemoveDelegationAgent Finish." )
		return .ok()
	end
	
	function string getStartSQL( \
		object prgCtx, \
		assoc cs, \
		string WorkspaceName = "", \
		string DepartmentName = "", \
		string ContractNumber = "", \
		string AgreementType = "", \
		string ContractType = "", \
		string VendorName = "", \
		string VendorCode = "",
		integer pageIndex = 1, \
		integer pageSize = 200
		)
		
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		boolean isUser = $KPOPostPreAward.Utils.userIsExistInGroup( prgCtx, cs.UserRoleID, prgCtx.fUSession.fUserID )
		boolean isExpeditor = $KPOPostPreAward.Utils.userIsExistInGroup( prgCtx, cs.ExpeditorRoleID, prgCtx.fUSession.fUserID )
		
		integer	postAwardRootFolderID			= cs.postAwardRootFolderID,
				WSAttrsCatID					= cs.AttributesCategoryID,
				ObjectTypeAttributeID			= cs.ObjectTypeAttributeID,
				ContractNumberAttributeID		= cs.ContractNumberAttributeID,
				AgreementTypeAttributeID		= cs.AgreementTypeAttributeID,
				ContractTypeAttributeID			= cs.ContractTypeAttributeID,
				VendorNameAttributeID			= cs.VendorNameAttributeID,
				VendorCodeAttributeID			= cs.VendorCodeAttributeID
		
		string	sqlStr = "with allRecs as ( "
				
		sqlStr +=	"select	top 20000 " + \
				"t.Name [WorkspaceName], t.DataID, " + \
				//"p.Name [DepartmentName], p.DataID DepartmentDataID, " + \
				"la1.ValStr [ContractNumber], " + \
				"la2.ValStr [AgreementType], " + \
				"la3.ValStr [ContractType], " + \
				"la4.ValStr [VendorName], " + \
				"la5.ValStr [VendorCode] " + \
		"from DTreeAncestors a " + \
		"inner join DTree t on t.DataID = a.DataID and a.AncestorID = %1 " + \
		"inner join LLAttrData la on la.ID = a.DataID and la.DefID = %3 and la.AttrID = %9 and ( la.ValStr = N'COC' or la.ValStr = N'POC' ) /*Object Type*/ " + \
		
		"inner join LLAttrData la1 on la1.ID = a.DataID and la1.DefID = %3 and la1.AttrID = %4 and la1.DefVerN = la.DefVerN and la1.VerNum = la.VerNum /*Contract Number*/ " + \
		"inner join LLAttrData la2 on la2.ID = a.DataID and la2.DefID = %3 and la2.AttrID = %5 and la2.DefVerN = la.DefVerN and la2.VerNum = la.VerNum /*Agreement Type*/ " + \
		"inner join LLAttrData la3 on la3.ID = a.DataID and la3.DefID = %3 and la3.AttrID = %6 and la3.DefVerN = la.DefVerN and la3.VerNum = la.VerNum /*Contract Type*/ " + \
		"inner join LLAttrData la4 on la4.ID = a.DataID and la4.DefID = %3 and la4.AttrID = %7 and la4.DefVerN = la.DefVerN and la4.VerNum = la.VerNum /*Vendor Name*/ " + \
		"inner join LLAttrData la5 on la5.ID = a.DataID and la5.DefID = %3 and la5.AttrID = %8 and la5.DefVerN = la.DefVerN and la5.VerNum = la.VerNum /*Vendor Code*/ "
		
		//"inner join DTreeAncestors an on an.DataID = t.DataID " + \
		//"inner join DTree p on p.ParentID = %1 and p.DataID = an.AncestorID "
		
		if( isUser && !isExpeditor && !isAdmin  )
			sqlStr += "inner join DTreeACL acl on acl.DataID = t.DataID and acl.See >= 2 " + \
			"inner join KUAFChildren ch on ch.ID = acl.RightID "
		end
		
		sqlStr += "where	( 1 = 1 ) "
		
		if( isUser && !isExpeditor && !isAdmin  )
			sqlStr += "		and ( " + \
			"			ch.ChildID = %2 " + \
			//"			or acl.RightID = -2/*Admin rights*/ "
			"		) "
		end
		
		sqlStr += "		and t.SubType = 848 /*and p.DataID is not null*/ "
		if( ContractNumber )
			sqlStr += str.format( "		and upper(la1.ValStr) like N'%1%%%%' ", str.upper( ContractNumber ) )
		end
		if( AgreementType )
			sqlStr += str.format( "		and upper(la2.ValStr) like N'%1%%%%' ", str.upper( AgreementType ) )
		end
		if( ContractType )
			sqlStr += str.format( "		and upper(la3.ValStr) like N'%1%%%%' ", str.upper( ContractType ) )
		end
		if( VendorName )
			sqlStr += str.format( "		and upper(la4.ValStr) like N'%1%%%%' ", str.upper( VendorName ) )
		end
		if( VendorCode )
			sqlStr += str.format( "		and upper(la5.ValStr) like N'%1%%%%' ", str.upper( VendorCode ) )
		end
		
		if( WorkspaceName )
			sqlStr += str.format( "		and upper(t.Name) like N'%1%%%%' ", str.upper( WorkspaceName ) )
		end
		
		sqlStr += "group by /*p.Name, p.DataID,*/ t.Name, t.DataID, la.DefVerN, la.VerNum, la1.ValStr, la2.ValStr, la3.ValStr, la4.ValStr, la5.ValStr " + \
		"having la.DefVerN = max( la.DefVerN ) and la.VerNum = max( la.VerNum ) " + \
		") " + \
		"select a.* from ( " + \
		"select row_number() over(order by t.DataID desc ) as RowNumber, p.Name [DepartmentName], p.DataID DepartmentDataID, t.* from allRecs t " + \
		"inner join DTree p on p.ParentID = %1 " + \
		"inner join DTreeAncestors an on an.DataID = t.DataID and p.DataID = an.AncestorID and p.DataID is not null "
		if( DepartmentName )
			sqlStr += str.format( "		and upper( p.[Name] ) like N'%1%%%%' ", Str.Upper( DepartmentName ) )
		end
		sqlStr += ") a " + \
		"where 1 = 1 "
		
		sqlStr = str.format( sqlStr,
			postAwardRootFolderID,
			prgCtx.fUserID,
			WSAttrsCatID,
			ContractNumberAttributeID,
			AgreementTypeAttributeID,
			ContractTypeAttributeID,
			VendorNameAttributeID,
			VendorCodeAttributeID,
			ObjectTypeAttributeID )
		return sqlStr
	end
	
	function dynamic forceInherrit( dapinode node, dapinode parentNode, dynamic cs )
		object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		object dapiCtx = prgCtx.DSession()
		parentNode = DAPI.GetNodeById( dapiCtx.fSession, DAPI.BY_DATAID, math.abs( parentNode.pID ) )
		object llpNode = $LLIAPI.LLNodeSubsystem.GetItem( math.abs(parentNode.pSubType ) )
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem( math.abs(node.pSubType ) )
		dynamic key
		if( !isDefined( llpNode ) || !isDefined( llNode ) )
			return assoc{ "ok" : false, "errMsg" : "Error get llnode for node or parent." }
		end
		llpNode.fAttrUsage = true
		assoc nodepData = llpnode.NodeCategoriesGet( parentNode )
		
		if( !nodepData.ok || !isFeature( nodepData, 'AttrData') )
			return assoc{ "ok" : false, "errMsg" : "Error get attrData." }
		end
		dynamic attrpData = nodepData.AttrData
		dynamic pData = attrpData.fData
		//dynamic pDef = attrpData.fDefinitions
		
		assoc nodenData = llNode.NodeCategoriesGet( node )
		if( !nodenData.ok || !isFeature( nodenData, 'AttrData') )
			return assoc{ "ok" : false, "errMsg" : "Error node update. " + nodenData.errMsg }
		end
		dynamic attrnData = nodenData.AttrData
		for key in assoc.keys( pData )
			attrnData.AttrGroupAdd( key[ 1 ] )
		end
		dynamic cl
		for cl in cs.nInhClassifications
			
			$Classification.ClassificationUtils.RemoveClassifications( prgCtx,	node.pID, FALSE, { cl.ClassID }, {199, 196} )
		end
		assoc res = llNode.NodeCategoriesUpdate( node, attrnData )
		return res
	end
	
	function dynamic SetInitialPermissions( object uPrgCtx, dapinode node, dynamic cs )
		
		object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		object dapiCtx = prgCtx.DSession()
		node = DAPI.GetNodeById( dapiCtx.fSession, DAPI.BY_DATAID, node.pID )
		object		llnode
		
		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		
		integer depGrID = $KPOPostPreAward.Utils.getPerformerDepartment( uPrgCtx, cs ),
		gU = .getUserGroup( uPrgCtx, depGrID ), gM = .getManagerGroup( uPrgCtx, depGrID )
		
		list		changeList, rightIDs = {cs.UserRoleID, gU, gM, cs.ExpeditorRoleID, cs.WMMManagerRoleID, cs.MIVQRoleID }
		assoc		addEntry
		integer		rightID
		
		$SAPDMUTILS.AccessUtils.PermissionsClearAll( prgCtx, node )
		
		for rightID in rightIDs
			addEntry = Assoc.CreateAssoc()
						
			addEntry.Type = $LLIApi.UpdateRightAdd		//	Add ACL.
			addEntry.PermType = DAPI.PERMTYPE_ACL
			addEntry.RightID = rightID
			addEntry.Permissions = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCheckout | $PCreateNode
							
			changeList = { @changeList, addEntry }
		end
		
		return llnode.NodeRightsUpdate( node, changeList )
	end
	
	script getChildFolderByName
		
		function assoc execute( object prgCtx, integer parentID, dynamic cs, integer nameNodeID = undefined )
			string subName = undefined
			if( nameNodeID )
				dapinode nameNode = DAPI.GetNodeByID( prgCtx.DapiSess(), nameNodeID )
				subName = nameNode.pName
			end
			
			string childName = cs.ContainerFolderName
			string	sqlStr = str.format( "select [DataID] from [DTree] where abs(ParentID) = abs(%1) and Deleted = 0 and Name = N'%2'",
										parentID, childName )
			assoc	res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if ( !res.ok )
				return res
			end
			
			dynamic parentFolder
			if( length( res.data ) > 0 )
				parentFolder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID )
				if( isError( parentFolder ) )
					string err = Error.ErrorToString( parentFolder )
					return assoc{ "ok" : false, "status" : err }
				end
				if( subName )
					return checkSubNode( prgCtx, parentFolder.pID, cs, subName )
				end
				return assoc{ "ok" : true, "status" : "", "node":parentFolder }
			end
			
			dapinode parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), parentID )
			dapinode	newNode, inheritNode = parentNode
			assoc createInfo
			object WebNode = $WebNode.WebNodes.GetItem( 0 )
			object llnode = WebNode.LLNode()
			
			// Allocate the node
			Assoc allocInfo = Assoc.CreateAssoc()
			allocInfo.inheritNode = parentNode
			
			res = llnode.NodeAlloc( parentNode, childName, allocInfo, undefined )
			
			if ( !res.ok )
				return assoc{ "ok" : false, "status" : str.format( "Can not allocate node. Error: %1 ",  Str.String( res.errMsg ) ) }
			end
			
			newNode = res.node
			inheritNode = res.inheritNode
			
			createInfo.InheritNode = inheritNode
			
			// Create the node (finally!)
			res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
			if (!res.ok)
				return assoc{ "ok" : false, "status" : str.format( "Can not allocate node. Error: %1 ",  Str.String( res.errMsg ) ) }
			end
			
			if( subName )
				
				 return checkSubNode( prgCtx, newNode.pID, cs, subName )
			end
			//.forceInherrit( newNode, parentNode, cs )
			.SetInitialPermissions( prgCtx, newNode, cs )
			return assoc{ "ok" : true, "status" : "", "node" : newNode }
		end
		
		function assoc checkSubNode( object prgCtx, integer parentID, dynamic cs, string subName )
			string	sqlStr = str.format( "select [DataID] from [DTree] where abs(ParentID) = abs(%1) and Deleted = 0 and Name = N'%2'",
										parentID, subName )
			assoc	res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if ( !res.ok )
				return res
			end
			
			dynamic parentFolder
			if( length( res.data ) > 0 )
				parentFolder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID )
				if( isError( parentFolder ) )
					string err = Error.ErrorToString( parentFolder )
					return assoc{ "ok" : false, "status" : err }
				end
				return assoc{ "ok" : true, "status" : "", "node":parentFolder }
			end
			
			dapinode parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), parentID )
			dapinode	newNode, inheritNode = parentNode
			assoc createInfo
			object WebNode = $WebNode.WebNodes.GetItem( 0 )
			object llnode = WebNode.LLNode()
			
			// Allocate the node
			Assoc allocInfo = Assoc.CreateAssoc()
			allocInfo.inheritNode = parentNode
			
			res = llnode.NodeAlloc( parentNode, subName, allocInfo, undefined )
			
			if ( !res.ok )
				return assoc{ "ok" : false, "status" : str.format( "Can not allocate node. Error: %1 ",  Str.String( res.errMsg ) ) }
			end
			
			newNode = res.node
			inheritNode = res.inheritNode
			
			createInfo.InheritNode = inheritNode
			
			// Create the node (finally!)
			res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
			if (!res.ok)
				return assoc{ "ok" : false, "status" : str.format( "Can not allocate node. Error: %1 ",  Str.String( res.errMsg ) ) }
			end
			
			.SetInitialPermissions( prgCtx, newNode, cs )
			return assoc{ "ok" : true, "status" : "", "node" : newNode }
		end
	endscript
	
	function integer getPerformerDepartment( object prgCtx, assoc cs, integer performer = undefined )
		
		//!!!!!!!!!!!!!!!!!!!!
		integer userID = ( performer ) ? performer : prgCtx.fUserID
		string sqlStr = "with recurs( ID, ChildID ) as " + \
						"( " + \
						"select distinct ku.ID, ku.ChildID " + \
						"	from [KUAFChildren] as ku " + \
						"	where ku.ChildID = %1 " + \
						"	union all " + \
						"	select ku.ID, ku.ChildID from [KUAFChildren] as ku " + \
						"	inner join recurs as t on t.ID = ku.ChildID " + \
						") " + \
						" select distinct top 1 k.ID, k.Name from recurs r " + \
						"inner join KUAF k on k.ID = r.ChildID and r.ID = %2"
		integer retGr = undefined
		sqlStr = str.format( sqlStr, userID, cs.UserRoleID )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok && length( res.data ) > 0 )
			retGr = res.data[ 1 ].ID
		end
		return retGr
	end
	
	function integer getUserGroup( object prgCtx, integer depGrID )
		string sqlStr	=	"select ku.ID from KUAFChildren ch " + \
							"inner join KUAF ku on ku.ID = ch.ChildID " +\
							"where ch.ID = %1 and ku.Name like N'%%%Users'"
		sqlStr = str.format( sqlStr, depGrID )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok && length( res.data ) > 0 )
			return res.data[ 1 ].ID
		else
			return -1
		end
	end
	
	function Assoc getUsersOfGroup( object prgCtx, integer groupID )
		Dynamic res
		String sqlStr = "with groups as ( " +
								"select kf.ID from KUAF kf where kf.ID = %1 " +
								"union all " +
								"select kc.ChildID from KUAFChildren kc " +
								"join KUAF kf on kf.ID = kc.ChildID and kf.Type = 1 " +
								"join groups gr on gr.ID = kc.ID ), " +
							"Data(id,name) as ( " +
								"select distinct kf.ID as id, ' ' + IsNull(kf.LastName,'') + ' ' + IsNull(kf.FirstName,'') + ' (' + IsNull(kf.Name,'') + ')' as text from KUAF kf " +    
								"join KUAFChildren kc on kf.ID = kc.ChildID " +
						"where kf.Type = 0 and kc.ID in (select ID from groups)) select * from Data  order by name asc"
		
		sqlStr = Str.format( sqlStr, groupID )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		return res
	end
	
	function Assoc checkNegativeScore( object prgCtx, integer DocID, recarray ns )
		string	whereStr ="",
			sqlStr = "select * from [KPO_PPA_ScoresData] where 1 = 1 " + \
			"and NodeID = %1"
		record rec
		if( length( ns ) > 0 )
			whereStr += " and ( "
		end
		integer i = 0
		for rec in ns
			if( rec.scores )
				if( i > 0 )
					whereStr += " or "
				end
				
				string scores
				dynamic s 
				for s in rec.scores
					scores += str.string( s ) + " "
				end
				
				scores = Str.Trim( scores )
				scores = Str.ReplaceAll( scores, " ", ", " )
				whereStr += str.format( " ( ItemID = %1 and [Value] in ( %2 ) )", rec.ItemID, scores )
				i += 1
			end
		end
		if( length( ns ) > 0 )
			whereStr += " ) "
			sqlStr = sqlStr + whereStr
		end
		sqlStr = str.format( sqlStr, DocID )
		
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return .err( "Error geting negative scores." )
		end
		if( length( res.data ) > 0 )
			return .ok( true )
		else
			return .ok( false )
		end
	end
	
	function Assoc getInitDataForScoreTab( Object prgCtx, dapinode node, integer mapID )
		
		assoc		data = Assoc.CreateAssoc(),
					scoresMapData = $KPOPOSTPREAWARD.Utils.getScoresForNode( prgCtx, node.pID )
		dynamic		scoresMap = undefined
		
		if( scoresMapData.ok )
			scoresMap = scoresMapData.data
		else
			return scoresMapData
		end
		
		data.fWFStatusButtons = {}
		data.scoresMap = ( isDefined( scoresMap ) ) ? scoresMap : {}
		
		assoc WFStatusData = $kpowfextention.WFUtils.getWFStatusData( prgCtx, node.pID, mapID )
		if( WFStatusData.ok && length( WFStatusData.data ) > 0 )
			
			data.fWFStatusData = WFStatusData.data[1]
			data.fWFStatusData.comment = $kpowfextention.WFUtils.getTaskComment( prgCtx, data.fWFStatusData.WorkID, data.fWFStatusData.SubWorkID, data.fWFStatusData.TaskID )
			data.fWFStatusData.commentsHistory = $kpowfextention.WFUtils.getTaskCommentHistory( prgCtx, data.fWFStatusData.WorkID, data.fWFStatusData.SubWorkID, data.fWFStatusData.TaskID )
			assoc buttonsData = $kpowfextention.WFUtils.getActionWFButtons( prgCtx, data.fWFStatusData )
			if( buttonsData.ok )
				data.fWFStatusButtons = buttonsData.data
			end
		else
			data.fWFStatusData = Assoc.CreateAssoc()
		end
		
		assoc cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		boolean isExpeditor = $KPOPostPreAward.Utils.userIsExistInGroup( prgCtx, cs.ExpeditorRoleID, prgCtx.fUSession.fUserID )
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		assoc nodeData = llnode.NodeCategoriesGet( node )
		if( !nodeData.ok )
			return .err( nodeData.errMsg )
		end
		string POAttrValue = Str.Trim( $SSCOMMON.Utils.GetAttributeValueFromCategory(
			nodeData.attrData,
			cs.AttributesCategoryID,
			cs.AgreementTypeAttributeID )[ 1 ] )
		
		boolean readOnly = false
		
		integer _in = Str.Locate( cs.AgreementTypesOnlyExpeditors, POAttrValue )
		
		if( isExpeditor && isUndefined( _in ) )
			readonly = true
		end
		
		data.readonly = readonly
		
		return .ok( data )
	end
	
	function Assoc getScoresMap( Object prgCtx )
		
		string sqlStm = "select ItemID, SectionName, SectionName_Ru, ScoreType from KPO_PPA_ScoresMap"
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
		return res
	end
	
	function dynamic getSAPSettings( Object prgCtx )
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOPOSTPREAWARD', 'SAPSettings' )
		return settings
	end
	
	function Assoc getScoresForNode( Object prgCtx, integer nodeID )
		integer userID = prgCtx.fUserID
		assoc cs = .getCommonSettings( prgCtx )
		if( isUndefined( cs ) )
			return assoc{ "ok" : false, "errMsg" : "Incorrect common settings for module KPOPOSTPREAWARD" }
		end
		string sqlStm =	"select d.[NodeID], m.[ItemID], d.[Value], d.[AttachID], d.[Comments], d.[Actions], m.[SectionName], m.[ScoreType], 0 [isDisabled] from [KPO_PPA_ScoresData] d " + \
						"left join [KPO_PPA_ScoresMap] m on m.ItemID = d.ItemID " + \
						"where d.NodeID = %1  order by m.ItemID asc"
		string sqlStm1 =	"select d.NodeID, m.[ItemID], NULL Value, d.AttachID, d.Comments, d.Actions, m.[SectionName], m.[ScoreType], 0 [isDisabled] from [KPO_PPA_ScoresMap] m " + \ 
							"left join [KPO_PPA_ScoresData] d on m.ItemID= d.ItemID and d.NodeID = %1"
						
		sqlStm = str.format( sqlStm, nodeID )
		sqlStm1 = str.format( sqlStm1, nodeID )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
		if( res.ok && length( res.data ) <= 12 )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm1 )
		end
		
		dynamic r, ug, g
		for r in res.data
			for ug in cs.scoreUGActivities
				if( ug.ItemID == r.ItemID )
					list groups
					for g in ug.groups
						groups = list.setAdd( groups, g.GroupID )
					end
					r.isDisabled = !.userIsExistInGroups( prgCtx, groups, userID )
					break
				end
			end
		end
		return res
	end
	
	function boolean userIsExistInGroups( Object prgCtx, list groupIds, integer userId )
		string sqlStr = "with recurs(ID, ChildID) as " + \
						"( " + \
						"select distinct ku.ID, ku.ChildID " + \
						"	from [KUAFChildren] as ku " + \
						"	where ku.ID in ( %1 ) " + \
						"	union all " + \
						"	select ku.ID, ku.ChildID from [KUAFChildren] as ku " + \
						"	inner join recurs as t on t.ChildID = ku.ID " + \
						") " + \
						"select distinct k.ID, k.Name from recurs r " + \
						"inner join KUAF k on k.ID = r.ChildID and k.Type = 0 and k.ID = %2"
		sqlStr = str.format( sqlStr, Str.Join( groupIds, ", " ), userId )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok && length( res.data ) > 0 )
			return true
		end
		return false
	end
	
	function boolean userIsExistInGroup( Object prgCtx, integer groupId, integer userId )
			
		string sqlStr = "with recurs(ID, ChildID) as " + \
						"( " + \
						"select distinct ku.ID, ku.ChildID " + \
						"	from [KUAFChildren] as ku " + \
						"	where ku.ID = %1 " + \
						"	union all " + \
						"	select ku.ID, ku.ChildID from [KUAFChildren] as ku " + \
						"	inner join recurs as t on t.ChildID = ku.ID " + \
						") " + \
						"select distinct k.ID, k.Name from recurs r " + \
						"inner join KUAF k on k.ID = r.ChildID and k.Type = 0 and k.ID = %2"
		sqlStr = str.format( sqlStr, groupId, userId )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok && length( res.data ) > 0 )
			return true
		end
		return false
	end
	
	function dynamic getNegativeSettings( Object prgCtx )
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'NegativeSettings' )
		if( !isDefined( settings ) )
			settings = .getNegativeSettingsByDefault( prgCtx )
		else
			recarray arraySettings = RecArray.Create( { 'ItemID', 'SectionName', 'scores' } )
			dynamic e
			for e in settings
				RecArray.AddRecord( arraySettings, 
					{	e.ItemID, e.SectionName, 
						( Type( e.scores ) == ListType) ?  e.scores : Str.StringToValue( "{" + e.scores + "}" ) } ) 
			end
			settings = assoc{ "ok" : true, "data" : arraySettings }
		end
		return settings
	end
	
	function dynamic getRequiredSettings( Object prgCtx )
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'RequireSettings' )
		recarray arraySettings
		if( !isDefined( settings ) )
			settings = .getRequiredSettingsByDefault( prgCtx )
			return .ok( settings.data )
		else
			arraySettings = RecArray.Create( { 'ItemID', 'SectionName', 'forComment' , 'forFile' } )
			dynamic e
			for e in settings
				RecArray.AddRecord( arraySettings, 
					{	e.ItemID, e.SectionName, 
						( Type( e.forComment ) == ListType ) ? e.forComment : Str.StringToValue( "{" + e.forComment + "}" ), 
						( Type( e.forFile ) == ListType ) ? e.forFile : Str.StringToValue( "{" + e.forFile + "}" ) } ) 
			end
		end
		return .ok( arraySettings )
	end
	
	function dynamic getNegativeSettingsByDefault( Object prgCtx )
		
		string sqlStm = "select ItemID, SectionName, null scores from KPO_PPA_ScoresMap order by ItemID asc"
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
		return res
	end
	
	function dynamic getRequiredSettingsByDefault( Object prgCtx )
		
		string sqlStm = "select ItemID, SectionName, null forComment, null forFile from KPO_PPA_ScoresMap order by ItemID asc"
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
		return res
	end
	
	function dynamic getUGActivitiesSettingsByDefault( Object prgCtx )
		
		string sqlStm = "select ItemID, SectionName, null groups from KPO_PPA_ScoresMap order by ItemID asc"
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
		return res
	end
	
	function dynamic getCommonSettings( Object prgCtx )
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'CommonSettings' )
		
		settings = ( settings ) ? settings : assoc.createAssoc()
		if( !isFeature( settings, "scoreUGActivities" ) )
			settings.scoreUGActivities = .getUGActivitiesSettingsByDefault( prgCtx ).data
		end
		return settings
	end
	
	function void _testGetVendorFPALFromSAP()
		//object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		//.GetVendorFPALFromSAP(prgCtx, "22/0062")
		//Object	uASession = $sscommon.Utils.getAdminPrgCtx().uSession()
		//dynamic	coData = $LLiApi.UsersPkg.GetUserByLoginName( uASession, "MukhiAl" )
		echo(1)
	end
	
	function Assoc getVendorFPALFromSAP( Object prgCtx, String CNumber )
		
		Dynamic		settings	=	$KPOPOSTPREAWARD.Utils.getSAPSettings( prgCtx )
		if IsUndefined(settings)
			return .err( "Err: Can't read settings" )
		end
		
		assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams(
									prgCtx, settings.SAPSystem,
									"", settings.SAPFM,
									assoc{	settings.InputParamName: assoc{
										"name" : settings.InputParamName,
										"value": CNumber } },
									undefined,
									{	assoc{"value":settings.OutputParamName},
										assoc{"value":settings.OutputParamName2} }
									)//CT_FPAL //EV_CNT_OWNER
		
		if !SAPData.ok
			
			return SAPData 
		end
		
		return SAPData
	end
	
	function Assoc GetUserByLoginName( object prgCtx, string uLogin )
		
		string sqlStr = "select ID from KUAF where upper(Name) = upper(N'%1') and Type = 0"
		sqlStr = str.format( sqlStr, uLogin )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return res
		end
		if( length( res.data ) <= 0 )
			return .err( "User wasn't found by login = " + uLogin )
		end
		dynamic userResult = UAPI.GetUserByID( prgCtx.uSession().fSession , res.data[1].ID )
		if( !isError( userResult ) && length( userResult ) > 0 )
			return .ok( userResult[ 1 ] )
		end
		
		return .err( "Can't gat user definition by login = " + uLogin )
	end
	
	function assoc getUserData( object prgCtx, integer userID )
		assoc data = Assoc.CreateAssoc()
		data = assoc{	"Name" : "                ",
						"Title" : "                ",
						"SignaturePlace" :  "                 "
					}
		if( isUndefined( userID ) || UserID == 0 )
			//return .err( "Undefined node ID" )
			return .ok( data )
		end
		Dynamic user = UAPI.GetUserByID(prgCtx.Usession().fSession, userID )
		if IsError( user )
			return .err( "Get user Error:" + Error.ErrorToString( user ) )
		end
		user = user[ 1 ]
		
		string	n = ( user.FirstName ) ? user.FirstName : "",
				l = ( user.LastName ) ? user.LastName : "",
				m = ( user.MiddleName ) ? user.MiddleName : ""
		string sp = l + ( ( n ) ? n[1] + ". " : "" ) + ( ( m ) ? m[1] + ". " : "" )
		
		data.("userID") = userID
		data.("Name") = str.format( "%1 %2 %3", n, l, m )
		data.("Title") = user.Title
		data.("SignaturePlace") = sp
		return .ok( data )
	end
end
