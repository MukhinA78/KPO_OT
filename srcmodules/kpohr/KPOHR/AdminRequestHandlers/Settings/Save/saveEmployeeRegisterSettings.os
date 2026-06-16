package KPOHR::AdminRequestHandlers::Settings::Save

public object saveEmployeeRegisterSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	
	override	Boolean	fEnabled = true
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
				
				
		dynamic		data = Web.FromJSON( request.data )
		if ( !isDefined( data ) || !isNotError( data ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( Assoc{"ok":false, "errMsg":"Incorrect data for save."} ) )
		end
		Assoc		retVal
		Dynamic		res
		Object		prgCtx	 = .PrgSession()
		
		retVal.ok = true 
		retVal.errMsg = undefined
		
		//dynamic chData = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx )
		
		//if( isError( chData ) || !isFeature( chData, "ID_REFERENCE_TYPE" ) )
		//	data.ID_REFERENCE_TYPE = $OTSAPXECM.Db.GetNextSequenceNumber( prgCtx, 'ID_REFERENCE_TYPE' )
		//end
		
		res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpohr', 'EmployeeRegister', data )
		
		// Save data to [KPO_HR_PermissionsMapping]
		dynamic rec
		RecArray permRowsRes = RecArray.Create( {"ClassificationId", "DocumentTypeId", "GroupOrRole", "Permission" } )
		for rec in data.PermRows 
			if( rec.Perm_Classif && rec.Perm_DocType && rec.Perm_Group && rec.Perm_Perm )
				RecArray.AddRecord( permRowsRes, { 
					( rec.Perm_Classif ) ? rec.Perm_Classif : -1, 
					( rec.Perm_DocType ) ? rec.Perm_DocType : -1, 
					( rec.Perm_Group ) ? rec.Perm_Group : '', 
					( rec.Perm_Perm ) ? rec.Perm_Perm  :-1
				} )
			end
		end
		string sqlDel = "delete from [KPO_HR_PermissionsMapping]"
		Assoc resRerm = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlDel );
		if( resRerm.ok )
			string	sqlIns = " insert into [KPO_HR_PermissionsMapping] ( [ClassificationId],[DocumentTypeId],[GroupOrRole],[Permission]) "
			sqlIns += " values ( :A1, :A2, :A3, :A4 )"
			resRerm = $SSCOMMON.Utils.execSQLN( prgCtx, this, sqlIns, permRowsRes, true )
		end
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Settings not saved"
		end
		
		// save to cache <<
		Assoc	ret, map
		Dynamic 	commonSettings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'EmployeeRegister' )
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
				"GetUpdatesService" : "",
				"PurgeUpdatesService" : "",
				"PermRows" : {},	
				"personClassificationMap" :	Assoc{ 'Expat':{undefined},'National':{undefined},'Student':{undefined}},
				"RenamedtemplatesRows" : {},	
				"UserService" : "",
				"UserServiceAcountLogin" : "",
				"UserServiceAcountPassword" : ""
			}
		end
		
		string 		sqlStr = "select [Attr_Type] as RenameDocumentType, [Attr_NameTemplate] as RenameValueTemplate from [KPO_HR_E_DocumentTypes]"
		Assoc 		renamedTemplatesRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr ) 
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
		$LLIAPI.MemcachedUtil.SetValue( prgCtx, "EmployeeRegisterSettings", "settings", ret )
		//>>
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( retVal ) )
	end
end
