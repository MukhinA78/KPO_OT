package KPOHR::Utils

public object Utils inherits KPOHR::KpohrRoot
	
	function list getAsignClassifications( Dynamic documentType, assoc settings, DAPINODE node ) 
		list newAsignClassifications
		if ( documentType in { undefined, '', 'S', 'X', 'E' } )
			
			switch documentType
				case 'X'
					newAsignClassifications = settings.personClassificationMap.( 'Expat' )
				end
				case 'E'
					newAsignClassifications = settings.personClassificationMap.( 'Expat' )
				end
				case 'S'
					newAsignClassifications = settings.personClassificationMap.( 'Student' )
				end
				case undefined, ''
					newAsignClassifications = settings.personClassificationMap.( 'National' )
				end
			end
		end	 
		
		if( IsUndefined(newAsignClassifications) || Length( newAsignClassifications ) == 0 )
			newAsignClassifications = { settings.DefaultClassifForMapping }
		end
		if( node.pSubType == 144 ) 
			newAsignClassifications = List.setAdd( newAsignClassifications, settings.DocumentClassifID )
		end
		return newAsignClassifications
	end
	
	function assoc putToClassificationCache( object prgCtx, dynamic value, integer id )
		dynamic objValue = str.valueToString( value )
		string deleteStm = "delete from [KPO_HR_Classification_Cache] where [CacheID] = %1"
		deleteStm = str.format( deleteStm, id )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, deleteStm, true )
		if( res.ok )
			string insertStm = "insert into [KPO_HR_Classification_Cache] ( [CacheID],[CacheValue] ) values ( :A1, :A2 )"
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, insertStm, true, { id, objValue } )
		end
		return res
	end
	
	function assoc getClassificationCache( object prgCtx, integer id )
		string selectStm = "select  * from [KPO_HR_Classification_Cache] where [CacheID] = %1"
		selectStm = str.format( selectStm, id )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, selectStm, true )
		return res
	end
	
	function assoc delClassificationCache( object prgCtx, integer id )
		
		string deleteStm = "delete from [KPO_HR_Classification_Cache] where [CacheID] = %1"
		deleteStm = str.format( deleteStm, id )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, deleteStm, true )
		return res
	end
	
	function assoc getTopUsersAndGroups( object prgCtx, string query = "", integer top = -1 )
		
		Assoc		ret
		
		query = ( query )?query:""
		String		sqlStr =  " select %1 * from ( "
					sqlStr += " select ID as UGID , ISNULL(LastName,'') + ' ' + ISNULL(FirstName,'') + ' (' +ISNULL(Name,'') + ')'  UGName from KUAF " 
					sqlStr += "where (Type = 0 or Type = 1 ) and Deleted = 0 "
					sqlStr += " ) q WHERE upper(UGName) like upper('%%" + query + "%%')"
		if( top > 0 )
			sqlStr = str.format( sqlStr, " top " + Str.ValueToString( top ) )
		else
			sqlStr = str.format( sqlStr, "" )
		end
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( ret.ok )
			RecArray.AddRecord( ret.data, {'@User','@User'} )
			RecArray.AddRecord( ret.data, {'@Public','@Public'} )
			RecArray.AddRecord( ret.data, {'@LineManager','@LineManager'} )
		end
		return ret
	end
	
	function assoc getTopUsersAndGroupsAssoc( object prgCtx, string query = "", integer top = -1 )
		
		Assoc		ret
		
		query = ( query )?query:""
		String		sqlStr =  " select %1 * from ( "
					sqlStr += " select ID as UGID , ISNULL(LastName,'') + ' ' + ISNULL(FirstName,'') + ' (' +ISNULL(Name,'') + ')'  UGName from KUAF " 
					sqlStr += "where (Type = 0 or Type = 1 ) and Deleted = 0 "
					sqlStr += " ) q WHERE upper(UGName) like upper('%%" + query + "%%')"
		if( top > 0 )
			sqlStr = str.format( sqlStr, " top " + Str.ValueToString( top ) )
		else
			sqlStr = str.format( sqlStr, "" )
		end				
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		assoc retAssoc = Assoc.CreateAssoc()
		if( ret.ok )
			integer i
			dynamic item
			for( i = 1; i <= Length( ret.data ); i += 1 )
				item = ret.data[ i ]
				retAssoc.( Str.String( item.UGID ) ) = item.UGName
			end
			retAssoc.('@User') = '@User'
			retAssoc.('@Public') = '@Public'
			retAssoc.('@LineManager') = '@LineManager'
			ret.data = retAssoc
		end
		return ret
	end
	
	function Dynamic GetEmployeeRegisterSettings(  Object prgCtx = $sscommon.Utils.GetAdminPrgCtx() )
		
		assoc checkSettings = $LLIAPI.MemcachedUtil.GetValue( prgCtx, "EmployeeRegisterSettings", "settings" )
		if( checkSettings.found )
			return checkSettings.value
		end
		Assoc	ret, map
		Dynamic	commonSettings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'EmployeeRegister' )
		List	allMappingClassifications
		if( !isDefined( commonSettings ) )
			commonSettings = assoc{
				"ok" : true,
				"allMappingClassifications" : {},
				"AttrBirthDateID" : undefined,
				"AttrDocumentTypeID" : undefined,
				"AttrEmployeeNumberID" : undefined,
				"AttrFirstNameID" : undefined,
				"AttrLastNameID" : undefined,
				"AttrPatronymicID" : undefined,
				"WorkspaceClassifID" : undefined,
				"CategoryID" : undefined,
				"ClassifRows" : {},
				"DefaultClassifForMapping" : undefined,
				"DocTypes" : {},
				"DocumentClassifID" : undefined,
				"EnableRenameDocumentByType" : true,
				"LineManagerService" : "",
				"PermRows" : {},	
				"personClassificationMap" :	Assoc{ 'Expat':{undefined},'National':{undefined},'Student':{undefined}},
				"RenamedtemplatesRows" : {},
				"UserService" : "",
				"UserServiceAcountLogin" : "",
				"UserServiceAcountPassword" : ""
			}
		end
		
		string		sqlStr = "select [Attr_Type] as RenameDocumentType, [Attr_NameTemplate] as RenameValueTemplate from [KPO_HR_E_DocumentTypes]"
		Assoc		renamedTemplatesRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr ) 
		commonSettings.RenamedtemplatesRows = RecArray.Create( {"RenameDocumentType", "RenameValueTemplate" } )
		if( renamedTemplatesRes.ok )
			commonSettings.RenamedtemplatesRows = renamedTemplatesRes.data
		end			
		
		// build classification map
		sqlStr = "select * from [KPO_HR_ClassificationsMapping]"
		
		Assoc	classMappingRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		integer i
		dynamic el
		if( classMappingRes.ok )
			
			for( i = 1; i <= length( classMappingRes.data ); i+=1 )
				el = classMappingRes.data[i]
				if( el.Attr_CSClassification )
					allMappingClassifications = list.setAdd( allMappingClassifications, el.Attr_CSClassification )
				end
				if( !Assoc.IsKey( map, el.Attr_PersonClassification ) )
					map.( el.Attr_PersonClassification ) = {}
				end
				map.( el.Attr_PersonClassification ) = List.setAdd( map.( el.Attr_PersonClassification ), el.Attr_CSClassification )
			end
		end	
		
		commonSettings.allMappingClassifications = allMappingClassifications
		commonSettings.personClassificationMap = map
		ret = commonSettings
		
		Assoc pmr = $KPOHR.Utils.getPermissionsMappingRules( prgCtx )
		if( ret.ok && pmr.ok && Length( pmr.data ) > 0 )
			ret.PermRows = pmr.data
		end
		assoc permsObject
		// indexing permission rows<<
		for( i = 1; i <= length( pmr.data ); i+=1 )
			el = pmr.data[ i ]
			if( !isFeature( permsObject, el.Perm_Classif ) )
				permsObject.( el.Perm_Classif ) = assoc{}
			end
			if( !isFeature( permsObject.( el.Perm_Classif ) , el.Perm_DocType ) )
				permsObject.( el.Perm_Classif ).( el.Perm_DocType ) = assoc{}
			end
			if( !isFeature( permsObject.( el.Perm_Classif ).( el.Perm_DocType ), el.Perm_Group ) )
				permsObject.( el.Perm_Classif ).( el.Perm_DocType ).(  el.Perm_Group ) = assoc{}
			end
			permsObject.( el.Perm_Classif ).( el.Perm_DocType ).(  el.Perm_Group ) = assoc{"Perm_Perm":el.Perm_Perm}
		end
		//>>
		ret.permsObject = permsObject
		$LLIAPI.MemcachedUtil.SetValue( prgCtx, "EmployeeRegisterSettings", "settings", ret, 600 )
		return ret 
	end
	
	function Dynamic GetPersonnelRegisterSettings( Object prgCtx = $sscommon.Utils.GetAdminPrgCtx() )
		
		assoc checkSettings = $LLIAPI.MemcachedUtil.GetValue( prgCtx, "PersonnelRegisterSettings", "settings" )
		if( checkSettings.found )
			return checkSettings.value
		end
		Assoc	ret, map
		Dynamic 	commonSettings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'PersonnelRegister' )
		List	allMappingClassifications
		if( !commonSettings )
			return Error.Define( 100001, "Incorrect settings" )
		else
			commonSettings.ok = true
			string sqlStr = "select [Attr_Type] as RenameDocumentType, [Attr_NameTemplate] as RenameValueTemplate from [KPO_HR_DocumentTypes]"
			Assoc 		renamedTemplatesRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr ) 
			commonSettings.RenamedtemplatesRows = RecArray.Create( {"RenameDocumentType", "RenameValueTemplate" } )
			if( renamedTemplatesRes.ok )
				commonSettings.RenamedtemplatesRows = renamedTemplatesRes.data
			end			
			// build classification map
			sqlStr = "select * from [KPO_HR_ClassificationsMapping]"
			
			Assoc	classMappingRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			integer i
			if( classMappingRes.ok )
				dynamic el
				for( i = 1; i <= length( classMappingRes.data ); i+=1 )
					el = classMappingRes.data[i]
					if( el.Attr_CSClassification )
						allMappingClassifications = list.setAdd( allMappingClassifications, el.Attr_CSClassification )
					end
					if( !Assoc.IsKey( map, el.Attr_PersonClassification ) )
						map.( el.Attr_PersonClassification ) = {}
					end
					map.( el.Attr_PersonClassification ) = List.setAdd( map.( el.Attr_PersonClassification ), el.Attr_CSClassification )
				end
			end	
		end
		commonSettings.allMappingClassifications = allMappingClassifications
		commonSettings.personClassificationMap = map
		ret = commonSettings
		
		Assoc pmr = $KPOHR.Utils.getPermissionsMappingRules( prgCtx )
		if( ret.ok && pmr.ok && Length( pmr.data ) > 0 )
			ret.PermRows = pmr.data
		end
		$LLIAPI.MemcachedUtil.SetValue( prgCtx, "PersonnelRegisterSettings", "settings", ret )
		return ret 
	end
	
	script runSynchronizationAgent
		function Assoc runSynchronizationAgent( Object prgCtx, Integer agentID )
			Assoc ret = Assoc{ "ok":true, "errMsg": "" }
			// common module settings
			Dynamic 	commonSettings = .GetPersonnelRegisterSettings( prgCtx )
			// agent settings
			Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'SynchronizationAgentSettings' )
			if( !settings || !commonSettings )
				return Assoc{ "ok":false, "errMsg": "Incorrect settings." }
			end
			List typesList = {}
			dynamic s
			for s in settings.templates
				if( s.value )
					typesList=list.setAdd( typesList, s.value )
				end
			end
			
			// We try get data for Synchrinisation
			// Read the dictionary ("HR Person") and compare them with Binders of folder "Personel register"
			// if in dictionary exists record for which no record of folder "Personel register"
			// then such a record ( in folder "Personel register" ) need be create
			string	sqlStr	=	"CREATE TABLE #tmp " +
							" ( " +
							" 	DataID bigint, " +
							" 	Name NVARCHAR(1024), " +
							" 	Attr_RecordID bigint ) " +
							" INSERT INTO #tmp (DataID, Name, Attr_RecordID ) " +
							" 		select dt.DataID, dt.Name, la.ValInt PersonValue from DTreeCore dt " + 
							" 				left join LLAttrData la on la.ID = dt.DataID and dt.VersionNum = la.VerNum and la.AttrID = %1 and la.DefID = %2 " +
							//" 				where dt.ParentID=%3 and dt.SubType=31066 and ( dt.OwnerID != %4 or -dt.OwnerID != %4 ) " +
							" 				where dt.ParentID=%3 and dt.SubType=31066 and ( dt.Deleted != %4 ) " +
							" select cast(hp.Attr_RecordID as nvarchar(16)) as Attr_StrRecordID, * from KPO_HR_Persons_Main hp " +
							" left join #tmp t on t.Attr_RecordID= hp.Attr_RecordID " +
							" where (1=1) " +
							" 	  and t.Attr_RecordID is null " +
							//" 	  and ( hp.Attr_AbsenceType = N'EA' or hp.Attr_ContractType = N'PC' ) and hp.showInAttr = 1 " +
							" 	  and hp.Attr_Classification in  ( %5 )" +
							" drop table #tmp;"			 
			
			string ls = "'" + str.join( typesList, ''',''') + "'"
			//sqlStr = str.format(sqlStr, commonSettings.AttrPersonID, commonSettings.CategoryID, settings.personsFolderID, recycleBinVolume, ls )
			sqlStr = str.format(sqlStr, commonSettings.AttrPersonID, commonSettings.CategoryID, settings.personsFolderID, 1, ls )
			
			Assoc 		syncDataRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			RecArray	syncData
			
			if(syncDataRes.ok && Length( syncDataRes.data )>1 && Length( syncDataRes.data[2] )>0 )	
				syncData = syncDataRes.data[2]
			else
				return Assoc{ "ok":false, "errMsg": "No data to sync." }
			end
			// Data for synchrinisation was successfully get . Continue.
			// build map for template Type
			Dynamic person
			for person in syncData
				.createBinderByRecord( prgCtx, person, commonSettings, settings )
			end
			
			// !! for test !!
			// There is create only the last "Binder" from the necessary
			/*
			obj = CreateBinder(	prgCtx, 
								templateID, 
								str.stringToValue( settings.personsFolderID ), 
								( newNodeName ) ? newNodeName : "("+str.string( person.Attr_RecordID)+") "+person.Attr_FullName+"_"+person.Attr_ContractType,
								person.Attr_RecordID,
								settings, 
								commonSettings )
								*/
			return ret
		end
	endscript
	
	function Assoc CreateEmployeeByXMLData(Object prgCtx, Integer templateID, Integer ParentID, String newName, assoc attrsForUpdate, Assoc settings )
		
		Assoc templateClassification, templateCategories, createInfo, status	
		DAPINODE parentNode, templateNode
		Dynamic  classf
		DAPISESSION	dSession = prgCtx.Dsession().fSession
		Object llNodeTemplate
		
		Dynamic erSettings = .GetEmployeeRegisterSettings()
		parentNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, ParentID )
		if IsError( parentNode )
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: parent node not found' }
		end	
		
		templateNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, templateID )
		if IsError( templateNode ) 
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: template node not found' }
		end	
		

		llNodeTemplate = $LLIAPI.LLNodeSubsystem.GetItem( templateNode.pSubType )
		templateClassification = $DOCTEMPLATES.Util.GetClassifications( prgCtx, templateNode, true ) 
		
		if !templateClassification.ok
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: ' + templateClassification.ErrMsg }
		end
		
		templateCategories = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, templateNode, true ) 
		
		if !templateCategories.ok
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: ' + templateCategories.ErrMsg }
		end
		
		if Length(Str.Trim(newname)) == 0
			newname = templateNode.pName
		end
		
		status = llNodeTemplate.NodeAlloc( parentNode, newName )
		if !( status.ok )
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: ' + status.ErrMsg }
		end
		
		// add additional option to node
		// <<
		DAPINODE statusNode = status.Node
		
		Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, templateNode.pID )
		assoc _name = assoc{	"fullname" : newName,
								"mlNames" : assoc{ 
							   	},
							   	"name" : newName,
							   	"nameFormat" : ":name:", 
							   	"ok":true }
		
		Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, templateNode.pID )
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			Dynamic l
			for l in Assoc.Keys( multilingualName.names )
				_name.mlNames.( l ) = newName
			end	
		else
			_name.mlNames.( "en" ) = newName 
		end
		
		assoc pExtName = Assoc.Copy( templateNode.pExtendedData ) 
		pExtName.name = _name 
		statusNode.pExtendedData = pExtName
		// >>
		
		createInfo.AttrDataObj = templateCategories.AttrData
		// fill required data
		if( !isFeature( createInfo, 'request') )
			createInfo.request = Assoc.CreateAssoc()
			createInfo.request.Document1Create = Assoc.CreateAssoc()
		end
		createInfo.request.Document1Create.parentid = ParentID
		createInfo.request.Document1Create.templateid = templateID 
		//createInfo.request.Document1Create.classid = xxx
		createInfo.request.objType = 848
		createInfo.request.categoryFrame = createInfo.AttrDataObj
		createInfo.request.IS_EARLY_SCENARIO = 'true'
		createInfo.request.reference_type = str.string( erSettings.EmployeeReferenceTypeID )
		Dynamic at, v
		if( isFeature( createInfo.AttrDataObj, 'fData') )
			for at in Assoc.keys( createInfo.AttrDataObj.fData )
				if( isFeature( attrsForUpdate, at[1] ) )
					for v in createInfo.AttrDataObj.fData.( at ).Values[1]
						
						if( isFeature( attrsForUpdate.( at[1] ), v.ID ) )
							v.Values = attrsForUpdate.( at[1] ).( v.ID )
						end
					end
					break
				end
			end
		end
		//
		status = llNodeTemplate.NodeCreate( statusNode, parentNode, createInfo, FALSE, Undefined )
		
		if ( !status.ok )
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: ' + status.ErrMsg }
		end
		// Set Multy dictionary value
		list updatingCategories = Assoc.keys( attrsForUpdate )
		integer ii = 1
		list cats = Assoc.keys( createInfo.AttrDataObj.fData )
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem( status.Node.pSubType )
		assoc nodeData = llnode.NodeCategoriesGet( status.Node )
		if( nodeData.ok )
			
			assoc attrData = nodeData.AttrData.fData
			assoc attrsDefData = nodeData.AttrData.fDefinitions
			for( ii = 1; ii <= Length(cats); ii+=1 )
				if( cats[ ii ][ 1 ] in updatingCategories )
					list keyAttrs = Assoc.keys( attrsForUpdate.( cats[ ii ][ 1 ] ) )
					integer jj
					for( jj = 1; jj <= Length( keyAttrs ); jj+=1 )
						dynamic aID = keyAttrs[ jj ]
						dynamic vv = attrData.( cats[ ii ] ).Values[ 1 ].( aID ).Values[1] 
						list defs = attrsDefData.( cats[ ii ] ).children
						integer kk, aType
						for ( kk = 1; kk<=Length( defs ); kk+=1 )
							if( defs[kk].ID == aID )
								aType = defs[kk].Type
								break
							end
						end
						switch aType
							case 620
								$KPODICTIONARIES.MultyUtils.updateValue( prgCtx, vv, attrsForUpdate.( cats[ ii ][ 1 ] ).( aID ) )
							end
						end
					end
				end
			end
		end
		
		/*
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			Assoc newNames
			Dynamic l
			for l in Assoc.Keys( multilingualName.names )
				newNames.( l ) = newName
		    end
		    llNodeTemplate.NodeRename( status.node, newNames )
		else
			llNodeTemplate.NodeRename( status.node, newName )
		end
		*/
		//
		for classf in templateClassification.data
			
			$DOCTEMPLATES.Util.SetClassification( prgCtx, status.node, classf, false ) 
			if( classf.pID == settings.data.EmployeeClassifID )	
				$Classification.ClassificationUtils.UpdateInheritFlag( prgCtx, {classf.pID}, Math.Abs( status.node.pID ), 0 ) 
			end
		end
		
		return assoc{ "ok": true, "errMsg": "", "node": status.node, "nodeId": status.node.pID }
	end
	
	function Assoc CreateEmployeeWS(Object prgCtx, Integer templateID, Integer ParentID, String newName, Assoc values, Assoc settings )
				
		Assoc templateClassification, templateCategories, createInfo, status	
		DAPINODE parentNode, templateNode
		Dynamic  classf
		DAPISESSION	dSession = prgCtx.Dsession().fSession
		Object llNodeTemplate
		
		Dynamic erSettings = .GetEmployeeRegisterSettings()
		parentNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, ParentID )
		if IsError( parentNode )
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: parent node not found' }
		end	
		
		templateNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, templateID )
		if IsError( templateNode ) 
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: template node not found' }
		end
		
		llNodeTemplate = $LLIAPI.LLNodeSubsystem.GetItem( templateNode.pSubType )
		templateClassification = $DOCTEMPLATES.Util.GetClassifications( prgCtx, templateNode, true ) 
		
		if !templateClassification.ok
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: ' + templateClassification.ErrMsg }
		end
		
		templateCategories = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, templateNode, true ) 
		
		if !templateCategories.ok
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: ' + templateCategories.ErrMsg }
		end
		
		if Length(Str.Trim(newname)) == 0
			newname = templateNode.pName
		end
		
		status = llNodeTemplate.NodeAlloc( parentNode, newName )
		if !( status.ok )
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: ' + status.ErrMsg }
		end
		
		// add additional option to node
		// <<
		DAPINODE statusNode = status.Node
		
		Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, templateNode.pID )
		assoc _name = assoc{	"fullname" : newName,
								"mlNames" : assoc{ 
								},
								"name" : newName,
								"nameFormat" : ":name:", 
								"ok":true }
		
		Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, templateNode.pID )			
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			Dynamic l
			for l in Assoc.Keys( multilingualName.names )
				_name.mlNames.( l ) = newName
		    end	
		else
			_name.mlNames.( "en" ) = newName 
		end
		
		assoc pExtName = Assoc.Copy( templateNode.pExtendedData ) 
		pExtName.name = _name 
		statusNode.pExtendedData = pExtName
		// >>
		
		createInfo.AttrDataObj = templateCategories.AttrData
		// fill required data
		if( !isFeature( createInfo, 'request') )
			createInfo.request = Assoc.CreateAssoc()
			createInfo.request.Document1Create = Assoc.CreateAssoc()
		end
		createInfo.request.Document1Create.parentid = ParentID
		createInfo.request.Document1Create.templateid = templateID 
		//createInfo.request.Document1Create.classid = xxx
		createInfo.request.objType = 848
		createInfo.request.categoryFrame = createInfo.AttrDataObj
		createInfo.request.IS_EARLY_SCENARIO = 'true'
		createInfo.request.reference_type = str.string( erSettings.EmployeeReferenceTypeID )
		Dynamic at, v
		// required fields we need to set on creation: Last Name, First Name, Date Of Birth
		// if they are not defined in database fields correctly, we parse full name field
		if( isFeature( createInfo.AttrDataObj, 'fData') )
			for at in Assoc.keys( createInfo.AttrDataObj.fData )
				if( at[1]== settings.data.dstCategoryID )
					for v in createInfo.AttrDataObj.fData.( at ).Values[1]
						if( v.ID == settings.data.dstFirstNameAttrID )
							v.Values = { ( isFeature(values,'firstName') ) ? values.firstName : '' }
						end
						if( v.ID == settings.data.dstLastNameAttrID )
							v.Values = { ( isFeature(values,'lastName') ) ? values.lastName : '' }
						end
						
						if( v.ID == settings.data.dstPatronymicAttrID )
							v.Values = { ( isFeature(values,'patronymic') ) ? values.patronymic : '' }
						end
						/*
						if( v.ID == settings.data.dstEmployeeNumberAttrID )
							v.Values = { ( isFeature(values,'employeeNumber') ) ? values.employeeNumber : undefined }
						end
						 */
						if(  v.ID == ersettings.AttrDateOfBirthID )
							v.Values = { ( isFeature(values,'dateOfBirth') ) ? values.dateOfBirth : Date.StringToDate("01.01.1900", "%d.%m.%Y") } 
						end
					end
					break
				end
			end
		end
		//
		status = llNodeTemplate.NodeCreate( statusNode, parentNode, createInfo, FALSE, Undefined ) 
		
		if ( !status.ok )
			return assoc{ "ok":false, "errMsg": 'CreateWorkspace: ' + status.ErrMsg }
		end
		/*
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			Assoc newNames
			Dynamic l
			for l in Assoc.Keys( multilingualName.names )
				newNames.( l ) = newName
			end
			llNodeTemplate.NodeRename( status.node, newNames )
		else
			llNodeTemplate.NodeRename( status.node, newName )
		end
		*/
		//
		for classf in templateClassification.data
			
			$DOCTEMPLATES.Util.SetClassification( prgCtx, status.node, classf, false ) 
			if( classf.pID == settings.data.EmployeeClassifID )	
				$Classification.ClassificationUtils.UpdateInheritFlag( prgCtx, {classf.pID}, Math.Abs( status.node.pID ), 0 ) 
			end
		end
		
		return assoc{ "ok": true, "errMsg": "", "node": status.node, "nodeId": status.node.pID }
	end
	
	function Assoc CreateBinder(Object prgCtx, Integer templateID, Integer ParentID, String newName, Assoc values, Assoc settings, Assoc commonSettings )
			
			Assoc retval
			DAPINODE binderVolNode, templateNode
			
			Boolean ok = True
			String errMsg = ""
			retval.compoundNode = Undefined
			
			Assoc	 templateClassification,	templateCategories, createInfo, status
			Dynamic  classf
			DAPISESSION	dSession = prgCtx.Dsession().fSession
			Object llNodeTemplate
			
			binderVolNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, ParentID )
			if !IsError( binderVolNode )
				
				templateNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, templateID )
				if IsNotError( templateNode )
					
					llNodeTemplate = $LLIAPI.LLNodeSubsystem.GetItem( templateNode.pSubType )
					templateClassification = $DOCTEMPLATES.Util.GetClassifications( prgCtx, templateNode, TRUE )
					
					if !templateClassification.ok
						errMsg = 'CreateBinder: ' + templateClassification.ErrMsg
						ok = FALSE
					end
					
					templateCategories = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, templateNode, TRUE )
					
					if !templateCategories.ok
						errMsg = 'CreateBinder: ' + templateCategories.ErrMsg
						ok = FALSE
					end
					
					if ok
						if Length(Str.Trim(newname)) == 0
							newname = templateNode.pName
						end
						//---------------
						/*
						Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, binderVolNode.pID )
						Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, binderVolNode.pID )			
						Assoc checkVal
						if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
							Assoc newNames
							Dynamic l
							for l in Assoc.Keys( multilingualName.names )
								String n = multilingualName.names.( l )
						    	newNames.( l ) = newname
						    end				    
						   
						    status = llNodeTemplate.NodeAlloc( binderVolNode, newNames )
						else
							
							status = llNodeTemplate.NodeAlloc( binderVolNode, newName )
						end		
						//---------------
						*/
						status = llNodeTemplate.NodeAlloc( binderVolNode, newName )
						if !( status.ok )
							errMsg = 'CreateBinder: ' + status.ErrMsg
							ok = FALSE
						else
							// add additional option to node
							// <<
							DAPINODE statusNode = status.Node
							
							Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, templateNode.pID )
							assoc _name = assoc{	"fullname" : newName,
													"mlNames" : assoc{
															//"en" : "tmpName",
															//"ru_RU" : newName
													},
													"name" : newName,
													"nameFormat" : ":name:",
													"ok":true }
							
							Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, templateNode.pID )			
							if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
								Dynamic l
								for l in Assoc.Keys( multilingualName.names )
									_name.mlNames.( l ) = newName
								end	
							else
								_name.mlNames.( "en" ) = newName
							end
							
							assoc pExtName = Assoc.Copy( templateNode.pExtendedData )
							pExtName.name = _name
							statusNode.pExtendedData = pExtName
							// >>
							createInfo.AttrDataObj = templateCategories.AttrData
							
							// fill required data
							if( !isFeature( createInfo, 'request') )
								createInfo.request = Assoc.CreateAssoc()
								createInfo.request.Document1Create = Assoc.CreateAssoc()
							end
							createInfo.request.Document1Create.parentid = ParentID
							createInfo.request.Document1Create.templateid = templateID 
							createInfo.request.Document1Create.classid = commonSettings.BinderClassifID
							createInfo.request.objType = 31066
							createInfo.request.categoryFrame = createInfo.AttrDataObj
							Dynamic at, v
							for at in Assoc.keys( createInfo.AttrDataObj.fData )
								if( at[1]== commonSettings.CategoryID )
									for v in createInfo.AttrDataObj.fData.( at ).Values[1]
										if( v.ID == commonsettings.AttrPersonID )
											v.Values = { values.personAttrValue }
										end
										if( v.ID == commonsettings.AttrDocumentTypeID )
											v.Values = { settings.documentTypeValue }
										end
										/*
										if( v.ID == commonsettings.AttrBirthDateID ) 
											v.Values = { values.attrBirthDateValue }
										end
										*/
									end
									break
								end
							end
							//
							status = llNodeTemplate.NodeCreate( statusNode, binderVolNode, createInfo, FALSE, Undefined ) 
							
							if ( status.ok )
								//llNodeTemplate.NodeRename( status.node, newName )
								//Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, status.node.pID )
								//Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, status.node.pID )			
								if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
									Assoc newNames
									Dynamic l
									for l in Assoc.Keys( multilingualName.names )
										newNames.( l ) = newName
									end
									llNodeTemplate.NodeRename( status.node, newNames )
								else
									llNodeTemplate.NodeRename( status.node, newName )
								end
								//
								for classf in templateClassification.data
									$DOCTEMPLATES.Util.SetClassification( prgCtx, status.node, classf, FALSE )
								end
								retval.node = status.node
								retval.nodeId = status.node.pID
							else
								errMsg = 'Binder: ' + status.ErrMsg
								ok = FALSE
							end
						end
					end	
				else
					errMsg = 'CreateBinder: template node not found'
					ok = FALSE
				end
			else
				ok = FALSE
				errMsg = 'CreateBinder: parent node not found'
			end
			
			retval.ok = ok
			retval.errMsg = errMsg
			
			return retval
		end
	
	function assoc createBinderByRecord( object prgCtx, record person, dynamic commonSettings, dynamic settings )
		
		// Data for synchrinisation was successfully get . Continue.
		// build map for template Type
		Dynamic template
		Assoc map
		for template in settings.templates
			map.( template.value ) = template.templateID
		end
		
		Integer	personAttrValue, templateID
		String	contractTypeValue, newNodeName
		//dynamic attrBirthDateValue
		//<< There is no clear meaning. But it is so. Otherwise, problems with the data type for the Record_ID field.
		String sV = str.valueToString( person.Attr_StrRecordID )
		if(sV[1] == '''') 
			personAttrValue = Str.StringToValue(sV[2:Length(sV)-1])
		else
			personAttrValue = Str.StringToValue(sV)
		end
		//>>
		contractTypeValue = ( Str.Trim( person.Attr_Classification ) && Str.Trim( person.Attr_Classification ) != 'NULL' ) ? Str.Trim( person.Attr_Classification ) : "National"
		//attrBirthDateValue = person.Attr_BirthDate
		if( isFeature( map, contractTypeValue ) )
			if( isFeature( map, contractTypeValue ) )
				templateID = str.stringToValue( map.( contractTypeValue ) )
			else
				return assoc{"ok": false, "errMsg":str.format( "Temlate for classification '%1' is't specified in agent settings", contractTypeValue ) }
			end
		end
		if( templateID )
		
			// Generate new binder name <<
			// Perhaps the block is not needed. 
			// Nodes should be renamed in  "callback's functions". 
			// But testing has shown that this is not always the case.
			//
			// PS: Perhaps this is related to the problems described above. "Data type for (Att_RecordID)"
			string sqlGetType = "select Attr_Type from KPO_HR_DocumentTypes where Attr_RecordID = %1"
			sqlGetType = str.format( sqlGetType, settings.documentTypeValue )
			Dynamic typeData = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetType)
			if( typeData.ok && Length( typeData.data ) > 0 )
				string currentDocType = typeData.data[1].Attr_Type
				Dynamic iterDocType
				String templateNewName
				if( isFeature( commonSettings, 'RenamedtemplatesRows' ) )
					for iterDocType in commonSettings.RenamedtemplatesRows
						if( iterDocType.RenameDocumentType == currentDocType )
							templateNewName = iterDocType.RenameValueTemplate
							break
						end
					end
				end 
				if( templateNewName )
					List namesegments = .parseNameTemplate( templateNewName )
					Dynamic	segment
					integer i = 1
					
					DAPINODE templateNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, templateID ) 
					Dynamic templateCategories 
					if IsNotError( templateNode )
						templateCategories = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, templateNode, TRUE )
					end
					Dynamic cat, v
					for cat in Assoc.keys( templateCategories.attrData.fData )
						if( Isdefined(cat) and cat[1] == commonSettings.CategoryID )
							for v in templateCategories.attrData.fData.( cat ).Values[1]
								if( v.ID == commonsettings.AttrPersonID )
									v.Values = { personAttrValue }
								end
								if( v.ID == commonsettings.AttrDocumentTypeID )
									v.Values = { settings.documentTypeValue }
								end
							end
							break
						end
					end
					
					for segment in namesegments
						if( segment.type == 'attribute' )
							namesegments[i] = .getAttrValue( prgCtx, templateCategories.attrData, segment, cat )
						end
						i+=1
					end
					newNodeName = ''
					for segment in namesegments	
						newNodeName += segment.resValue
					end
				end
			end 
			
			// Generate new binder name >>
			
			return .CreateBinder( prgCtx,
				templateID, 
				str.stringToValue( settings.personsFolderID ), 
				( newNodeName ) ? newNodeName : "("+str.string( person.Attr_RecordID)+") "+person.Attr_FullName+"_"+person.Attr_ContractType,
				Assoc{/*"attrBirthDateValue":attrBirthDateValue, */ "personAttrValue": personAttrValue},
				settings, 
				commonSettings )
		end
		return assoc{"ok": false}
	end
	
	script doRenameEmployee
		
		function Assoc doRenameEmployee( \
			
			object		prgCtx, \
			DAPINODE	node, \
			Dynamic		attrData, \
			dynamic		settings, \
			Integer		templateid = undefined )
			
			Boolean		ok	= true
			Dynamic 	cat, apiError, docTypeAttrdef
			List		categories = Assoc.keys( attrData.fDefinitions )
			
			String		errMsg
			
			integer		employeeCatID, 
						workspaceClassifID,
						documentClassifID,  
						docTypeAttrId
			dynamic		docTypeAttrValue
			
			if 	IsNotError( settings  ) \
				&& IsDefined( settings ) \
				&& isfeature( settings, 'EnableRenameDocumentByType' ) \
				&& !settings.EnableRenameDocumentByType
				
				return returnexec(true, errMsg, apiError )
			end
			
			if IsNotError( settings  ) && IsDefined( settings ) 
				
				documentClassifID = settings.documentClassifID
				employeeCatID = settings.CategoryID
				workspaceClassifID = settings.WorkspaceClassifID
				docTypeAttrId = settings.AttrDocumentTypeID
				if( employeeCatID <= 0 || workspaceClassifID <= 0 )
					errMsg = 'Incorrect settings for HR module. ( ''staffDocumentProfileID'' or ''binderClassifID'' no fill)'
					return returnexec(false, errMsg, apiError )
				end
			else
				errMsg = 'Can''t get settings for HR module.'
				return returnexec(false, errMsg, apiError )
			end
			
			ok = getRenameAccept( prgCtx, workspaceClassifID, documentClassifID, templateid, node )
			
			if( !ok )
				return returnexec(true, errMsg, apiError )
			end
			
			// Check category.
			assoc docTypeAttrData = getDocTypeAttribute( categories, employeeCatID, docTypeAttrId, attrData)
			ok = docTypeAttrData.ok
			docTypeAttrValue = docTypeAttrData.docTypeAttrValue
			docTypeAttrdef = docTypeAttrData.docTypeAttrdef
			cat = docTypeAttrData.cat 
			
			if( !ok )
				return returnexec(true, errMsg, apiError )
			end
			
			// validation successfuly complite. Do rename node.
			string	currentDocType, sqlGetDocType = 'select * from [%1] where [%2] = %3'
			
			sqlGetDocType = str.format( sqlGetDocType, docTypeAttrdef.DictionaryTableName, docTypeAttrdef.CurrentPrimaryKey, docTypeAttrValue )
			Assoc docTypeData = $SSCommon.Utils.execSQL( prgCtx, this, sqlGetDocType )		
			
			if( !( docTypeData.ok && Length( docTypeData.data ) > 0 ) )
				
				return returnexec(true, errMsg, apiError )
			end
			
			currentDocType = docTypeData.data[1].Attr_Type
			Dynamic iterDocType
			String templateNewName
			if( isFeature( settings, 'RenamedtemplatesRows' ) )
				ok = false
				for iterDocType in settings.RenamedtemplatesRows
					if( iterDocType.RenameDocumentType == currentDocType )
						ok = true
						templateNewName = iterDocType.RenameValueTemplate
						break
					end
				end
			else
				return returnexec(true, errMsg, apiError )
			end 
			
			if( !isDefined( templateNewName ) || templateNewName == '' )
				return returnexec(true, errMsg, apiError )
			end
			
			List namesegments = .parseNameTemplate( templateNewName )
			Dynamic	segment
			integer i = 1
			for segment in namesegments	
				if( segment.type == 'attribute' )
					namesegments[i] = .getAttrValue( prgCtx, attrData, segment, cat )
				end
				i+=1
			end
			String newNodeName = ''
			for segment in namesegments	
				newNodeName += segment.resValue
			end 
			
			newNodeName = Str.ReplaceAll( newNodeName, ':','_')
			Dynamic l
			Assoc extendedData, nodeRetInfo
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
			if( isDefined( templateid ) )
				// Only create Action
				extendedData = node.pExtendedData 
				nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
				extendedData.name = _name
				
				Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
				if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
					
					for l in Assoc.Keys( multilingualName.names )
						extendedData.name.mlNames.( l ) = node.pNAME
				    end	
				else
					extendedData.name.mlNames.( "en" ) = node.pNAME
				end
				node.pExtendedData = extendedData
			end	
					
			if( newNodeName ) // && node.pNAME != newNodeName )
			
				string sqlStr = Str.format( "select * from DTree where Name = N'%1' and (abs(ParentID) = abs(%2)) and SubType = 144", newNodeName, node.pPARENTID )
				Dynamic chNameData = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
				if( chNameData.ok && Length( chNameData.data ) > 0 )
					newNodeName += "_" + str.string( node.pID )
				end
				
				Object llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
				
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
			
			return returnexec( true, errMsg, apiError )
		end
		
		function assoc getDocTypeAttribute( list categories, integer employeeCatID, integer docTypeAttrId, object attrData)
			boolean ok = false
			dynamic child, cat, docTypeAttrValue, docTypeAttrdef
			for cat in categories
				if( Isdefined(cat) and cat[1] == employeeCatID )
					ok = true
					docTypeAttrValue = attrData.fData.( cat ).Values[1].( docTypeAttrId ).values[1]
					for child in attrData.fDefinitions.( cat ).children
						if( child.ID == docTypeAttrId )
							docTypeAttrdef = child
							break
						end
					end
					break
				end
			end
			return assoc{ "ok" : ok, "cat" : cat, "docTypeAttrValue" : docTypeAttrValue, "docTypeAttrdef" : docTypeAttrdef }
		end
		
		function boolean getRenameAccept( object prgCtx, integer workspaceClassifID, integer documentClassifID, integer templateid, DAPINODE node )
			boolean ok = false
			dynamic cl, nodeClases = $Doctemplates.Util.GetClassifications( prgCtx, node, TRUE )
			if ( ( ( nodeClases.ok && Length( nodeClases.data ) == 0 ) || !nodeClases.ok ) && templateid )
				nodeClases = $Doctemplates.Util.GetClassifications( prgCtx, DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, templateid ), TRUE )
			end
			if ( nodeClases.ok )
				for cl in nodeClases.data
					if ( cl.pID == workspaceClassifID || cl.pID == documentClassifID)
						ok = true
						break
					end
				end
			end 
			
			if ( !ok )
				DAPINODE pNode =  DAPI.GetNodeByID( prgCtx.DSession().fSession, math.abs(node.pPARENTID) )
				if( isNotError( pNode) )
					if( node.pSubType == 144 && pNode.pSubType == 848 )
						ok = true
					end
				end 
			end
			return ok
		end
		
		function returnexec( boolean ok, string errMsg, string apiError )
			return Assoc{"ok":ok, "errMsg":errMsg, "apiError":apiError}
		end
	endscript
	
	script doRename
		function Assoc doRename( \
			DAPINODE	node, \
			Dynamic		attrData, \
			Integer		templateid = undefined )
			
			Boolean		ok		= true
			Object 		prgCtx	= $cmbase.Utils.GetAdminPrgCtx()
			Dynamic		nodeClases, cl, cat, apiError
			List		categories = Assoc.keys( attrData.fDefinitions )
			
			String		errMsg
			
			integer	staffDocumentProfileID,
					binderClassifID,
					documentClassifID,
					docTypeAttrId, 
					docTypeAttrValue
			Dynamic docTypeAttrdef, 
					child,
					kpoHRSettings = .GetPersonnelRegisterSettings( prgCtx )
			
			if 	IsNotError( kpoHRSettings  ) \
				&& IsDefined( kpoHRSettings ) \
				&& isfeature( kpoHRSettings, 'EnableRenameDocumentByType' ) \
				&& !kpoHRSettings.EnableRenameDocumentByType
				
				return returnexec(true, errMsg, apiError )
			end
			
			if IsNotError( kpoHRSettings  ) \
				&& IsDefined( kpoHRSettings ) 
				
				documentClassifID = kpoHRSettings.documentClassifID
				staffDocumentProfileID = kpoHRSettings.CategoryID
				binderClassifID = kpoHRSettings.BinderClassifID
				docTypeAttrId = kpoHRSettings.AttrDocumentTypeID
				if( staffDocumentProfileID <= 0 || binderClassifID <= 0 )
					errMsg = 'Incorrect settings for HR module. ( ''staffDocumentProfileID'' or ''binderClassifID'' no fill)'
					return returnexec(false, errMsg, apiError )
				end
			else
				errMsg = 'Can''t get settings for HR module.'
				return returnexec(false, errMsg, apiError )
			end
			
			// Get node classifications and categories
			ok = false
			nodeClases = $Doctemplates.Util.GetClassifications( prgCtx, node, TRUE )
			if ( ( ( nodeClases.ok && Length( nodeClases.data ) == 0 ) || !nodeClases.ok ) && templateid )
				nodeClases = $Doctemplates.Util.GetClassifications( prgCtx, DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, templateid ), TRUE )
			end
			if ( nodeClases.ok )
				for cl in nodeClases.data
					if ( cl.pID == binderClassifID || cl.pID == documentClassifID)
						ok = true
						break
					end
				end
			end 
			
			if ( !ok )
				DAPINODE pNode =  DAPI.GetNodeByID( prgCtx.DSession().fSession, math.abs(node.pPARENTID) )
				if( isNotError( pNode) )
					if( ( node.pSubType == 144 && pNode.pSubType == 310660 ) || ( node.pSubType == 144 && pNode.pSubType == 31066 ) )
						ok = true
					end
				end 
			end
			
			if( !ok )
				return returnexec(true, errMsg, apiError )
			end
			// the node have required classification. Continue.
			// Check category.
			ok = false
			for cat in categories
				if( Isdefined(cat) and cat[1] == staffDocumentProfileID )
					ok = true
					docTypeAttrValue = attrData.fData.( cat ).Values[1].( docTypeAttrId ).values[1]
					for child in attrData.fDefinitions.( cat ).children
						if( child.ID == docTypeAttrId )
							docTypeAttrdef = child
							break
						end
					end
					break
				end
			end
			
			if( !ok )
				return returnexec(true, errMsg, apiError )
			end
			
			// validation successfuly complite. Do rename node.
			string	currentDocType,
					sqlGetDocType = 'select * from ' + docTypeAttrdef.DictionaryTableName + ' where ' + docTypeAttrdef.CurrentPrimaryKey + ' = ' + str.string( docTypeAttrValue )
			
			Assoc docTypeData = $SSCommon.Utils.execSQL( prgCtx, this, sqlGetDocType )
			if( docTypeData.ok && Length( docTypeData.data ) > 0 )
				currentDocType = docTypeData.data[1].Attr_Type
			else
				return returnexec(true, errMsg, apiError )
			end
			Dynamic iterDocType
			String templateNewName
			if( isFeature( kpoHRSettings, 'RenamedtemplatesRows' ) )
				ok = false
				for iterDocType in kpoHRSettings.RenamedtemplatesRows
					if( iterDocType.RenameDocumentType == currentDocType )
						ok = true
						templateNewName = iterDocType.RenameValueTemplate
						break
					end
				end
			else
				return returnexec(true, errMsg, apiError )
			end 
			
			if( templateNewName )
				List namesegments = .parseNameTemplate( templateNewName )
				Dynamic	segment
				integer i = 1
				for segment in namesegments	
					if( segment.type == 'attribute' )
						namesegments[i] = .getAttrValue( prgCtx, attrData, segment, cat )
					end
					i+=1
				end
				String newNodeName = ''
				for segment in namesegments	
					newNodeName += segment.resValue
				end
				
				newNodeName = Str.ReplaceAll( newNodeName, ':','_')
				Dynamic l
				Assoc extendedData, nodeRetInfo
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
				if( isDefined( templateid ) )
					// Only create Action
					extendedData = node.pExtendedData 
					nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
					extendedData.name = _name
					
					Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
					if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
						
						for l in Assoc.Keys( multilingualName.names )
							extendedData.name.mlNames.( l ) = node.pNAME
						end	
					else
						extendedData.name.mlNames.( "en" ) = node.pNAME 
					end
					node.pExtendedData = extendedData
				end
				
				if( newNodeName && node.pNAME != newNodeName )
					
					string sqlStr = Str.format( "select * from DTree where Name = N'%1' and (abs(ParentID) = abs(%2))", newNodeName, node.pPARENTID )
					Dynamic chNameData = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
					if( chNameData.ok && Length( chNameData.data ) > 0 )
						newNodeName+="_" +str.string( node.pID)
					end
					
					Object llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
					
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
			return returnexec(true, errMsg, apiError )
		end
		
		function returnexec( boolean ok, string errMsg, string apiError )
			return Assoc{"ok":ok, "errMsg":errMsg, "apiError":apiError}
		end
	endscript
	
	function Assoc getAttrValue( Object prgCtx, Object attrData, Assoc segment, List cat )
		integer	attrType
		Dynamic	child
		Boolean attrIsFind = false
		List segmentParts = Str.Elements( segment.value, '.' )
		
		String currentAttrNickName = segmentParts[1]
		List   chCurrentDateTag = Str.Elements( currentAttrNickName, '??' )
		currentAttrNickName = chCurrentDateTag[1]
		String	currentDateTag 
		if( Length(chCurrentDateTag) > 1 )
			currentDateTag = chCurrentDateTag[3]
		end
		for child in attrData.fDefinitions.( cat ).Children
			if( child.DisplayName == currentAttrNickName )
				attrIsFind = true 
				break
			end
		end
		if( attrIsFind )
		
			attrType = child.Type
			Dynamic	attrValue = attrData.fData.( cat ).Values[1].( child.ID ).Values[1]
			if( attrType in ( {630, -7, 10058} ) ) // Date Attribute
				if( attrValue )
					segment.resValue = Date.DateToString( attrValue, "%d-%m-%Y" )
				elseif( str.upper(currentDateTag) == 'CURRENTDATE' \
						|| str.upper(currentDateTag) == 'CURRENT DATE' \
						|| str.upper(currentDateTag) == 'CURRENT_DATE' )
					segment.resValue = Date.DateToString( Date.Now(), "%d-%m-%Y" )
				else
					segment.resValue = ''
				end
				
			elseif( attrType in ( { 650, -1, 616, 632 } ) ) // Text
				if( attrValue )
					segment.resValue = attrValue
				else
					segment.resValue = ''
				end
			elseif( attrType in ( { 640, 2 } ) ) // Integer gcbg
				if( attrValue )
					segment.resValue = str.string( attrValue )
				else
					segment.resValue = ''
				end
					
			elseif( attrType in ( {600} ) ) // Dictionary Attribute
				string sqlGetCellValue = "select * from " + child.DictionaryTableName + " where " + child.CurrentPrimaryKey + " = " + str.string( attrValue )
				Assoc rowData = $SSCommon.Utils.execSQL( prgCtx, this, sqlGetCellValue )
				if( rowData.ok && Length( rowData.data ) > 0 && isFeature( rowData.data[1], segmentParts[2] ) )
				
					segment.resValue = str.String( rowData.data[1].( segmentParts[2] ) )
				else
					segment.resValue = ''
				end
			else // In all other cases ( for other attributes types )
				segment.resValue = ''
			end
		else
			segment.resValue = ''
		end
		return segment
	end
	// separate template string
	function List parseNameTemplate( string template )
		string	s
		List	segments
		integer i = 1, startSegment = 1, endSegment = 0	
		 
		for s in template
			if( s == '{' )
				endSegment = i - 1
				if( i > 1 )
					segments = { @segments, Assoc{ "type" : "text", "value" : template[ startSegment : endSegment], "resValue" : template[startSegment : endSegment ] } }
				end
				startSegment = i + 1
			elseif( s == '}' )
				endSegment = i - 1
				segments = { @segments, Assoc{ "type":"attribute", "value": template[ startSegment : endSegment ], "resValue" : "" } }
				startSegment = i + 1
			end
			i+=1
		end
		if( template[ Length( template )] != '}' )
			endSegment = Length( template )
			segments = {@segments, Assoc{ "type":"text", "value": template[startSegment : endSegment], "resValue" : template[startSegment : endSegment]} }
		end
		return segments
	end
	
	function Assoc getPermissionsMappingRules( Object prgCtx )
		string sqlStr = "select hr.ClassificationId as Perm_Classif" + \
					", dt.Name as Perm_ClassifTitle" + \
					", hr.DocumentTypeId as Perm_DocType" + \
					", hr.GroupOrRole as Perm_Group" + \
					", ku.Name as Perm_GroupTitle" + \
					", hr.Permission as Perm_Perm" + \
					" from KPO_HR_PermissionsMapping hr" + \
					" left join DTree dt on dt.DataID = hr.ClassificationId" + \
					" left join KUAF ku on CONVERT(varchar(50), ku.ID) = hr.GroupOrRole" + \
					" order by hr.ClassificationId, hr.DocumentTypeId, hr.GroupOrRole"
		return $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
	end
	
	function Assoc GetWSByEmployeeNumberID( Object prgCtx, Integer employeeNumber, String category, assoc settings, integer nodeID = undefined )
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
	
		sqlStatement = 	" select d.DataID, d.Name from DTree d" + \
						" inner join LLAttrData ll on ll.ID = d.DataID" + \
						" inner join LLAttrData ll2 on ll2.ID = d.DataID" + \
						" inner join LLClassify lc on lc.ID = d.DataID" + \
						" where d.SubType = 848" + \ //Workspace
						" 	and ll.DefID = :A1" + \ //categoryID
						" 	and ll.AttrID = :A2" + \ //AttrEmployeeNumberID
						" 	and ll.ValInt = :A3" + \//EmployeeNumber
						" 	and lc.CID = :A4" + \ //WorkspaceClassifID
						" 	and ll2.AttrID = :A5" + \ //AttrCategoryID
						" 	and ll2.ValStr = :A6" + \//category (E - employee, C - candidate)
						" 	and lower(lc.Status) = 'accepted'" + \
						"	and d.Deleted = 0"
		if( nodeID > 0 )
			sqlStatement = sqlStatement +"	and d.DataID != %1"
			sqlStatement = str.format( sqlStatement, nodeID )
		end 
		
		dbResults = CAPI.Exec( LLConnect, sqlStatement 
						,settings.categoryID
						,settings.AttrEmployeeNumberID
						,employeeNumber
						,settings.WorkspaceClassifID
						,settings.AttrCategoryID
						,category
						)
			
		if IsError( dbResults )
			return assoc{"ok":false, "value":Undefined, "errMsg":Str.String( dbResults ) }
		end
		
		return assoc{"ok":true, "value":dbResults, "errMsg":"" }
	end
	
	function Assoc GetEmployeeWSRecordByXMLData( Object prgCtx, list uniqueKeyData, assoc parseObj ) 
		
		string sqlStr = "select t.DataID from [DTree] t "
		integer i
		for ( i = 1; i<=Length(uniqueKeyData); i+=1)
			dynamic uniqueItem = uniqueKeyData[i]
			string key = uniqueItem.XMLTag
			if( !isFeature( parseObj, key ) )
				return assoc{ "ok":false, "errMsg":"Incorrect settings, attribute according xml tag has not find."}
			end
			dynamic attrValue = parseObj.( key )[1]
			sqlStr += str.format( "inner join [LLAttrData] l%1 on l%1.ID = t.DataID ", i )
			sqlStr += str.format( "and l%1.DefID = %2 ", i, uniqueItem.CatID )
			sqlStr += str.format( "and l%1.AttrID = %2 ", i, uniqueItem.AttrID )
			sqlStr += str.format( "and l%1.DefVerN = ( select max( ll.DefVerN ) from [LLAttrData] ll where ll.ID = t.DataID and ll.DefID = %2 and ll.AttrID = %3 ) ", i, uniqueItem.CatID, uniqueItem.AttrID )
			if( uniqueItem.AttrType in { 10058, 630, -7, 13 } ) //Date
				if( attrValue )
					sqlStr += str.format( "and convert( date, l%1.ValDate ) = '%2' ", i, Date.DateToString( Date.StringToDate( attrValue, '%d/%m/%Y' ), '%Y.%m.%d') )
				else
					sqlStr += str.format( "and l%1.ValDate is null ", i )
				end
			elseif( uniqueItem.AttrType in { 641, 640, 642, 615, 614, 2, 12, 14, 19 } ) //(indeger) documentlink, integer, SecurityTemplate, user, UserOfGroup
				if( attrValue )
					sqlStr += str.format( "and l%1.ValInt = %2 ", i, attrValue )
				else
					sqlStr += str.format( "and l%1.ValInt is null ", i )
				end
			elseif( uniqueItem.AttrType in { 680, 652, 651, 11 } ) //(long string) StringMultiLine, StringClassificationPath, StringMultiLine
				if( attrValue )
					sqlStr += str.format( "and l%1.ValLong = N'%2' ", i, attrValue )
				else
					sqlStr += str.format( "and l%1.ValLong is null ", i )
				end
			elseif( uniqueItem.AttrType in { 660, 650, 616, 691, 690, -1, 10, 10888 } ) //(string) SAPRequestStringField, string, StringPopup, SystemName, docnumber
				if( attrValue )
					sqlStr += str.format( "and l%1.ValStr = N'%2' ", i, attrValue )
				else
					sqlStr += str.format( "and l%1.ValStr is null ", i )
				end
			elseif( uniqueItem.AttrType in { 600 } ) //(dictionary) 
					
			elseif( uniqueItem.AttrType in { 620 } )//(m dictionary) 
					
			elseif( uniqueItem.AttrType in { 652 } )//(classification path) 
				
			else
				
			end
		end
		sqlStr += "where t.Deleted = 0 and t.SubType = 848 "
		
		return $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
	end
	
	function Assoc GetBinderByPersonID( Object prgCtx, Integer PersonID )
		
		Assoc retVal = Assoc{"ok":true, "value":Undefined, "errMsg":Undefined}
		
		Dynamic res 
		
		res = .GetPersonnelRegisterSettings( prgCtx )
			
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings 'kpohr'"
			return retVal
		end
		
		Assoc settings = Assoc.Copy(res)
		
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	" select d.DataID, d.Name from DTree d" + \
						" inner join LLAttrData ll on ll.ID = d.DataID" + \
						" inner join LLClassify lc on lc.ID = d.DataID" + \
						" where d.SubType = 31066" + \ //binder
						" 	and ll.DefID = :A1" + \ //categoryID
						" 	and ll.AttrID = :A2" + \ //AttrPersonID
						" 	and ll.ValInt = :A3" + \//PersonID
						" 	and lc.CID = :A4" + \ //BinderClassifID
						" 	and lower(lc.Status) = 'accepted'" //+ \
						//" 	and NOT EXISTS(	select * from DTreeAncestors dt" + \
						//" 					inner join DTreeCore d1 on dt.AncestorID = d1.DataID" + \
						//" 					where dt.DataID = d.DataID" + \
						//" 						  and d1.DataID = :A5" + \//$TypeVolRecycleBin
						//")"
						
		dbResults = CAPI.Exec( LLConnect, sqlStatement 
						,settings.categoryID
						,settings.AttrPersonID
						,PersonID
						,settings.BinderClassifID
						//,$TypeVolRecycleBin
						)
			
		if IsError( dbResults )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end
		
		retVal.ok = true
		retVal.value = dbResults
		return retVal
	end
	
	function Assoc GetClassifications(Object prgCtx, Integer nodeID)
		Assoc retVal = Assoc{"ok":true, "value":Undefined, "errMsg":Undefined}
		
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	" select ll.CID from LLClassify ll"  + \
						" where ll.ID = :A1" + \
						" and ll.InheritFlag = 1" + \
						" and ll.Status = 'accepted'"
		
		dbResults = CAPI.Exec( LLConnect, sqlStatement, nodeID)
		
		if IsError( dbResults )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end
		
		retVal.ok = true
		retVal.value = dbResults
		return retVal
	end
	
	function void LogToFile(Dynamic errMsg, String logFileName)
	
		File			logFile
		Dynamic			result
		String 			writeStr
		String 			logDir = File.GetPath(logFileName)
		
		if !(Type(errMsg) == StringType)
			errMsg = Str.ValueToString(errMsg)
		end
		// check wether the dir exists
		if !File.Exists( logDir )
			File.Create( logDir )
		end
		
		// check wether the file exists
		if ( File.Exists( logFileName ) )
			logFile = File.OpenStream( logFileName, File.AppendMode )
		else
			if ( File.Create( logFileName ) )
				logFile  = File.OpenStream( logFileName, File.WriteMode)
			end	
		end
		
		writeStr = Date.DateToString(Date.Now(), "%d.%m.%Y %H:%M:%S ") + Str.Tab() + errMsg + Str.EOL()
		
		// write to log file
		if IsDefined( logFile ) && !IsError( logFile )
			result = File.Write( logFile, writeStr )
			if !IsError( result )
				if !( File.Close( logFile ) )
					echo( Str.Format( [DbWizAPI_ErrMsg.ErrorClosingLogFile1] , logFileName ) )
				end
			else
				File.Close( logFile )
				echo( Str.Format( [DbWizAPI_ErrMsg.ErrorWritingToLogFile1], logFileName ) )
				echo(result)
			end
		else
			echo(Str.Format( [DbWizAPI_ErrMsg.ErrorWritingToTheLogFileUnableToOpenFile1], logFileName ) )
			echo( logFile )
		end
	end
	
	function Assoc HidePersonInSearch(Object prgCtx, Integer recordID)
		Assoc retVal = Assoc{"ok":true, "value":Undefined, "errMsg":Undefined}
		
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"update KPO_HR_Persons_Main" + \
						" set showInSearch = 0, showInAttr = 0" + \
						" where Attr_RecordID = :A1"
		
		dbResults = CAPI.Exec( LLConnect, sqlStatement, recordID)
				
		if IsError( dbResults )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end
		
		retVal.ok = true
		retVal.value = dbResults
		return retVal
	end
	
	function Assoc GetPersonFromDB(Object prgCtx, Integer recordID)
		Assoc retVal = Assoc{"ok":true, "value":Undefined, "errMsg":Undefined}
		
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"select Attr_RecordID" + \
						" ,Attr_FullName" + \
						" ,Attr_EmployeeNumber" + \
						" ,Attr_Job" + \
						" ,Attr_Department" + \
						" ,Attr_Division" + \
						" ,Attr_ContractType" + \
						" ,Attr_Company" + \
						" ,Attr_Grade" + \
						" ,Attr_AbsenceType" + \
						" ,Attr_Region" + \
						" ,Attr_Experience" + \
						" ,showInAttr" + \
						" ,showInSearch" + \
						" from KPO_HR_Persons_Main" + \
						" where Attr_RecordID = :A1"
							
		dbResults = CAPI.Exec( LLConnect, sqlStatement, recordID)
				
		if IsError( dbResults )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end
			
		retVal.ok = true
		retVal.value = dbResults
		return retVal
	end
	
	function Assoc GetDocumentTypes(Object prgCtx)
		Assoc retVal = Assoc{"ok":true, "value":Undefined, "errMsg":Undefined}
		
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"select k.Attr_RecordID, k.Attr_Type, k.Attr_Description, k.showInAttr, k.showInSearch" + \
						" from KPO_HR_DocumentTypes k" + \
						" order by k.Attr_Type"
							
		dbResults = CAPI.Exec( LLConnect, sqlStatement)
				
		if IsError( dbResults )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end
			
		retVal.ok = true
		retVal.value = dbResults
		return retVal
	end
	
	function Assoc GetEDocumentTypes(Object prgCtx)
		Assoc retVal = Assoc{"ok":true, "value":Undefined, "errMsg":Undefined}
		
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"select k.Attr_RecordID, k.Attr_Type, k.Attr_Description, k.showInAttr, k.showInSearch" + \
						" from KPO_HR_E_DocumentTypes k" + \
						" order by k.Attr_Type"
							
		dbResults = CAPI.Exec( LLConnect, sqlStatement)
				
		if IsError( dbResults )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end
			
		retVal.ok = true
		retVal.value = dbResults
		return retVal
	end
	
	function Assoc GetUserByLogin(Object prgCtx, String login)
		Assoc retVal = Assoc{"ok":true, "value":Undefined, "errMsg":Undefined}
			
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"select k.ID from KUAF k" + \
						" where UPPER(k.Name) = UPPER(:A1)" + \
						" and k.SpaceID = 0" + \
						" and k.Deleted = 0" + \
						" and k.Type = 0"
		
		dbResults = CAPI.Exec( LLConnect, sqlStatement, login)
				
		if IsError( dbResults )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end
		
		//if we do not find user in DB(maybe it hasn't synced from AD yet), just skip
		if Length(dbResults) == 0
			retVal.ok = true
			retVal.value = Undefined
			return retVal
		end
		
		Dynamic user = UAPI.GetUserByID(prgCtx.Usession().fSession, dbResults[1].ID)
		if IsError(user)
			retVal.ok = false
			retVal.value = Str.String(user)
			return retVal
		end
		
		retVal.ok = true
		retVal.value = user
		return retVal
	end
	
	public function String HttpRequest( String host, String url, integer port, String user = undefined, String password = undefined )
		
		Socket		sock = Socket.Create()
					sock.pStreaming = true
		
		List lines
		String result
		
		if Socket.Connect( sock, host, port )
			Socket.Write( sock, "GET " + url + " HTTP/1.1" )
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Host: " + host )
			
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Connection: close" )
			/*
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Cache-Control: max-age=0" )
			
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Upgrade-Insecure-Requests: 1" )
			*/
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "User-Agent: Mozilla/5.0 (Windows NT 6.1; WOW64; rv:12.0) Gecko/20100101 Firefox/12.0" )
			/*
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Accept-Encoding: gzip, deflate" )
			
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Accept-Language: ru-RU,ru;q=0.9,en-US;q=0.8,en;q=0.7" )
			*/
			if isDefined(user) && IsDefined(password)
				String 	userpassword = user+":"+password
				userpassword = Str.ToBase64(userpassword)
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "Authorization: Basic "+ userpassword)
			end
			Socket.Write( sock, Web.CRLF )
	 		Socket.Write( sock, Web.CRLF ) 
			Socket.Flush( sock )
			
			
			Integer limit = 100
				
			while TRUE && limit>0
				lines = Socket.StreamUntil(sock)
				if IsError(lines)
					if (lines == Socket.E_EndOfFile )
						result += lines[ 2 ]
						break
					end
					break
				end
				if IsError( lines[ 1 ] )
					if (lines[ 1 ] == Socket.E_EndOfFile )
						result += lines[ 2 ]
						break
					end
					break
				end
				result += lines[ 2 ]
				limit = limit - 1
			end
		end
		
		Socket.Close( sock )
		
		return result
	end
	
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
	
	function Assoc ChangeEmployeePermissions( object prgCtx, DAPINODE node, Dynamic attrData, 
						List classifications = Undefined, 
						Assoc ersettings = undefined,
						Assoc preparedData = undefined)
		
		Assoc	responseAssoc
		Dynamic res
		
		if prgCtx.fUserID != 1000
			// We must reload the nodes with the admin user because the current user may not have the permission
			// to change the acl
			prgCtx = $cmbase.Utils.GetAdminPrgCtx()
			
			node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pID )
			if IsError( node )
				return assoc{ "ok" : false, "errMsg" : "Error getting node" }
			end
		end
		Object	dapiCtx	= prgCtx.DSession()
		
		//first of all, check if the category exists
		
		res = ( isDefined( ersettings ) ) ? ersettings : .GetEmployeeRegisterSettings( prgCtx )
		
		if IsUndefined( res ) or IsError( res )
			return assoc{ "ok" : false, "errMsg" : "Cannot read settings 'kpohr'" }
		end
		
		if IsUndefined( attrData ) or IsError( attrData )
			return assoc{ "ok" : false, "errMsg" : "Cannot get AttrData" }
		end
		
		Assoc settings = Assoc.Copy( res )
		Integer categoryID 	= settings.categoryID
		Boolean catExists = $KPOHR.Utils.isExistEmployeeCategory( prgCtx, attrData.fData, categoryID )
		
		if ( !catExists )
			return assoc{ "ok" : true, "errMsg" : "" }
		end
		
		List nodeClassifications = {}
		if IsDefined( classifications )
			nodeClassifications = classifications
		else
			//read classifications
			res = $DOCTEMPLATES.Util.GetClassifications( prgCtx, node, true )
			if !res.ok
				return assoc{ "ok" : false, "errMsg" : res.errMsg }
			end
			nodeClassifications = res.data
		end
		
		//List nodeClassificationsIDs = {}
		Dynamic nodeClassification, definedPermNodeClassification = settings.DefaultClassifForMapping, groupIDstr
		Integer employeeNumber, DocumentType
		Dynamic JSONResult
		Integer permMask
		String response, rawBody, host, url, managerName, employeeCategory
		Assoc		addEntry
		List		changeList, managerNames
		Object		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		
		//NEW <<
		list settingsClassification = assoc.keys( settings.permsObject )
		for nodeClassification in nodeClassifications
			if( nodeClassification.pID in settingsClassification )
				definedPermNodeClassification = nodeClassification.pID
				break
			end
		end
		
		if( !isDefined( definedPermNodeClassification ) )
			return assoc{ "ok" : false, "errMsg" : "Can't find classification for assign permission." }
		end
		
		//Get person and document type
		res = $SSCOMMON.Utils.GetAttrValues( attrData, settings.CategoryID )
		if IsError(res)
			return assoc{ "ok" : false, "errMsg" : res.errMsg }
		end
		
		employeeCategory = res.( settings.AttrCategoryID )[1]
		if employeeCategory == "E"
			employeeNumber = res.( settings.AttrEmployeeNumberID )[1]
		end
		DocumentType = ( Type( res.( settings.AttrDocumentTypeID )[1] ) in { IntegerType, RealType } ) ? res.( settings.AttrDocumentTypeID )[1] : settings.DefaultClassifForMapping
		
		assoc neededSetting = assoc{}
		if( !isFeature( settings.permsObject.( definedPermNodeClassification ), DocumentType ) )
			//return assoc{ "ok" : false, "errMsg" : "Can't find document type for assign permission." }
			neededSetting = settings.permsObject.( definedPermNodeClassification ).( 99999999 ) // 'Another' option
		else
			neededSetting = settings.permsObject.( definedPermNodeClassification ).( DocumentType )
		end
		
		list neededGroups = assoc.keys( neededSetting )
		Integer i
		for (i = 1; i <= length(neededGroups); i += 1)
			neededGroups[i] = Str.Upper(neededGroups[i])
		end
		
		if isDefined(preparedData) && !('@USER' in neededGroups || '@LINEMANAGER' in neededGroups)
			// if we run agent UpdatePermissionsFromOrgChartChanges and in permission matrix has no '@USER' or '@LINEMANAGER' rule
			// then we no need to update permissions
			//return assoc{ "ok" : false, "errMsg" : "in permission matrix has no '@USER' or '@LINEMANAGER' rule" }
			return assoc{ "ok" : true, "errMsg" : "" }
		end
		// clear perms
		res = $SAPDMUTILS.AccessUtils.PermissionsClearAll(prgCtx, node)
		if IsUndefined( res ) or IsError( res ) or !res.ok
			return assoc{ "ok" : false, "errMsg" : "Cannot clear permissions, nodeID = " + Str.String( node.pID ) }
		end
		
		res = $LLIApi.NodeUtil.WorldPermDisable( dapiCtx, node )
		
		//set new perms
		string _error
		for groupIDstr in neededGroups
			switch ( groupIDstr )
				case '@USER'
					String userName
					if isDefined(preparedData)
						userName = preparedData.Person.AccountName
					else
						//call service http://orgcharttst/Int/GetUserById/<personID>
						//TODO: It is necessary to resolve the issue with windows authentication!
						if IsUndefined(employeeNumber) or employeeNumber == 0
							// I am not sure that right way, instead err message, but Arman think so
							continue
						end
						url = Str.ReplaceAll(settings.UserService, '<employeeNumber>', Str.String(employeeNumber))
						//host = url[8:] //cut "http://"
						host = url[9:] //cut "https://"
						host = Str.Elements(host, "/")[1]
						
						responseAssoc = $KPOHR.Utils.HttpsRequest(host, url, settings.UserServiceAcountLogin, settings.UserServiceAcountPassword )
						if( responseAssoc.ok )
							response = responseAssoc.data
						end
						
						if IsDefined(Str.Locate(response, '{'))
							rawBody = response[Str.Locate(response, '{'):]
						end
						
						JSONResult = Web.FromJSON(rawBody)
						
						//*** only for test ***
						//rawBody  = '{"Status":0,"Error":"","Result":"YussuP"}'
						//JSONResult = Web.FromJSON(rawBody)
						//***
						
						//check json responce
						// Service may return  exception text, then JSONResult = undefined
						if IsDefined(JSONResult)  && Type( JSONResult ) == Assoc.AssocType
							if Assoc.IsKey(JSONResult, 'Status') && Assoc.IsKey(JSONResult, 'Error') && Assoc.IsKey(JSONResult, 'Result')
								if JSONResult.Status < 0
									_error = str.format( '( 1.KPOHR:Utils::ChangeEmployeePermissions ) User Service response has error. Please contact your Administrator. Error: %1', JSONResult.Error )
									return assoc{ "ok" : false, "errMsg" : _error }
								end
							else
								_error = str.format( 
									'( 1.KPOHR:Utils::ChangeEmployeePermissions ) Wrong User Service response for employeeNumber = %1, url = %2. Please contact your Administrator. Body = %3', employeeNumber, url, rawBody )
								return assoc{ "ok" : false, "errMsg" : _error }
							end
							userName = JSONResult.Result
						end
					end
					if Length(userName) == 0
						continue
					end
					
					res = $KPOHR.Utils.GetUserByLogin(prgCtx, userName)
					if !res.ok
						return assoc{ "ok" : false, "errMsg" : res.errMsg }
					end
					
					if IsDefined(res.value)
						Dynamic user = res.value[1]
						permMask = neededSetting.( groupIDstr ).Perm_Perm
						
						addEntry = Assoc.CreateAssoc()
						addEntry.Type = $LLIApi.UpdateRightAdd	//	Add ACL.
						addEntry.PermType = DAPI.PERMTYPE_ACL
						addEntry.RightID = user.ID
						addEntry.Permissions = permMask
				
						changeList = { @changeList, addEntry }
					end
				end
				case '@LINEMANAGER'
					if isDefined(preparedData)
						managerNames = preparedData.LineManagers
					else
						rawBody  = '{}'
						if IsUndefined(employeeNumber) or employeeNumber == 0
							// I am not sure that right way, instead err message, but Arman think so
							continue
						end
						url = Str.ReplaceAll(settings.LineManagerService, '<employeeNumber>', Str.String(employeeNumber))
						host = url[9:] //cut "https://" 
						host = Str.Elements(host, "/")[1]
						
						responseAssoc = $KPOHR.Utils.HttpsRequest(host, url, settings.UserServiceAcountLogin, settings.UserServiceAcountPassword )
						if( responseAssoc.ok )
							response = responseAssoc.data
							JSONResult = Web.FromJSON(response)
						end
						//*** only for test ***
						//rawBody  = '{"Status":0,"Error":"","Result":["BlomE","YessiB","SOLOVV","BaizhD","MelniAl","JahanS"]}'
						//JSONResult = Web.FromJSON(rawBody)
						//***
						//check json responce
						
						// Service may return  exception text, then JSONResult = undefined
						if IsDefined(JSONResult) && Type( JSONResult ) == Assoc.AssocType
							if Assoc.IsKey(JSONResult, 'Status') && Assoc.IsKey(JSONResult, 'Error') && Assoc.IsKey(JSONResult, 'Result')
								if JSONResult.Status < 0
									_error = str.format( '( 2.KPOHR:Utils::ChangeEmployeePermissions ) User Service response has error. Please contact your Administrator. Error: %1', JSONResult.Error )
									return assoc{ "ok" : false, "errMsg" : _error }
								end
							else
								_error = str.format( 
									'( 2.KPOHR:Utils::ChangeEmployeePermissions ) Wrong User Service response for employeeNumber = %1, url = %2. Please contact your Administrator. Body = %3', employeeNumber, url, rawBody )
								return assoc{ "ok" : false, "errMsg" : _error }
							end
							managerNames = JSONResult.Result
						end
					end
					if Length(managerNames) == 0
						continue
					end
					for managerName in managerNames
						
						if Length(managerName) == 0
							continue
						end
						
						res = $KPOHR.Utils.GetUserByLogin(prgCtx, managerName)
						if !res.ok
							return assoc{ "ok" : false, "errMsg" : res.errMsg }
						end
						
						if IsDefined(res.value)
							Dynamic manager = res.value[1]
							permMask = neededSetting.( groupIDstr ).Perm_Perm
							
							addEntry = Assoc.CreateAssoc()
							addEntry.Type = $LLIApi.UpdateRightAdd		//	Add ACL.
							addEntry.PermType = DAPI.PERMTYPE_ACL
							addEntry.RightID = manager.ID
							addEntry.Permissions = permMask
							
							changeList = { @changeList, addEntry }
						end
					end
				end
				case '@PUBLIC'
					
					res = $LLIApi.NodeUtil.WorldPermEnable( dapiCtx, node )
					node.pWorldPerm = permMask
					
					if ( res.OK != TRUE )
						return assoc{ "ok" : false, "errMsg" : "Cannot set public access permissions, nodeID = " + Str.String(node.pID) }
					end	
				end
				default
					Dynamic groupID = Str.StringToInteger(groupIDstr)
					if IsUndefined(groupID)
						return assoc{ "ok" : false, "errMsg" : "Cannot convert groupID=" + Str.String(groupIDstr) + " to Integer value" }
					end
					
					permMask = neededSetting.( groupIDstr ).Perm_Perm
					
					addEntry = Assoc.CreateAssoc()
					addEntry.Type = $LLIApi.UpdateRightAdd	//	Add ACL.
					addEntry.PermType = DAPI.PERMTYPE_ACL
					addEntry.RightID = groupID
					addEntry.Permissions = permMask
					
					changeList = { @changeList, addEntry }
				end
			end
		end
		
		//log for debug
		//$SSCOMMON.Utils.AgentLog(Str.String(changeList),	"c:\OPENTEXT\logs\kpohr_permissions_set.txt")
		
		//*** update permissions **************
		res = llnode.NodeRightsUpdate( node, changeList )
		if !res.OK
			return assoc{ "ok" : false, "errMsg" : "Cannot set permissions! " + res.errMsg }
		end
		/*
		// Sync the changes to the binder volume !!!!!
		// I spent two days to find this solution.. AAAA!!!!
		// This must be done for the binder so that the rights in the DTreeACL table are correctly assigned 
		// to positive and negative ID
		*/
		if !$cmbase.NodeUtils.IsSubBinder(prgCtx, node)
			Assoc syncStatus = $cmbase.NodeUtils.SyncAcl(prgCtx, node)
			if !syncStatus.OK
				return assoc{ "ok" : false, "errMsg" : "Cannot synchronize permissions for binder! " + syncStatus.errMsg }
			end
		end
		
		//log for debug
		//$SSCOMMON.Utils.AgentLog(Str.String(res),	"c:\OPENTEXT\logs\kpohr_permissions_set.txt")
		//$SSCOMMON.Utils.AgentLog("",	"c:\OPENTEXT\logs\kpohr_permissions_set.txt")
		if IsUndefined( res ) or IsError( res ) or !res.ok
			return assoc{ "ok" : false, "errMsg" : "Cannot set permissions, nodeID = " + Str.String(node.pID) + " " +  res.errMsg }
		end
		
		return assoc{ "ok" : true, "errMsg" : "" }
		
	end
	
	function Assoc ChangePermissions(DAPINODE node, Dynamic attrData, List Classifications = Undefined)
		
		Assoc	retVal = Assoc{}, responseAssoc
		Object 	prgCtx = $cmbase.Utils.GetAdminPrgCtx()
		Object	dapiCtx	= prgCtx.DSession()
		Dynamic res
		
		// We must reload the nodes with the admin user because the current user may not have the permission
		// to change the acl
		node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pID )
		if IsError( node )
			retVal.ok = false
			retVal.errMsg = "Error getting node"
			return retVal
		end
		
		//first of all, check if the category exists
		res = .GetPersonnelRegisterSettings( prgCtx )
		
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings 'kpohr'"
			return retVal
		end	
		
		if IsUndefined( attrData ) or IsError( attrData )
			retVal.ok = false
			retVal.errMsg = "Cannot get AttrData"
			return retVal
		end
		
		Assoc settings = Assoc.Copy(res)
		Integer categoryID 	= settings.categoryID
		
		List tmpCat
		Boolean catExists = false
		for tmpCat in Assoc.Keys(attrData.fData)
			if categoryID in tmpCat
				catExists = TRUE
				break
			end
		end
		
		if (catExists)
			List nodeClassifications = {}
			if IsDefined(Classifications)
				nodeClassifications = Classifications
			else
				//read classifications
				res = $DOCTEMPLATES.Util.GetClassifications(prgCtx, node, true)
				if !res.ok
					retVal.ok = false
					retVal.errMsg = res.errMsg
					return retVal
				end
				nodeClassifications = res.data
			end
			List nodeClassificationsIDs = {}
			Dynamic nodeClassification
			for nodeClassification in nodeClassifications
				nodeClassificationsIDs = {@nodeClassificationsIDs, nodeClassification.pID}
			end
			
			//Get person and document type
			Integer personID, DocumentType
			res = $SSCOMMON.Utils.GetAttrValues(attrData, settings.CategoryID)
			if IsError(res)
				retVal.ok = false
				retVal.errMsg = res.errMsg
				return retVal
			end
			personID = res.(settings.AttrPersonID)[1]
			DocumentType = res.(settings.AttrDocumentTypeID)[1]
			
			//loop PermRows and find relevant rules
			Assoc rules = Assoc{}
			Dynamic PermRow
			Boolean inClass = false
			Boolean needType = false
			for PermRow in settings.PermRows
				inClass = PermRow.Perm_Classif in nodeClassificationsIDs > 0 
				needType = PermRow.Perm_DocType == DocumentType
				if ( inClass && needType )
					rules.(PermRow.Perm_Group) = PermRow.Perm_Perm
				end
			end
			
			// find 'Another' option if we did not found relevant rules
			if Length(Assoc.Keys(rules)) == 0
				for PermRow in settings.PermRows
					if ((PermRow.Perm_Classif in nodeClassificationsIDs) && (PermRow.Perm_DocType == 99999999)) // 'Another' option
						rules.(PermRow.Perm_Group) = PermRow.Perm_Perm
					end
				end
			end
			
			
			if Length(Assoc.Keys(rules)) > 0
				// clear perms
				
				res = $SAPDMUTILS.AccessUtils.PermissionsClearAll(prgCtx, node)
				if IsUndefined( res ) or IsError( res ) or !res.ok
					retVal.ok = false
					retVal.errMsg = "Cannot clear permissions, nodeID = " + Str.String(node.pID)
					return retVal
				end
				
				res = $LLIApi.NodeUtil.WorldPermDisable( dapiCtx, node )
				/*
				if ( res.OK != TRUE )
					retVal.ok = false
					retVal.errMsg = "Cannot clear public access permissions, nodeID = " + Str.String(node.pID)
					return retVal	
				end
				*/
				//set new perms
				Dynamic groupIDstr
				Integer permMask
				String response
				Assoc		addEntry
				List		changeList
				Object		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
				for groupIDstr in Assoc.Keys(rules)
					
					if Str.Upper(groupIDstr) == Str.Upper('@User')
						//call service http://orgcharttst/Int/GetUserById/<personID>
						//TODO: It is necessary to resolve the issue with windows authentication!
						
						String url = Str.ReplaceAll(settings.UserService, '<personID>', Str.String(personID))
						//String host = url[8:] //cut "http://"
						String host = url[9:] //cut "https://"
						host = Str.Elements(host, "/")[1]
						
						
						responseAssoc = $KPOHR.Utils.HttpsRequest(host, url, settings.UserServiceAcountLogin, settings.UserServiceAcountPassword )
						if( responseAssoc.ok )
							response = responseAssoc.data
						end
						//TODO: It is necessary to resolve the issue with windows authentication
						//String response = $KPOHR.Utils.HttpRequest(host, url, 80)
						/* http
						String response = $KPOHR.Utils.HttpsRequest(host, url, settings.UserServiceAcountLogin, settings.UserServiceAcountPassword )
						if (response == "") || 
							(Str.Locate(response, "404 Not Found") != undefined) || 
							(Str.Locate(response, "Internal Server Error") != undefined) || 
							(Str.Locate(response, "Bad Request") != undefined) ||
							(Str.Locate(response, "401 Unauthorized") != undefined)
							retVal.ok = false
							retVal.errMsg = 'Wrong User Service application address. Please contact your Administrator.'
							retVal.apiError = undefined
							
							return retVal
						end
						*/
						
						String rawBody
						Dynamic JSONResult
						if IsDefined(Str.Locate(response, '{'))
							rawBody = response[Str.Locate(response, '{'):]
						end
						JSONResult = Web.FromJSON(rawBody)
						
						//*** only for test ***
						//String rawBody  = '{"Status":0,"Error":"","Result":"YussuP"}'
						//Dynamic JSONResult = Web.FromJSON(rawBody)
						//***
						
						//check json responce
						String userName
						// Service may return  exception text, then JSONResult = undefined
						if IsDefined(JSONResult)  && Type( JSONResult ) == Assoc.AssocType
							if Assoc.IsKey(JSONResult, 'Status') && Assoc.IsKey(JSONResult, 'Error') && Assoc.IsKey(JSONResult, 'Result')
								if JSONResult.Status < 0
									retVal.ok = false
									retVal.errMsg = 'User Service response has error. Please contact your Administrator. ' + JSONResult.Error
									retVal.apiError = undefined
									return retVal
								end
							else
								retVal.ok = false
								retVal.errMsg = 'Wrong User Service response. Please contact your Administrator. ' + rawBody
								retVal.apiError = undefined
								return retVal
							end
							userName = JSONResult.Result
						end
						if Length(userName) == 0
							continue
						end
						
						res = $KPOHR.Utils.GetUserByLogin(prgCtx, userName)
						if !res.ok
							retVal.ok = false
							retVal.errMsg = res.errMsg
							return retVal
						end
						
						if IsDefined(res.value)
							Dynamic user = res.value[1]
							permMask = rules.(groupIDstr)
							
							addEntry = Assoc.CreateAssoc()
							addEntry.Type = $LLIApi.UpdateRightAdd		//	Add ACL.
							addEntry.PermType = DAPI.PERMTYPE_ACL
							addEntry.RightID = user.ID
							addEntry.Permissions = permMask
							
							changeList = { @changeList, addEntry }
						end
					elseif Str.Upper(groupIDstr) == Str.Upper('@LineManager')
						String rawBody  = '{}'
						Dynamic JSONResult
						
						String url = Str.ReplaceAll(settings.LineManagerService, '<personID>', Str.String(personID))
						String host = url[9:] //cut "https://" 
						host = Str.Elements(host, "/")[1]
						
						
						responseAssoc = $KPOHR.Utils.HttpsRequest(host, url, settings.UserServiceAcountLogin, settings.UserServiceAcountPassword )
						if( responseAssoc.ok )
							response = responseAssoc.data
							JSONResult = Web.FromJSON(response)
						end
						//*** only for test ***
						//String rawBody  = '{"Status":0,"Error":"","Result":["BlomE","YessiB","SOLOVV","BaizhD","MelniAl","JahanS"]}'
						//Dynamic JSONResult = Web.FromJSON(rawBody)
						//***
						//check json responce
						List managerNames
						// Service may return  exception text, then JSONResult = undefined
						if IsDefined(JSONResult) && Type( JSONResult ) == Assoc.AssocType
							if Assoc.IsKey(JSONResult, 'Status') && Assoc.IsKey(JSONResult, 'Error') && Assoc.IsKey(JSONResult, 'Result')
								if JSONResult.Status < 0
									retVal.ok = false
									retVal.errMsg = 'User Service response has error. Please contact your Administrator. ' + JSONResult.Error
									retVal.apiError = undefined
									return retVal
								end
							else
								retVal.ok = false
								retVal.errMsg = 'Wrong User Service response. Please contact your Administrator. ' + rawBody
								retVal.apiError = undefined
								return retVal
							end
							managerNames = JSONResult.Result
						end
						
						if Length(managerNames) == 0
							continue
						end
						String managerName 
						for managerName in managerNames
							
							if Length(managerName) == 0
								continue
							end
							
							res = $KPOHR.Utils.GetUserByLogin(prgCtx, managerName)
							if !res.ok
								retVal.ok = false
								retVal.errMsg = res.errMsg
								return retVal
							end
							
							if IsDefined(res.value)
								Dynamic manager = res.value[1]
								permMask = rules.(groupIDstr)
								
								addEntry = Assoc.CreateAssoc()
								addEntry.Type = $LLIApi.UpdateRightAdd	//	Add ACL.
								addEntry.PermType = DAPI.PERMTYPE_ACL
								addEntry.RightID = manager.ID
								addEntry.Permissions = permMask
								
								changeList = { @changeList, addEntry }
							end
						end
						
					elseif Str.Upper(groupIDstr) == Str.Upper('@Public')
					
							res = $LLIApi.NodeUtil.WorldPermEnable( dapiCtx, node )
							node.pWorldPerm = permMask
							
							if ( res.OK != TRUE )
								retVal.ok = false
								retVal.errMsg = "Cannot set public access permissions, nodeID = " + Str.String(node.pID)
								return retVal
							end	
						
					else //groups
						Dynamic groupID = Str.StringToInteger(groupIDstr)
						if IsUndefined(groupID)
							retVal.ok = false
							retVal.errMsg = "Cannot convert groupID=" + Str.String(groupIDstr) + " to Integer value"
							return retVal
						end
						
						permMask = rules.(groupIDstr)
						
						addEntry = Assoc.CreateAssoc()
						addEntry.Type = $LLIApi.UpdateRightAdd	//	Add ACL.
						addEntry.PermType = DAPI.PERMTYPE_ACL
						addEntry.RightID = groupID
						addEntry.Permissions = permMask
						
						changeList = { @changeList, addEntry }
						
					end
					
					
				end
				
				//log for debug
				//$SSCOMMON.Utils.AgentLog(Str.String(changeList),	"c:\OPENTEXT\logs\kpohr_permissions_set.txt")
				
				//*** update permissions **************
				res = llnode.NodeRightsUpdate( node, changeList )
				if !res.OK
						retVal.ok = false
						retVal.errMsg = "Cannot set permissions! " + res.errMsg
						return retVal
				end
				/*
				// Sync the changes to the binder volume !!!!!
				// I spent two days to find this solution.. AAAA!!!!
				// This must be done for the binder so that the rights in the DTreeACL table are correctly assigned 
				// to positive and negative ID
				*/
				if !$cmbase.NodeUtils.IsSubBinder(prgCtx, node)
					Assoc syncStatus = $cmbase.NodeUtils.SyncAcl(prgCtx, node)
					if !syncStatus.OK
						retVal.ok = false
						retVal.errMsg = "Cannot synchronize permissions for binder! " + syncStatus.errMsg
						return retVal
					end
				end
				
				//log for debug
				//$SSCOMMON.Utils.AgentLog(Str.String(res),	"c:\OPENTEXT\logs\kpohr_permissions_set.txt")
				//$SSCOMMON.Utils.AgentLog("",	"c:\OPENTEXT\logs\kpohr_permissions_set.txt")
				
				if IsUndefined( res ) or IsError( res ) or !res.ok
					retVal.ok = false
					retVal.errMsg = "Cannot set permissions, nodeID = " + Str.String(node.pID) + " " +  res.errMsg
					return retVal
				end
				
			end
			
		end
		
		retVal.OK = true
		retVal.ErrMsg = Undefined
		
		return retVal
	end
	
	// copied whith modify from sscommon
	function List GetListAllSubNodeIDs( Object prgCtx, Integer id)
		
		Object		dbConnect		=	prgCtx.fDbConnect
		CAPICONNECT	LLConnect		=	dbConnect.fConnection
		List 		ret				= 	{}
		Dynamic		dbResults, item
		//String		query			=	"select t.DataID from DTreeAncestors t where t.AncestorID = :A1 and t.DataID <> :A2 and t.DataID > 0"
		
		string query	=	"select t.DataID from DTreeAncestors t " + \
							"inner join DTreeCore c on c.DataID = t.DataID and c.Deleted = 0 " + \
							"where t.AncestorID = %1 and t.DataID <> %1 and t.DataID > 0 "
		query = str.format( query, id ) 
		if ( dbConnect.StartTrans() )
			//dbResults = CAPI.Exec( LLConnect, query, id, id )\
			dbResults = CAPI.Exec( LLConnect, query )
			dbConnect.EndTrans( IsNotError( dbResults ) )
		end
		
		if ( IsNotError( dbResults ) && Length( dbResults ) > 0 )
			for item in dbResults
				/*node = DAPI.GetNodeByID( Ses, DAPI.BY_DATAID, item.DataID )
				if ( IsNotError( node ) && IsDefined( node ) )
					Ret = {@Ret, node}
				end
				*/
				Ret = {@Ret, item.DataID}
			end
		else
			Ret = {}
		end
		
		return Ret
	end
	
	//create folders for Positions
	function Assoc CreateFolder( Object prgCtx, String nodeName, DAPINODE parentNode, DAPINODE inheritNode, string positionDocNum = "" )
		Assoc	retVal = Assoc{'ok':true, 'errMsg':Undefined, 'value':Undefined}
		Dynamic res
		DAPINODE newNode
		Object WebNode = $WebNode.WebNodes.GetItem( 0 )
		Object llnode = WebNode.LLNode()
		Assoc createInfo
		
		//check name
		res = $LLIAPI.NodeUtil.IsNameUnique( nodeName, parentNode )
		if ( !res.ok )
			retVal.ok  = false
			retVal.errMsg = "Folder already exists: " + res.errMsg
			return retVal
		end
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = inheritNode
		
		res = llnode.NodeAlloc( parentNode, nodeName, allocInfo, undefined )
		
		if (res.ok)
			newNode = res.node
			//parentNode = res.inheritNode
		else
			retVal.ok = false
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotAllocateNode] + " " + Str.String(res.errMsg)
			return retVal
		end
		createInfo.InheritNode = inheritNode
		
		// Find folder with "positionDocNum" in name
		Integer	recycleBinVolume = -1
		if ( IsDefined( $LLIAPI.DeletedItemsVolDataID ) )
			recycleBinVolume = $LLIAPI.DeletedItemsVolDataID
		end
		string	sqlStr = str.format("select * from DTree where ParentID=%1 and OwnerID != %2 and Name like(N'<positionDocNum>')", parentNode.pID, recycleBinVolume )	
		sqlStr = str.replaceAll( sqlStr, '<positionDocNum>', "%(" + positionDocNum + ")%" )
		Assoc	resfind = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !resfind.ok )
			return res
		end
		
		if( length( resfind.data ) == 1 && positionDocNum )
			// Rename the node (finally!)
			//
			
			DAPINODE existNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, resfind.data[1].DataID ) 
			if( isError( existNode ) )
				return Assoc{"ok":false, "errMsg":"Can not get node by objID="+str.string( resfind.data[1].pID ) }
			end
					
			Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, existNode.pID )
			Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, existNode.pID )			
			if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
				Assoc newNames
				Dynamic l
				for l in Assoc.Keys( multilingualName.names )
					newNames.( l ) = nodeName
				end
				llnode.NodeRename( existNode, newNames )
			else
				llnode.NodeRename( existNode, nodeName )
			end
			newNode = existNode
			retVal.value = existNode
		elseif( length( resfind.data ) == 0 || !IsDefined( positionDocNum ) )
			// Create the node (finally!)
			res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
			if (!res.ok)
				retVal.ok = false
				retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotCreateNode] + " " + Str.String(res.errMsg)
				return retVal
			end
			retVal.value = res.node
		else
			return Assoc{ "ok":false, "errMsg":"Error. Found more than one folder containing (" + positionDocNum + ") in name."}
		end
		
		// clear perms
		res = $SAPDMUTILS.AccessUtils.PermissionsClearAll(prgCtx, newNode)
		if IsUndefined( res ) or IsError( res ) or !res.ok
			retVal.ok = false
			retVal.errMsg = "Cannot clear permissions, nodeID = " + Str.String(newNode.pID)
			return retVal
		end
		
		res = $LLIApi.NodeUtil.WorldPermDisable( prgCtx.DSession(), newNode )
		if ( !res.OK )	
			retVal.ok = false
			retVal.errMsg = "Cannot clear public access permissions, nodeID = " + Str.String(newNode.pID)
			return retVal	
		end
		
		// get permissions from template
		Object		newllnode = $LLIApi.LLNodeSubsystem.GetItem( inheritNode.pSubType )
		res = newllnode.NodeRightsGet(inheritNode)
		if ( !res.OK )
			retVal.ok = false
			retVal.errMsg = "Cannot get template permissions"
			return retVal
		end
		
		List permissionsList = {}
		Assoc addEntry
		Dynamic perm
		for perm in res.Rights
			addEntry = Assoc.CreateAssoc()
			addEntry.Type = $LLIApi.UpdateRightAdd		//	Add ACL.
			//addEntry.PermType = DAPI.PERMTYPE_ACL
			addEntry.PermType = perm.PermType
			addEntry.RightID = perm.RightID
			addEntry.Permissions = perm.Permissions
			
			permissionsList = { @permissionsList, addEntry }
		end
		//set permissions
		res = llnode.NodeRightsUpdate( newNode, permissionsList )
		if !res.OK
			retVal.ok = false
			retVal.errMsg = "Cannot set permissions! " + res.errMsg
			return retVal
		end
		
		return retVal
	end
	
	function Assoc GetDefaultSchedule(Integer UserID, Integer AgenID, String AgenName = Undefined)
		
		Assoc sched = Assoc.CreateAssoc()
		
		sched.UserID 	= UserID					// user who owns the agent
		sched.AgentID 	= AgenID					// the agents id
		sched.MonthMask = 0							// not used
		sched.DayMask 	= 127						// every day
		sched.HourMask 	= 4							// at 2 am
		sched.MinuteMask = 1
		sched.TimeZoneOffset = 0					// not used
		sched.Enabled = 0							// turn it of
		sched.ParamInt1 = 0							// Specify the parameter what the Agent need for
		sched.ParamInt2 = undefined
		sched.ParamStr3 = undefined
		sched.ParamStr4 = undefined
		sched.NextTime = undefined
		sched.ReportID = undefined
		sched.ReportOptions = undefined
		sched.TransportID = undefined
		sched.MsgAddress = undefined
		sched.MsgType = undefined
		sched.AgentName  = AgenName
		
		return sched
	end
	
	function boolean isExistEmployeeCategory( object prgCtx, assoc fData, integer employeeCatID )
		list tmpCat
		boolean catExists = false
		for tmpCat in assoc.Keys(fData)
			if employeeCatID in tmpCat
				catExists = true
				break
			end
		end
		return catExists
	end
	
	private function void _testSapConnect()
		Assoc ip = assoc{"I_ID":assoc{"name":"I_ID", "value": Undefined}}
		String op = "ET_DATA"
		List fms = {
		assoc{"name":"ZFM_HR205_GET_JOBS", "ok":true, "errMsg":"", "data":Undefined},
		assoc{"name":"ZFM_HR205_GET_DEPARTMENTS", "ok":true, "errMsg":"", "data":Undefined},
		assoc{"name":"ZFM_HR205_GET_DIVISIONS", "ok":true, "errMsg":"", "data":Undefined},
		assoc{"name":"ZFM_HR205_GET_CONTRACT_TYPES", "ok":true, "errMsg":"", "data":Undefined},
		assoc{"name":"ZFM_HR205_GET_COMPANIES", "ok":true, "errMsg":"", "data":Undefined}}
		
		Assoc fm
		for fm in fms
			Assoc 		SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams(
								$sscommon.Utils.GetAdminPrgCtx(),
								"KD6",
								"",
								fm.name,
								ip,
								op )
			if SAPData.ok
				fm.data = SAPData.SAPReturn
			else
				fm.ok = false
				fm.errMsg = SAPData.errMsg
			end
			String message = Str.Format("%1 %2 rows: %3, firsRow: %4", fm.name, Str.Tab(), Length(fm.data), Str.String(fm.data[1]))
			echo(message)
		end
	end
	
	function assoc runUpdatePermissionsFromOrgChartChangesAgent( Object prgCtx)
		
		String logFile = KPOHR::Agent::UpdatePermissionsFromOrgChartChanges.fLogFile
		Dynamic res
		Assoc	retVal = Assoc{'ok':true, 'errMsg':Undefined}
		
		Assoc erSettings = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx )
		Assoc agentSettings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'UpdatePermissionsFromOrgChartAgentSettings' )
		
		String url = erSettings.GetUpdatesService
		Assoc headers = assoc{"Authorization": "Basic " + Str.ToBase64( erSettings.UserServiceAcountLogin + ":" + erSettings.UserServiceAcountPassword )}
		
		
		Dynamic response = $kpointegrations.WebUtils.Request(Undefined,  //protocol
															Undefined, //host
															Undefined, //port 
															url,  //full url
															'GET',
															headers)
		
		
		if !response.ok
			retVal = assoc{"ok":false, "errMsg":Str.format("URL: %1 : %2", url, response.errMsg)}
			return retVal
		end
		
		if response.data.code != 200
			retVal = assoc{"ok":false, "errMsg":Str.Format("URL: %4 %1 %2: %3", response.data.code, response.data.codeDescr, response.data.body, url)}
			return retVal
		end
		
		Assoc bodyRes = Web.FromJson(response.data.body)
		if bodyRes.status < 0
			retVal.ok = false
			retVal.errMsg = Str.format("URL: %1 : %2", url, bodyRes.Error)
			return retVal
		end
		
		List items = bodyRes.Result
		
		$SSCOMMON.Utils.AgentLog(str.format( "Received items count: %1", length(items) ), logFile)
		
		Assoc item
		
		assoc cs = $KPOHR.SettingsUtils.getEmployeeAttrsMapSettings( prgCtx )
		if( !cs.ok )
			return cs
		end
		Integer employeeNumber
		String sqlStr 
		Dynamic dr
		for item in items
			
			employeeNumber = item.Person.EmployeeNumber
			
			sqlStr = "select dt.DataID, dt.SubType, dt.Name from DTree dt " + \
				" inner join LLAttrData ll on ll.ID = dt.DataID and ll.VerNum = dt.VersionNum and ll.DefID = %1 and ll.AttrID = %2 " + \
				" where ll.ValInt = %3 order by dt.SubType desc"
			sqlStr = str.format( sqlStr, erSettings.CategoryID, erSettings.AttrEmployeeNumberID, employeeNumber )
			assoc dres = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !dres.ok )
				retVal.ok = false
				retVal.errMsg = str.format("employeeNumber: %1, %2", employeeNumber, dres.errMsg)
				return retVal
			end
			if agentSettings.debugMode
				$SSCOMMON.Utils.AgentLog(str.format( "employee: %1, docs: %2", employeeNumber, length(dres.data) ), logFile)
			end
			if( dres.ok && length( dres.data ) == 0 )
				continue
			end
			for dr in dres.data
				if agentSettings.debugMode
					$SSCOMMON.Utils.AgentLog(str.format( "DataID: %1, SubType: %2, name: %3", dr.DataID, dr.SubType, dr.Name ), logFile)
				end
				integer nodeID = dr.DataID
				dynamic node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, nodeID )
				if( isError( node ) )
					$SSCOMMON.Utils.AgentLog(str.format( "Skipped DataID: %1, SubType: %2, name: %3, error: %4", dr.DataID, dr.SubType, dr.Name, Str.String(node) ), logFile)
					continue
				end
				assoc nres = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, node, true )
				if !nres.ok
					$SSCOMMON.Utils.AgentLog(str.format( "Skipped DataID: %1, SubType: %2, name: %3, error: %4", dr.DataID, dr.SubType, dr.Name, nres.errMsg ), logFile)
					continue
				end
				Object attrData = nres.AttrData
				
				assoc rRes = $KPOHR.Utils.ChangeEmployeePermissions( prgCtx, node, attrData, Undefined, Undefined, item )
				if !rres.ok
					$SSCOMMON.Utils.AgentLog(str.format( "Skipped DataID: %1, SubType: %2, name: %3, error: %4", dr.DataID, dr.SubType, dr.Name, rres.errMsg ), logFile)
					continue
				end				 
			end
		end
		
		if( agentSettings.purgeQueue )
			url = erSettings.PurgeUpdatesService
							
			response = $kpointegrations.WebUtils.Request(Undefined,  //protocol
														Undefined, //host
														Undefined, //port 
														url, //full url
														'GET',
														headers)
			
			
			if !response.ok
				retVal = assoc{"ok":false, "errMsg":Str.format("URL: %1 : %2", url, res.errMsg)}
				return retVal
			end
			
			if response.data.code != 200
				retVal = assoc{"ok":false, "errMsg":Str.Format("URL: %4 %1 %2: %3", response.data.code, response.data.codeDescr, response.data.body, url)}
				return retVal
			end
			
			bodyRes = Web.FromJson(response.data.body)
			if bodyRes.status < 0
				retVal.ok = false
				retVal.errMsg = Str.format("URL: %1 : %2", url, bodyRes.Error)
				return retVal
			end
			
			if agentSettings.debugMode
				$SSCOMMON.Utils.AgentLog("OrgChart queue purged", logFile)
			end
					
		else
			$SSCOMMON.Utils.AgentLog("purgeQueue = false", logFile)
		end
		
		
		return assoc{ "ok": true, "errMsg":""}
	end
	
	script runDictSyncAgent
		function assoc runDictSyncAgent(Object prgCtx)
			string	logFile = "C:\OPENTEXT\logs\agents\DictSyncAgent.txt"
			assoc	ret = assoc{ "ok": true, "errMsg":""}
			$SSCOMMON.Utils.AgentLog( "Agent start *****", logFile)
			Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'DictSyncAgentSettings' )
			if IsUndefined(settings) || !IsFeature(settings, "fms")
				$SSCOMMON.Utils.AgentLog( "Err: Cant read settings", logFile)
				ret.ok = false
				return ret
			end
			
			if Length(settings.fms) == 0
				$SSCOMMON.Utils.AgentLog( "Err: empty settings", logFile)
				ret.ok = false
				return ret
			end
			
			Assoc fm
			for fm in settings.fms
				Assoc ip = assoc{fm.input:assoc{"name":fm.input, "value": Undefined}} //Undefined = all data
				String op = fm.result
				Assoc rfcKeys = assoc{}
				Assoc dbKeys = assoc{}
				
				Assoc mergeItem
				
				for mergeItem in fm.merge
					rfcKeys.(mergeItem.res) = mergeItem.db
					dbKeys.(mergeItem.db) = mergeItem.res
				end
				
				$SSCOMMON.Utils.AgentLog( Str.Format("Call RFC: %1, SAPID: %2", fm.rfc, fm.sap), logFile)
				Assoc 		SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams(
								$sscommon.Utils.GetAdminPrgCtx(), 
								fm.sap,
								"",
								fm.rfc,
								ip,
								op)
				if SAPData.ok
					fm.ok = true
					fm.data = SAPData.SAPReturn
					$SSCOMMON.Utils.AgentLog( Str.Format("SAPReturn: %1 rows", Length(fm.data)), logFile)
				else
					fm.ok = false
					fm.errMsg = SAPData.errMsg
					$SSCOMMON.Utils.AgentLog( Str.Format("Err: %1", fm.errMsg), logFile)
					continue
				end
				
				Record dataRow
				Integer insertedCounter = 0, updatedCounter = 0
				for dataRow in fm.data
					
					String insertFields = "", insertParams = ""
					List insertValues = {}
					String rfcKey
					//prepare insert params and values
					Integer pCounter = 1
					for rfcKey in Assoc.Keys(rfcKeys)
						insertFields += rfcKeys.(rfcKey) + ", "
						if IsDefined(dataRow.(rfcKey)) && Length(dataRow.(rfcKey)) > 255
							dataRow.(rfcKey) = dataRow.(rfcKey)[:255] //cut by 255 characters, because we no need to use more
						end
						insertValues = {@insertValues, dataRow.(rfcKey)} 
						insertParams += Str.Format(":A%1, ", Str.String(pCounter))
						pCounter += 1
					end
					//prepare update params and values
					String updateSet = ""
					List updateValues = {}
					pCounter = 1
					for mergeItem in fm.merge
						if mergeItem.db == "Attr_SapKey"
							continue
						else
							updateSet += Str.Format("%1 = :A%2, ", mergeItem.db, Str.String(pCounter))
							if IsDefined(dataRow.(mergeItem.res)) && Length(dataRow.(mergeItem.res)) > 255
								dataRow.(mergeItem.res) = dataRow.(mergeItem.res)[:255] //cut by 255 characters, because we no need to use more
							end
							updateValues = {@updateValues, str.trim( dataRow.(mergeItem.res) ) }
							pCounter += 1
						end
					end
					updateSet = updateSet[:-3] //trim last ", "
					
					//prepare all statements
					String selectStmt = Str.Format("select Attr_SapKey from %1 where Attr_SapKey = N'%2'", fm.dbTable, dataRow.(dbKeys.Attr_SapKey))
					String insertStmt = Str.Format("insert %1(%2 showInAttr, showInSearch) values (%3 1, 1)", fm.dbTable, insertFields, insertParams)
					String updateStmt = Str.Format("update %1 SET %2 where Attr_SapKey = N'%3'", fm.dbTable, updateSet, dataRow.(dbKeys.Attr_SapKey))
					
					//check exist row
					Assoc 	dbResult = $SSCommon.Utils.execSQL( prgCtx, this, selectStmt )
					if !dbResult.ok
						$SSCOMMON.Utils.AgentLog(Str.Format("Err: Cant select row for check from db: %1", dbResult.errMsg), logFile)
						ret.ok = false
						return ret
					end
					if Length( dbResult.data ) == 0
						//insert
						dbResult = $SSCommon.Utils.execSQL( prgCtx, this, insertStmt, false, insertValues)
						if !dbResult.ok
							$SSCOMMON.Utils.AgentLog(Str.Format("Err: Cant insert to db: <%1> %2", insertStmt, dbResult.errMsg), logFile)
						end
						if dbResult.data == 1
							insertedCounter += 1
						end
					elseif Length( dbResult.data ) == 1
						//update
						dbResult = $SSCommon.Utils.execSQL( prgCtx, this, updateStmt, false, updateValues)
						if !dbResult.ok
							$SSCOMMON.Utils.AgentLog(Str.Format("Err: Cant update in db: <%1> %2", updateStmt, dbResult.errMsg), logFile)
						end
						if dbResult.data == 1
							updatedCounter += 1
						end
					else
						// wtf? we have more than one record by key field
						$SSCOMMON.Utils.AgentLog(Str.Format("Err: we have more than one record by key field: %1", selectStmt), logFile)
						continue
					end
					
				end
				$SSCOMMON.Utils.AgentLog( Str.Format("Table: %1, inserted: %2, updated: %3", fm.dbTable, insertedCounter, updatedCounter), logFile)
			end
			
			$SSCOMMON.Utils.AgentLog( "Agent end *****", logFile)
			return ret
		end
		
	endscript
	
	public function Assoc GetRecordIdBySapKey(Object prgCtx, Dynamic wsPropertyValue, Assoc fm)
		Assoc ret = assoc{"ok":false, "value":wsPropertyValue}
		string	logFile = "C:\OPENTEXT\logs\agents\DictSyncAgent.txt"
		String selectStmt = Str.Format("select Attr_RecordID from %1 where Attr_SapKey = N'%2'", fm.dbTable, wsPropertyValue)
		Assoc 	dbResult = $SSCommon.Utils.execSQL( prgCtx, this, selectStmt )
		if !dbResult.ok
			$SSCOMMON.Utils.AgentLog(Str.Format("Err: GetRecordIdBySapKey: Cant select row from db %1: %2", fm.dbTable, dbResult.errMsg), logFile)
			ret.ok = false
			return ret
		end
		if Length( dbResult.data ) == 0
			$SSCOMMON.Utils.AgentLog(Str.Format("Err: GetRecordIdBySapKey: Cant find dictionary key <%1> in table <%2>", wsPropertyValue, fm.dbTable), logFile)
			ret.ok = false
			return ret
		end
		ret.value = Str.String(dbResult.data[1].Attr_RecordID)
		ret.ok = true
		return ret
	end
	
	public function Assoc ChangeParamInURL(String url, String paramToReplace = "kpohr_param")
		//url = "&kpohr_param=source_bw&dffdfd"
		Assoc ret = assoc{"ok":false, "value":url}
		Integer paramPos = Str.Locate(url, paramToReplace)
		String newUrl = "", newParamKey = ""
		List params = {}
		if IsDefined(paramPos)
			List elements = Str.Elements(url, "&")
			String element
			for element in elements
				if Length(element) == 0
					continue
				end
				List localElements = Str.Elements(element, "=")
				if Length(localElements) == 2
					if localElements[1] == paramToReplace
						newParamKey = localElements[2]
					end
					params = {@params, Assoc{"key":localElements[1], "value":localElements[2]}}
				elseif Length(localElements) == 1
					params = {@params, Assoc{"key":localElements[1], "value":""}}
				end
			end
			
			Assoc param
			for param in params
				if param.key == newParamKey
					continue //remove duplicate param
				end
				if param.key == paramToReplace
					continue // we no need it in result
				end
				newUrl += param.key + "=" + param.value + "&"
			end
			
			newUrl += newParamKey + "="
			ret.ok = true
			ret.value = newUrl
		end
		return ret
	end
end
