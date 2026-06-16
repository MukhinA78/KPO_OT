package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object exportToXlsx inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	override	String	fAction = "exportToXlsx"
	
	override function List GetPrototypes()
		
		List prototypes
		prototypes = {@prototypes,
			{'dict_id', IntegerType, 'Dictionary ID', true ,undefined},
			{'table_name', StringType, 'Table Name', true ,undefined}}
		return prototypes 
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		Integer dictId = self.fEnvelope.dict_id
		
		String sqlGetTableName = str.format("select * from PMEDocs_DictionariesList where ID=%1", dictId)
		Assoc sqlTableNameResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetTableName)
		String tableName = sqlTableNameResults.data[1].TableName
		
		String sqlGetColumns = "select n.AttrName as DisplayAttrName, a.* from [PMEDocs_DictionariesAttrs] a " +
			"inner join PMEDocs_AttrNames n on a.ID = n.ID and n.languageCode = '_en_US' "+
			"where a.[DictId] = %1 "+
			"order by a.DisplayOrder asc"
		Assoc sqlColumnsResults = $SSCOMMON.Utils.execSQL(prgCtx, this, str.format(sqlGetColumns, dictId))
		
		Assoc sqlData = $KPODICTIONARIES.Utils.getSQLs(
			prgCtx,
			dictId,
			Undefined, Undefined, Undefined, Undefined,
			Web.FromJSON(self.fEnvelope.filtersData))
		RecArray columns = RecArray.Create({"displayName", "sqlName", "dataType", "dateFormat"})
		if (!sqlData.ok)
			
			.result(self, "", sqlData)
			return
		end
		
		if (sqlData.dictType == "compound")
			
			.result(self, "", Assoc{"ok":false, "errMsg":"Currently, it's not possible to export a directory containing links to other directories. Please stay tuned for system updates."})
			return
		end
		
		Record r
		//RecArray.AddRecord(columns, {"ID", sqlData.pk, "Integer", Undefined})
		List columnNames = {}
		for r in sqlColumnsResults.data
			
			columnNames = List.SetAdd(columnNames, r.InternalAttrName)
			RecArray.AddRecord(columns, {r.DisplayAttrName, r.InternalAttrName, r.InternalDataType, r.DateFormat})
		end
		
		String query = str.format("select %1 from [%2]", Str.Join(columnNames, ", "), tableName)
		String displayedColumnSumm = "", displayedColumnTemplate = "{""name"":""%1"", ""type"":""%2"", ""linkTemplate"":""%3"", ""replacer"":""%4""}"
		String jsonDisplayedColumns = "[%1]"
		
		Integer i = 1
		for r in columns
			
			String dataType = ""
			if (r.dataType == "String")
				
				dataType = "text"
			end
			
			displayedColumnSumm += Str.Format(displayedColumnTemplate, r.sqlName, dataType, "", "")
			if (i < Length(columns))
				
				displayedColumnSumm += ", "
			end
			i+=1;
		end
		
		jsonDisplayedColumns = str.format(jsonDisplayedColumns, displayedColumnSumm)
		Assoc is = $KPODICTIONARIES.Utils.getIntegrationSettings(prgCtx)
		if (!is.ok)
			
			.result(self, "", Assoc{"ok":false, "errMsg":"Integration settings is undefined."})
			return
		end
		
		Integer exportedFolderId = is.data.exportedFolder_ID
		
		assoc authData = $KPOINTEGRATIONS.HarvesterUtils.getAuthToken(prgCtx, is.data.docHarvesterUrl + "/token", is.data.DocHarvesterUserName, is.data.DocHarvesterUserPassword)
		$KPOINTEGRATIONS.HarvesterUtils.createXLSXofQuery(
			prgCtx, authData.data.Authorization,
			Web.Escape(query),
			str.format("/otcs/cs.exe/api/v2/kpodictionaries/uploadAssyncReport/%1", tableName),
			jsonDisplayedColumns,
			"",
			prgCtx.fUsession.fUserId,
			prgCtx.fUsession.fUserName,
			is.data.docHarvesterUrl,
			exportedFolderId)
		
		.result(self, "", Assoc{"ok":true})
	end
end