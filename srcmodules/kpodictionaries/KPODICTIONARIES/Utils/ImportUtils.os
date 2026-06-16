package KPODICTIONARIES::Utils

public Object ImportUtils inherits KPODICTIONARIES::Root
	
	function void _test_importDictionaryDataFromFile()
		
		Object prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		Assoc header = Assoc{"id": 10001, "table_name": "PMEDocsDictionary_BWRoles"}
		String filePath = "C:\temp\Import_dictionary_tst.xlsx"
		Assoc res = .importDictionaryDataFromFile(prgCtx, header, filePath)
		echo(res)
	end
	
	function assoc importDictionaryDataFromFile(Object prgCtx, Assoc header, String filePath)
		
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (!isAdmin)
			
			return .err("You dont have permissions for this operation.")
		end
		
		Assoc is = $KPODICTIONARIES.Utils.getIntegrationSettings(prgCtx)
		if (!is.ok)
			
			return .err("Integration settings is undefined.")
		end
		
		assoc authData = $KPOINTEGRATIONS.HarvesterUtils.getAuthToken(prgCtx, is.data.docHarvesterUrl + "/token", is.data.DocHarvesterUserName, is.data.DocHarvesterUserPassword)
		Assoc importRes = .importDictionaryData(
			prgCtx, authData.data.Authorization,
			is.data.docHarvesterUrl,
			header,
			filePath)
			
		return assoc{"ok":importRes.ok, "errMsg": importRes.errMsg}
	end
	
	private function assoc importDictionaryData(
		object prgCtx,
		String authorizationCode,
		String url,
		Assoc header,
		String filePath)
		
		JavaObject wsClient = JavaObject.New("ru.kporestpackage.RestCall", {})
		
		if IsError(wsClient)
			
			return .err("ru.kporestpackage.RestCall not finded.")
		end
		
		Object sysPrefs = $Kernel.SystemPreferences
		String uploadDir = sysPrefs.GetPathGeneral('UploadDirectory')
		Dynamic jRes = wsClient.InvokeMethod("call", {
				url + str.format("/kpoDictionariesApi/v1/importDictionaryData/%1/%2", header.id, header.table_name),
				assoc{"Authorization" : authorizationCode },
				"POST",
				undefined,
				undefined,
				assoc{"file":filePath}, //files
				uploadDir})//upload dir
		
		return assoc{"ok":jRes}
	end
	
	function assoc importDictionaryFromFile(Object prgCtx, String filePath)
		
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (!isAdmin)
			
			return .err("You dont have permissions for this operation.")
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		
		assoc res = $KPODICTIONARIES.Utils.ParseXMLFile(prgCtx, filePath)
		if (!res.ok)
			
			return .err("Parse XML Error: " + res.errMsg)
		end
		// SQL scripts
		string createTable="CREATE TABLE [%1] ( " + \
			"%2 " + \
			"CONSTRAINT PK_%1 PRIMARY KEY CLUSTERED (%3) " + \
		") " +
		"ON [PRIMARY]"
		
		string isertToDictionariesList = "DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit) " + \
			"INSERT @Tmp SELECT %2, N'%1', %3 " +
			"SET IDENTITY_INSERT [PMEDocs_DictionariesList] ON " + \
			"MERGE INTO [PMEDocs_DictionariesList] wt " + \
			"	USING @Tmp t " + \
			"	ON wt.TableName = t.TableName " + \
			"	WHEN MATCHED THEN " + \
			"		UPDATE SET wt.DictType = t.DictType " + \
			"	WHEN NOT MATCHED THEN " + \
			"		INSERT " + \
			"			( [ID], [TableName], [DictType] ) " + \
			"		VALUES " + \
			"			(t.[ID], t.[TableName], t.[DictType]); " + \
			"SET IDENTITY_INSERT [PMEDocs_DictionariesList] OFF"
		isertToDictionariesList = str.format(isertToDictionariesList, res.data.table, res.data.id, res.data.type)
		string insertToDictionariesNames = "MERGE INTO [PMEDocs_DictNames] target " + \
			"USING ( select %1 as ID, N'%4' as languageCode ) as source " + \
			"	ON target.ID = source.ID and target.languageCode = source.languageCode" + \
			"	WHEN MATCHED THEN " + \
			"		UPDATE SET	target.DictName = N'%2', " + \
			"					target.DictDescr = N'%3', " + \
			"					target.languageCode = N'%4' " + \
			"	WHEN NOT MATCHED THEN " + \
			"		INSERT " + \
			"			( [ID], [DictName], [DictDescr], [languageCode] ) " + \
			"		VALUES ( %1, N'%2', N'%3', N'%4');"
		string insertToDictionariesAttrs = "MERGE INTO [PMEDocs_DictionariesAttrs] target " + \ 
			"USING ( select %1 as DictId, N'%2' as InternalAttrName ) as source " + \
			"	ON target.DictId = source.DictId and target.InternalAttrName = source.InternalAttrName" + \
			"	WHEN MATCHED THEN " + \
			"		UPDATE SET " +
			"			[InternalDataType] = N'%3' " + \
			"			,[DisplayOrder] = %4 " + \
			"			,[IsRequired] = %5 " + \
			"			,[IsFiltering] = %6 " + \
			"			,[IsShowInTable] = %7 " + \
			"			,[IsShowInChoice] = %8 " + \
			"			,[IsShowInAttribute] = %9 " + \
			"			,[AttrDisplayType] = %(10) " + \
			"			,[AttrValuesDivider] = %(11) " + \
			"			,[IsOrdering] = %(12) " + \
			"			,[IsAPrimaryKey] = %(13) " + \
			"			,[refDictId] = %(14) " + \
			"			,[refSubtypeId] = %(15) " + \
			"			,[IsShowInFacet] = %(16) " + \
			"			,[SortOrder] = %(17) " + \
			"			,[DateFormat] = %(18) " + \
			"			,[RootRef] = %(19) " + \
			"	WHEN NOT MATCHED THEN " + \
			"		INSERT " + \
			"			(	[DictId] " + \//1
			"				,[InternalAttrName]" + \//2
			"				,[InternalDataType] " + \//3
			"				,[DisplayOrder] " + \//4
			"				,[IsRequired] " + \//5
			"				,[IsFiltering] " + \//6
			"				,[IsShowInTable] " + \//7
			"				,[IsShowInChoice] " + \//8
			"				,[IsShowInAttribute] " + \//9
			"				,[AttrDisplayType] " + \//10
			"				,[AttrValuesDivider] " + \//11
			"				,[IsOrdering] " + \//12
			"				,[IsAPrimaryKey] " + \//13
			"				,[refDictId] " + \//14
			"				,[refSubtypeId] " + \//15
			"				,[IsShowInFacet] " + \//16
			"				,[SortOrder] " + \//17
			"				,[DateFormat] " + \//18
			"				,[RootRef] ) " + \//19
			"		VALUES ( %1, N'%2', N'%3', %4, %5, %6, %7, %8, %9, %(10), %(11), %(12), %(13), %(14), %(15), %(16), %(17), %(18), %(19) );"
		dynamic key, attrNameKey
		list attrKeys = assoc.keys(res.data.attributes)
		string sqlAttrs, pk
		list insertToDictionariesNamesSqls
		list namesKeys = assoc.keys(res.data.names)
		
		for key in namesKeys
			insertToDictionariesNamesSqls = list.setAdd(insertToDictionariesNamesSqls, \
				str.format(insertToDictionariesNames, res.data.id, \
					res.data.names.(key).name, \
					res.data.names.(key).description, \
					key)
			)
		end
		list insertToDictionariesAttrsListSQL
		string attrsNamesSubSql, attrsNamesSubSqlSum,
			attrsNamesSubSqlTmpl = "INSERT @Tmp SELECT ( SELECT t.ID " + \
			"FROM PMEDocs_DictionariesAttrs t " + \
			"WHERE t.InternalAttrName = N'%4' " + \
			"and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl " + \
			"WHERE dl.TableName = N'%1' ) ), " + \
			"N'%3',N'%2' ", \
			updateAttrsNamesSql = "DECLARE @Tmp TABLE( ID numeric(10,0), AttrName nvarchar(256), languageCode nvarchar( 11 ) ) " + \
				" %1 " + \
				"MERGE INTO [PMEDocs_AttrNames] wt " + \
				"USING @Tmp t " + \
				"ON wt.ID = t.ID and wt.languageCode = t.languageCode " + \
				"WHEN MATCHED THEN " + \
				"UPDATE SET wt.[AttrName] = t.[AttrName] " + \
				"WHEN NOT MATCHED THEN " + \
				"	INSERT " + \
				"		([ID] " + \
				"		,[AttrName] " + \
				"		,[languageCode] ) " + \
				"	VALUES " + \
				"		(t.[ID] " + \
				"		,t.[AttrName] " + \
				"		,t.[languageCode]);"
		
		for key in attrKeys
			
			list attrsNamesKeys = assoc.keys(res.data.attributes.(key).names)
			for attrNameKey in attrsNamesKeys
				
				attrsNamesSubSql = str.format(attrsNamesSubSqlTmpl, 
					res.data.table,
					attrNameKey,
					res.data.attributes.(key).names.(attrNameKey).name,
					res.data.attributes.(key).name)
				attrsNamesSubSqlSum += attrsNamesSubSql
			end
			insertToDictionariesAttrsListSQL = list.setAdd(insertToDictionariesAttrsListSQL, \
				str.format(insertToDictionariesAttrs,
					res.data.id,
					res.data.attributes.(key).name,
					res.data.attributes.(key).type,//3
					res.data.attributes.(key).displayOrder,//4
					res.data.attributes.(key).required,//5
					res.data.attributes.(key).filtering,//6
					res.data.attributes.(key).showInTable,//7
					res.data.attributes.(key).showInChoice,//8
					res.data.attributes.(key).showInAttribute,//9
					res.data.attributes.(key).displayType,//10
					(res.data.attributes.(key).divider) ? "N'" + res.data.attributes.(key).divider + "'": "N''",//11
					res.data.attributes.(key).ordering,//12
					res.data.attributes.(key).pk,//13
					(res.data.attributes.(key).refDict) ? res.data.attributes.(key).refDict : 'NULL',//14
					(res.data.attributes.(key).refSubType) ? res.data.attributes.(key).refSubType : 'NULL',//15
					res.data.attributes.(key).showInFacet,//16
					res.data.attributes.(key).sortOrder,//17
					(res.data.attributes.(key).dateFormat) ? "N'" + res.data.attributes.(key).dateFormat + "'": 'NULL',//18
					(res.data.attributes.(key).rootRef) ? res.data.attributes.(key).rootRef : 'NULL'//19
				)
			)
			if (res.data.attributes.(key).pk == '1')
				
				sqlAttrs += str.format("[%1] %2 IDENTITY, ", 
					key,
					res.data.attributes.(key).dbDataType
				)
				pk = key
			else
				sqlAttrs += str.format("[%1] %2 %3 %4, ", 
					key,
					res.data.attributes.(key).dbDataType,
					(str.upper(res.data.attributes.(key).isNull) == 'YES') ? 'NULL' : 'NOT NULL',
					(res.data.attributes.(key).defaulValue) ? str.format('DEFAULT %1', res.data.attributes.(key).defaulValue) : ''
				)
			end
			if (res.data.attributes.(key).type == 'UserAndGroups')
				sqlAttrs += str.format("[%1] %2 %3 %4, ", 
					key + "_DisplayAttrValue",
					'nvarchar(max)',
					'NULL',
					''
				)
			end
		end
		sqlAttrs += "showInAttr int NULL DEFAULT (1), " + \
					"showInSearch int NULL DEFAULT (1), "
		createTable = str.format(createTable, res.data.table, sqlAttrs, pk)
		
		createTable = str.format("IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('%1') AND type = 'U') " + \
			"BEGIN " + \
			"	EXEC( " + \
			"	'%2' " + \
			"	) " + \
			"END", res.data.table, createTable)
		
		CAPI.StartTransaction(con)
		// check exist
		string sqlCheckExist = "select ID from PMEDocs_DictionariesList where ID=%1"
		sqlCheckExist = str.format(sqlCheckExist, res.data.id)
		assoc dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlCheckExist)
		if (!dbRes.ok)
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err("Error checking exist dictionaries : " + dbRes.errMsg)
		end
		if (length(dbRes.data) > 0)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err(str.format("Error: Dictionary with ID=%1 already exist.", res.data.id))
		end
		
		dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, createTable)
		if (!dbRes.ok)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err("Error Creating Dictionary table : " + dbRes.errMsg)
		end
		
		dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, isertToDictionariesList)
		if (!dbRes.ok)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err("Error Creating Dictionary table : " + dbRes.errMsg)
		end
		
		integer i = 1
		for (i = 1; i<=length(insertToDictionariesNamesSqls); i+=1)
			
			dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, insertToDictionariesNamesSqls[i])
			if (!dbRes.ok)
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err("Error Creating Dictionary table : " + dbRes.errMsg)
			end
		end
		
		for (i = 1; i<=length(insertToDictionariesAttrsListSQL); i+=1)
			
			dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, insertToDictionariesAttrsListSQL[i])
			if (!dbRes.ok)
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err("Error Creating Dictionary Attribute : " + dbRes.errMsg)
			end
		end
		
		updateAttrsNamesSql = str.format(updateAttrsNamesSql, attrsNamesSubSqlSum)
		dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, updateAttrsNamesSql)
		if (!dbRes.ok)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err("Error Creating Dictionary Attribute Names: " + dbRes.errMsg)
		end
		
		CAPI.EndTransaction(con, CAPI.COMMIT)
		return .ok()
	end
end
