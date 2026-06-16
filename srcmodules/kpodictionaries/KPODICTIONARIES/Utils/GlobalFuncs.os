package KPODICTIONARIES::Utils

public object GlobalFuncs inherits KPODICTIONARIES::Root
	
	public function Assoc GetDictionaryRemarkRecords(Object prgCtx, Integer GroupID)  //getDocumentTypeByCode
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults, item, DictParams
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Integer				paramsID, DictID, i = 1
		
		thisAssoc.GroupID = GroupID
		
		String	DictionaryTablename = "", \
				currentPrimaryKey = "TablePrimaryKey", \
				sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'GetDictionaryRemarkRecords'", \
				sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
				sqlGetGFDictParamsStr = "", \
				sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
				sqlGetGFDictTable = "", \
				sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
				sqlGetCurrentPk = "", \
				sqlSearchDataResultTmpl	= "select * from %1 where %2", \
				sqlSearchDataResult = "", \
				whereStr = ""
		
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <GetDictionaryRemarkRecords>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <GetDictionaryRemarkRecords>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <GetDictionaryRemarkRecords>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			for item in DictParams
				
				if (i > 1)
					whereStr += " and "
				end
				if (Type(thisAssoc.(item.paramName)) == StringType)
						
					whereStr = item.fieldName + " = N'" + thisAssoc.(item.paramName) + "'"
				else				
					whereStr = item.fieldName + " = " + Str.String(thisAssoc.(item.paramName))
				end
				i += 1
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc geLocatorCodeOfLocators(Object prgCtx, Integer RecordID, Dynamic LocatorCode)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID
		
		thisAssoc.RecordID = RecordID
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'geLocatorCodeOfLocators'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <geLocatorCodeOfLocators>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <geLocatorCodeOfLocators>.'
			end
		end
		if (retVal.OK)
		
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <geLocatorCodeOfLocators>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			
			Dynamic	valKey
			for item in DictParams
				
				if (item.paramName == 'RecordID')
					
					whereStr = item.fieldName + " = " + Str.ValueToString(thisAssoc.(item.paramName))
				end
				if (item.paramName == 'LocatorCode')
					
					valKey = item.fieldName
				end
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				retVal.value = dbResults[1].(valKey)
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getAreaCodeOfAreas(Object prgCtx, Integer RecordID, Dynamic AreaCode, Dynamic LocatorCode)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID
		
		thisAssoc.RecordID = RecordID
		thisAssoc.AreaCode = AreaCode
		thisAssoc.LocatorCode = LocatorCode
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getAreaCodeOfAreas'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getAreaCodeOfAreas>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getAreaCodeOfAreas>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getAreaCodeOfAreas>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
			
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			
			Dynamic	valKey, valName
			for item in DictParams
				
				if (item.paramName == 'RecordID')
				
					whereStr = item.fieldName + " = " + Str.ValueToString(thisAssoc.(item.paramName))
				end
				if (item.paramName == 'AreaCode')
				
					valKey = item.fieldName
				end
				if (item.paramName == 'LocatorCode')
					
					valName = item.fieldName
				end
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				retVal.value = dbResults[1].(valKey)
				retVal.valueName = dbResults[1].(valName)
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getContactPersonOfExternalOrgByRecordID(Object prgCtx, Integer RecordID, String Attr_fio, String Attr_Email, String Attr_Position, String Url = "")
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				DictParams, ResultRec
		Integer				paramsID, DictID
		
		thisAssoc.RecordID = RecordID
		
		String				sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getContactPersonOfExternalOrgByRecordID'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = ""
		
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			//sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			//sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getExternalOrgByRecordID>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getExternalOrgByRecordID>.'	
			end
		end
		
		if (retVal.OK)
		
			Dynamic		filtersValueData	=	undefined, sortData = undefined
			Dynamic		dictType			=	$KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, DictID)
			Assoc		colAssocData		=	$KPODICTIONARIES.Utils.getCurrentDictionaryColumns(prgCtx, DictID, dictType, filtersValueData)
			
			Assoc		Data = $KPODICTIONARIES.Utils.getCurrentDictionaryData(prgCtx, DictID, dictType, colAssocData, 1 , 1, filtersValueData, sortData, Url, false)
			if (Data.OK)
				
				Dynamic item0, item1, fieldName, fieldEmail, fieldFIO, fieldPosition
				for item0 in DictParams
					
					if (item0.paramName == 'RecordID')
						
						fieldName = item0.fieldName
					end
					if (item0.paramName == 'Attr_fio')
						
						fieldFIO = item0.fieldName
					end
					if (item0.paramName == 'Attr_Email')
						
						fieldEmail = item0.fieldName
					end
					
					if (item0.paramName == 'Attr_Position')
						
						fieldPosition = item0.fieldName
					end
				end
				
				retVal.OK = FALSE
				retVal.errMsg = "Error. Can't find record."
				for item1 in Data.rawData
					
					if (item1.(fieldName) == RecordID)
						
						ResultRec = item1
						
						retVal.OK = TRUE
						retVal.errMsg = ""
						retVal.Attr_fio = Web.Unescape(ResultRec.("ReferenceTableFieldPrefix_1_" + fieldFIO))
						retVal.Attr_Email = Web.Unescape(ResultRec.("ReferenceTableFieldPrefix_1_" + fieldEmail))
						retVal.Attr_Position = Web.Unescape(ResultRec.("ReferenceTableFieldPrefix_1_" + fieldPosition))
						break
					end
				end
			end
		end	
		
		return retVal
	end
	
	public function Assoc getContractPersonByCode(Object prgCtx, Integer RecordID) //, String Attr_fio, String Attr_Email, String Attr_Position, String Url = "")
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID
		
		thisAssoc.RecordID = RecordID
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getContractPersonByCode'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getStatusOfStatuses>.'	
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getStatusOfStatuses>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
			
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getStatusOfStatuses>.'	
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			
			//Dynamic	Ru_StatusKey, En_StatusKey
			
			for item in DictParams			
				
				if (item.paramName == 'RecordID')
				
					whereStr = item.fieldName + " = " + Str.ValueToString(thisAssoc.(item.paramName))
				end
				/*if (item.paramName == 'Ru_Status')
				
					Ru_StatusKey = item.fieldName
				end
				if (item.paramName == 'En_Status')
				
					En_StatusKey = item.fieldName
				end */
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults[1]//.(valKey)
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		////////////////////////////////////////////////////////////////////
		/*if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			//sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			//sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
		
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getExternalOrgByRecordID>.'	
		end
		
		if (retVal.OK)
		
			if (dbConnect.StartTrans())
		
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				DictParams = dbResults
			else
		
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getExternalOrgByRecordID>.'	
			end
		end
		
		
		if (retVal.OK)
		
			Dynamic		filtersValueData	=	undefined, sortData = undefined
			Dynamic		dictType			=	$KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, DictID)
			Assoc		colAssocData		=	$KPODICTIONARIES.Utils.getCurrentDictionaryColumns(prgCtx, DictID, dictType, filtersValueData)
			
			Assoc		Data = $KPODICTIONARIES.Utils.getCurrentDictionaryData(prgCtx, DictID, dictType, colAssocData, 1 , 1, filtersValueData, sortData, Url, false)
			if (Data.OK)
			
				Dynamic item0, item1, fieldName, fieldEmail, fieldFIO, fieldPosition
				for item0 in DictParams
					
					if (item0.paramName == 'RecordID')
					
						fieldName = item0.fieldName
					end
					if (item0.paramName == 'Attr_fio')
					
						fieldFIO = item0.fieldName
					end
					if (item0.paramName == 'Attr_Email')
					
						fieldEmail = item0.fieldName
					end
					
					if (item0.paramName == 'Attr_Position')
					
						fieldPosition = item0.fieldName
					end
				end
				
				retVal.OK = FALSE
				retVal.errMsg = "Error. Can't find record."
				for item1 in Data.rawData
				
					if (item1.(fieldName) == RecordID)
						
						ResultRec = item1
						
						retVal.OK = TRUE
						retVal.errMsg = ""
						retVal.Attr_fio = Web.Unescape(ResultRec.("ReferenceTableFieldPrefix_1_" + fieldFIO))
						retVal.Attr_Email = Web.Unescape(ResultRec.("ReferenceTableFieldPrefix_1_" + fieldEmail))
						retVal.Attr_Position = Web.Unescape(ResultRec.("ReferenceTableFieldPrefix_1_" + fieldPosition))
						break
					end
				end
			end
		end	*/
		
		return retVal
	end
	
	public function Assoc getDisciplineCodeOfDisciplines(Object prgCtx, Integer RecordID, Dynamic DisciplineCode)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID
		
		thisAssoc.RecordID = RecordID

		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getDisciplineCodeOfDisciplines'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getDisciplineCodeOfDisciplines>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getDisciplineCodeOfDisciplines>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getDisciplineCodeOfDisciplines>.'
			end
		end
		if (retVal.OK)
		
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			
			Dynamic	valKey
			for item in DictParams
				
				if (item.paramName == 'RecordID')
				
					whereStr = item.fieldName + " = " + Str.ValueToString(thisAssoc.(item.paramName))
				end
				if (item.paramName == 'DisciplineCode')
				
					valKey = item.fieldName
				end
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults[1].(valKey)
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getDocTypeCodeOfDocTypes(Object prgCtx, Integer RecordID, Dynamic DocTypeCode, Dynamic DocTypeName)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID
		
		thisAssoc.RecordID = RecordID
		thisAssoc.DocTypeCode = DocTypeCode
		thisAssoc.DocTypeName = DocTypeName
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getDocTypeCodeOfDocTypes'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getDocTypeCodeOfDocTypes>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getDocTypeCodeOfDocTypes>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getDocTypeCodeOfDocTypes>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			
			Dynamic	valKey, valName
			for item in DictParams
				
				if (item.paramName == 'RecordID')
				
					whereStr = item.fieldName + " = " + Str.ValueToString(thisAssoc.(item.paramName))
				end
				if (item.paramName == 'DocTypeCode')
				
					valKey = item.fieldName
				end
				if (item.paramName == 'DocTypeName')
				
					valName = item.fieldName
				end
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults[1].(valKey)
				retVal.valueName = dbResults[1].(valName)
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getDocumentTypeByCode(Object prgCtx, String Code)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID, i = 1
		
		thisAssoc.Code = Code
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getDocumentTypeByCode'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
		
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getDocumentTypeByCode>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getDocumentTypeByCode>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getDocumentTypeByCode>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			for item in DictParams
				
				if (i > 1)
					whereStr += " and "
				end
				if (Type(thisAssoc.(item.paramName)) == StringType)
						
					whereStr = item.fieldName + " = N'" + thisAssoc.(item.paramName) + "'"
				else
					
					whereStr = item.fieldName + " = " + Str.ValueToString(thisAssoc.(item.paramName))
				end
				i += 1
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'	
			end
		end
		
		return retVal
	end
	
	public function Assoc getDocumentTypeByName(Object prgCtx, String Name)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID, i = 1
		
		thisAssoc.Name = Name
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getDocumentTypeByName'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getDocumentTypeByName>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getDocumentTypeByName>.'
			end
		end
		if (retVal.OK)
		
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getDocumentTypeByName>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			for item in DictParams
				
				if (i > 1)
					whereStr += " and "
				end
				if (Type(thisAssoc.(item.paramName)) == StringType)
						
					whereStr = item.fieldName + " = N'" + thisAssoc.(item.paramName) + "'"
				else
					
					whereStr = item.fieldName + " = " + thisAssoc.(item.paramName)
				end
				i += 1
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getExternalOrgByCode(Object prgCtx, String Code)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID, i = 1
		
		thisAssoc.Code = Code
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getExternalOrgByCode'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getExternalOrgByCode>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getExternalOrgByCode>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getExternalOrgByCode>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			for item in DictParams
				
				if (i > 1)
					whereStr += " and "
				end
				if (Type(thisAssoc.(item.paramName)) == StringType)
					
					whereStr = item.fieldName + " = N'" + thisAssoc.(item.paramName) + "'"
				else
					
					whereStr = item.fieldName + " = " + thisAssoc.(item.paramName)
				end
				i += 1
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getExternalOrgByName(Object prgCtx, String Name)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID, i = 1
		
		
		
		thisAssoc.Name = Name
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getExternalOrgByName'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
		
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getExternalOrgByName>.'
		end
		
		if (retVal.OK)
		
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getExternalOrgByName>.'	
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getExternalOrgByName>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			for item in DictParams
				
				if (i > 1)
					whereStr += " and "
				end
				if (Type(thisAssoc.(item.paramName)) == StringType)
					
					whereStr = "UPPER ("+ item.fieldName + ") LIKE(N'%" + Str.Upper(thisAssoc.(item.paramName)) + "%') "
					// =N'" + thisAssoc.(item.paramName) + "'"
				else
					
					whereStr = item.fieldName + " = " + thisAssoc.(item.paramName)
				end
				i += 1
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getExternalOrgByRecordID(Object prgCtx, Integer RecordID)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID, i = 1
		
		thisAssoc.RecordID = RecordID
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getExternalOrgByRecordID'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getExternalOrgByRecordID>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getExternalOrgByRecordID>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getExternalOrgByRecordID>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			for item in DictParams
				
				if (i > 1)
					whereStr += " and "
				end
				if (Type(thisAssoc.(item.paramName)) == StringType)
						
					whereStr = item.fieldName + " = N'" + thisAssoc.(item.paramName) + "'"
				else
					
					whereStr = item.fieldName + " = " + Str.ValueToString(thisAssoc.(item.paramName))
				end
				i += 1
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getLanguageByCode(Object prgCtx, String Code)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID, i = 1
		
		thisAssoc.Code = Code
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getLanguageByCode'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
		
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getLanguageByCode>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getLanguageByCode>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getLanguageByCode>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			for item in DictParams
				
				if (i > 1)
					whereStr += " and "
				end
				if (Type(thisAssoc.(item.paramName)) == StringType)
						
					whereStr = item.fieldName + " = N'" + thisAssoc.(item.paramName) + "'"
				else
					
					whereStr = item.fieldName + " = " + thisAssoc.(item.paramName)
				end
				i += 1
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getLanguageByName(Object prgCtx, String Name)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID, i = 1
		
		thisAssoc.Name = Name
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getLanguageByName'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getLanguageByName>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getLanguageByName>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getLanguageByName>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
			
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			for item in DictParams
				
				if (i > 1)
					whereStr += " and "
				end
				if (Type(thisAssoc.(item.paramName)) == StringType)
						
					whereStr = item.fieldName + " = N'" + thisAssoc.(item.paramName) + "'"
				else
					
					whereStr = item.fieldName + " = " + thisAssoc.(item.paramName)
				end
				i += 1
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getLanguageCodeOfLanguages(Object prgCtx, Integer RecordID, Dynamic LangCode)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID
		
		thisAssoc.RecordID = RecordID
		thisAssoc.LangCode = LangCode
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getLanguageCodeOfLanguages'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getLanguageCodeOfLanguages>.'	
		end
		
		if (retVal.OK)
		
			if (dbConnect.StartTrans())
		
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getLanguageCodeOfLanguages>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getLanguageCodeOfLanguages>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			Dynamic	valKey
			for item in DictParams
				
				if (item.paramName == 'RecordID')
				
					whereStr = item.fieldName + " = " + Str.ValueToString(thisAssoc.(item.paramName))
				end
				if (item.paramName == 'LangCode')
				
					valKey = item.fieldName
				end
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
			
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				retVal.value = dbResults[1].(valKey)
			else
			
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getOwnerCodeOfDocumentsOwners(Object prgCtx, Integer RecordID, Dynamic OwnerCode)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID
		
		thisAssoc.RecordID = RecordID
		thisAssoc.OwnerCode = OwnerCode
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getOwnerCodeOfDocumentsOwners'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
		
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getOwnerCodeOfDocumentsOwners>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				DictParams = dbResults
			else
		
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getOwnerCodeOfDocumentsOwners>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getOwnerCodeOfDocumentsOwners>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			
			Dynamic	valKey
			for item in DictParams
				
				if (item.paramName == 'RecordID')
					
					whereStr = item.fieldName + " = " + Str.ValueToString(thisAssoc.(item.paramName))
				end
				if (item.paramName == 'OwnerCode')
					
					valKey = item.fieldName
				end
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
			
				retVal.OK = TRUE
				retVal.value = dbResults[1].(valKey)
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end
	
	public function Assoc getStatusOfStatuses(Object prgCtx, Integer RecordID, Dynamic Ru_Status, Dynamic En_Status)
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Assoc				retVal
		Dynamic				dbResults
		
		Assoc				thisAssoc = Assoc.CreateAssoc()
		Dynamic				item, DictParams
		Integer				paramsID, DictID
		
		thisAssoc.RecordID = RecordID
		thisAssoc.Ru_Status = Ru_Status
		thisAssoc.En_Status = En_Status
		
		String				DictionaryTablename = "", \
							currentPrimaryKey = "TablePrimaryKey", \
							sqlGetGFDictStr		=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'getStatusOfStatuses'", \
							sqlGetGFDictParamsStrTmpl		=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1", \
							sqlGetGFDictParamsStr = "", \
							sqlGetGFDictTableTmpl 		=	"select * from PMEDocs_DictionariesList where ID = %1" ,\
							sqlGetGFDictTable = "", \
							sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetCurrentPk = "", \
							sqlSearchDataResultTmpl	= "select * from %1 where %2", \
							sqlSearchDataResult = "", \
							whereStr = ""
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetGFDictStr)
			dbConnect.EndTrans(IsNotError(dbResults))
		end	
		
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			retVal.OK = TRUE
			paramsID = dbResults[1].ID
			DictID = dbResults[1].DictId
			sqlGetGFDictParamsStr = Str.Format(sqlGetGFDictParamsStrTmpl, paramsID)
			sqlGetGFDictTable  = Str.Format(sqlGetGFDictTableTmpl, DictID)
			sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, DictID)
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can`t find description globalmethod <getStatusOfStatuses>.'
		end
		
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictParamsStr)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictParams = dbResults
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find description parameters for globalmethod <getStatusOfStatuses>.'
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetGFDictTable)
				dbConnect.EndTrans(IsNotError(dbResults))
			end	
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				DictionaryTablename = dbResults[1].TableName
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t get dictionary table for globalmethod <getStatusOfStatuses>.'	
			end
		end
		if (retVal.OK)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				currentPrimaryKey = dbResults[1].currentPk
				retVal.PK = currentPrimaryKey
			end
			
			whereStr = ""
			
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			
			//Dynamic	Ru_StatusKey, En_StatusKey
			
			for item in DictParams
				
				if (item.paramName == 'RecordID')
				
					whereStr = item.fieldName + " = " + Str.ValueToString(thisAssoc.(item.paramName))
				end
				/*
				if (item.paramName == 'Ru_Status')
				
					Ru_StatusKey = item.fieldName
				end
				if (item.paramName == 'En_Status')
				
					En_StatusKey = item.fieldName
				end
				*/
			end
			
			sqlSearchDataResult = Str.Format(sqlSearchDataResultTmpl, DictionaryTablename, whereStr)
			
			if (dbConnect.StartTrans())
				
				dbResults = CAPI.Exec(LLConnect, sqlSearchDataResult)
				dbConnect.EndTrans(IsNotError(dbResults))
			end
			
			if (IsNotError(dbResults) && Length(dbResults) > 0)
				
				retVal.OK = TRUE
				retVal.value = dbResults[1]//.(valKey)
			else
				
				retVal.OK = FALSE
				retVal.errMsg = 'Error. Can`t find record from table for globalmethod <" + DictionaryTablename + ">.'
			end
		end
		
		return retVal
	end

end
