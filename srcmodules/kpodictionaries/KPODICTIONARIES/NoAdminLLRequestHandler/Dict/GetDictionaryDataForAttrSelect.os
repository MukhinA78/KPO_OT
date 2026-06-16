package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object GetDictionaryDataForAttrSelect inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {{'currentDictionaryID', IntegerType, 'currentDictionaryID', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object		prgCtx	= .PrgSession()
		String		outString, colColumnsStr, filtersColumnsStr
		Assoc		colDataStr, colAssocData, dictType = .getCurrentDictionaryType(prgCtx, r.currentDictionaryID)
		Dynamic		filtersValueData = undefined, sortData = undefined 
		
		if (IsFeature(r, 'filtersData'))
			
			filtersValueData = Web.FromJSON(r.filtersData)
		end
		
		if (IsFeature(r, 'sort'))
			
			sortData = Web.FromJSON(r.sort)
		end
		
		colAssocData		=	$KPODICTIONARIES.Utils.getCurrentDictionaryColumns(prgCtx, r.currentDictionaryID, dictType, filtersValueData)
		colColumnsStr		=	colAssocData.colJSONData.outString
		filtersColumnsStr	=	colAssocData.filtersJSONData.outString
		colDataStr			=	dictType =  $KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, r.currentDictionaryID).getCurrentDictionaryData(prgCtx, r.currentDictionaryID, dictType, colAssocData, Str.StringToValue(r.page), Str.StringToValue(r.limit), filtersValueData, sortData, .Url())
		
		//totalCount
		outString	=  "{""columnData"":"		+ colColumnsStr
		outString	+= ","
		outString	+= """OK"":"				+ 'true'
		outString	+= ","
		outString	+= """filtersData"":"		+ filtersColumnsStr
		outString	+= ","
		
		if (IsFeature(r, 'filtersData'))
			outString	+= """filtersValueData"":"	+ r.filtersData
			outString	+= ","
		end
		
		outString	+= """DicrionaryGridData"":"  	+ colDataStr.outString
		outString	+= ","
		outString	+= """totalCount"":"  			+ Str.ValueToString(colDataStr.totalCount)
		outString	+= ","
		outString	+= """currentPrimaryKey"":""" 	+ colDataStr.currentPrimaryKey + """}"
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, outString)
	end
	
	public function Assoc getCurrentDictionaryColumns(Object prgCtx, Integer currentDictionaryID, Assoc dictType, Dynamic filtersValueData)
		
		RecArray			colArr = RecArray.Create({"text", "flex", "width", "dataIndex", "renderer", "autoWidth", "xtype", "format", "sortable", "hidden", "order", "type", "editor"})
													   //"text", "width", "name", "autoWidth", "xtype", "format", "hidden", "margin","emptyText","store","valueField", "displayField"
		RecArray			filterArr = RecArray.Create({"text", "width", "name", "autoWidth", "xtype", "format", "hidden", "margin","emptyText","store","valueField", "displayField", "value"})
		
		Dynamic				rawColumns, dbResults, itemPref, item, result = Assoc.CreateAssoc()
		
		String				actualLocale = "_en_US"
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		
		String				sqlGetGridAttrs	=	"select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
												"left join PMEDocs_AttrNames as an on da.ID = an.ID " + \
												"where da.DictId = :A1 AND da.IsAPrimaryKey = 0 and IsShowInTable = 1 and an.languageCode = N'" + actualLocale + "'",\
							fieldPrefix = "", \
							selectFieldsSQLStr = "", \
							currentPK = dictType.currentPK
							
		List				dictList = {currentDictionaryID}
		Integer				i = 2, j = 1;
		if (dictType.type == 'compound')
		
			dictList = List.SetAdd(dictList, dictType.refDictId)
			if (Length(dictList) == 1)
				
				dictType.type = 'simple'
			end
		end
		
		for itemPref in dictList
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetGridAttrs, false, {itemPref});
			if (dbResults.ok)
				rawColumns = RecArray.copy(dbResults.data)
				if (dictType.type == 'compound' && i < 2)
					
					fieldPrefix = "ReferenceTableFieldPrefix_" + Str.ValueToString(itemPref) + "_";
				else
					
					fieldPrefix = ""
				end
				for item in dbResults.data
					
					if (j > 1)
						selectFieldsSQLStr += ','
					end
					if (item.InternalDataType == 'ObjectRef')
						
						item.InternalAttrName = item.InternalAttrName + '_DisplayAttrValue'
						item.IsOrdering = 0
					end
					if (item.InternalDataType != 'DictRef')
						//                                  "text",         "flex",   "width",           "dataIndex"              ,    "renderer", "autoWidth",  "xtype",  "format" ,  "sortable"       , "hidden" ,      "order"     ,  "type"  , "editor"
						RecArray.AddRecord(colArr, {item.DisplayAttrName,     1  , Undefined, fieldPrefix + item.InternalAttrName,     Undefined,     true   , Undefined, Undefined,  item.IsOrdering  ,   false  , item.DisplayOrder, Undefined, true})
					end
					if (item.IsFiltering && item.InternalDataType != 'ObjectRef' && item.InternalDataType != 'DictRef')
						
						Dynamic filtersXtype = '',\
								filtersStore = undefined,\
								filtersValueField = undefined,\
								filtersDisplayField = undefined
						if (item.InternalDataType == 'String')
							filtersXtype = "textfield"
						end
						if (item.InternalDataType == 'LongString')
							filtersXtype = "textfield"
						end
						if (item.InternalDataType == 'Integer')
							filtersXtype = "numberfield"
						end
						if (item.InternalDataType == 'ObjectRef')
							filtersXtype = "numberfield"
							//filtersStore = "SubTypeStore"
						end
						if (item.InternalDataType == 'DictRef')
							filtersXtype = "combobox"
							filtersStore = "DictsStore"
							filtersValueField = 'ID'
							filtersDisplayField = 'DisplayName_' + actualLocale
						end
						
						//filtersValueData
						Dynamic item1, filtValue = undefined;
						for item1 in filtersValueData
							
							if(item1.name == fieldPrefix + item.InternalAttrName)
								
								if(IsDefined(item1.value) && item1.value != '' && item1.value != 'null')
									
									if (item1.xtype == 'textfield')
										filtValue = item1.value
									elseif (item1.xtype == 'numberfield')
										
										filtValue = Str.StringToValue(item1.value)
									end
								end
							end
						end
						//                                  "text"          ,   "width",              "name"                ,  "autoWidth",  "xtype"    ,  "format", "hidden", "margin" ,     "emptyText"     ,   "store"   ,     valueField  ,   "displayField"    ,   value
						RecArray.AddRecord(filterArr, {item.DisplayAttrName, Undefined, fieldPrefix + item.InternalAttrName,      true   , filtersXtype, Undefined,   false , "0 0 0 5", item.DisplayAttrName, filtersStore, filtersValueField, filtersDisplayField, filtValue})
					end
					if (i == 2 && j == 1)
						
						selectFieldsSQLStr = 't' + Str.ValueToString(i) + '.' + currentPK + " as " + currentPK + ','
					end
					
					selectFieldsSQLStr += 't' + Str.ValueToString(i) + '.' + item.InternalAttrName + ' as ' + fieldPrefix + item.InternalAttrName
					j+=1
				end
			end
			i -= 1;
		end
		
		RecArray.Sort(colArr, "order",  true)
		
		result.OK = TRUE
		result.colJSONData = $KPODICTIONARIES.Utils.ConvertToJSONEsc(prgCtx, colArr)
		result.filtersJSONData = $KPODICTIONARIES.Utils.ConvertToJSONEsc(prgCtx, filterArr)
		result.colRAWData = rawColumns
		result.selectFieldsSQLStr = selectFieldsSQLStr
		
		return result
	end

	script getCurrentDictionaryData
		function Assoc getCurrentDictionaryDataForAttrSelect(Object prgCtx, Integer currentDictionaryID, Assoc dictType, Dynamic ColumnsData, Integer page, Integer limit, Dynamic filtersValueData, Dynamic sortData)
			
			Dynamic		Ses = prgCtx.fDSession.fSession, dbResults, item, item1, colData = ColumnsData.colRAWData
			
			Integer		TotalCount = 0, startRow = (page) * limit - limit, endRow = (page) * limit;
			Assoc		retData
			String		currentPrimaryKey = "TablePrimaryKey", \
						sqlGetDictTmpl = "select * from PMEDocs_DictionariesList where ID = %1", \
						sqlGetDict = Str.Format(sqlGetDictTmpl, currentDictionaryID), \
						\
						sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
						sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, currentDictionaryID), \
						\
						sqlGetDataTotalCount = "", \
						sqlGetData = "", \
						filtersSqlData = "",\
						dictionaryTableName, \
						errMsg
			
			if (IsDefined(filtersValueData) && length(filtersValueData) > 0)
				
				for item in filtersValueData
					
					if (item.value != undefined && item.value != 'null' && item.xtype != '')
						
						if (item.xtype == 'textfield')
							
							//filtersSqlData += " and " + item.name + " like(N'%" + item.value + "%') "
							filtersSqlData += " and UPPER(" + item.name + ") like(N'%" + Str.Upper(item.value) + "%') "
						elseif (item.xtype == 'numberfield')
							
							filtersSqlData += " and " + item.name + " = " + item.value + " "
						end
					end
				end
			end
			
			Boolean OK = TRUE
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetCurrentPk);
			if (dbResults.ok && Length(dbResults.data) > 0)
				currentPrimaryKey = dbResults.data[1].currentPk
			end
			
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetDict);
			if (dbResults.ok && Length(dbResults.data) > 0)
				
				OK = TRUE
				dictionaryTableName = dbResults.data[1].TableName
				String SortSqlStr = "", SortSqlStrfull = ""
				
				if (dictType.type == 'compound')
					
					sqlGetDataTotalCount = "select count(*) as totalCount from " + dictionaryTableName + " as t2 "
					sqlGetDataTotalCount += "left join " + dictType.refTableName+ " as t1 on t2.Attr_3 = t1." + dictType.PK + " "
					sqlGetDataTotalCount += " where (1=1) "  + filtersSqlData
					
					SortSqlStr = " t2." + currentPrimaryKey + " DESC "
					if (IsDefined(sortData) && Length(sortData) > 0)
						SortSqlStrfull = " order by " + sortData[ 1 ].property + " " + sortData[ 1 ].direction
					end
					
					sqlGetData = "WITH  " + dictionaryTableName + "_tmp AS "
					sqlGetData += "("
		    		sqlGetData += "SELECT ROW_NUMBER() over(order by " + SortSqlStr + ") as rownumber, " + ColumnsData.selectFieldsSQLStr + " "
		    		sqlGetData += "FROM " + dictionaryTableName + " as t2 "
		    		sqlGetData += "left join " + dictType.refTableName+ " as t1 on t2.Attr_3 = t1." + dictType.PK + " "
					sqlGetData += ") "
					sqlGetData += "SELECT * "
					sqlGetData += "FROM " + dictionaryTableName + "_tmp "
					sqlGetData += "WHERE (rownumber between " + Str.ValueToString(startRow) + " and " + Str.ValueToString(endRow) + ") " + filtersSqlData + SortSqlStrfull
				else
					sqlGetDataTotalCount = "select count(*) as totalCount from " + dictionaryTableName 
					sqlGetDataTotalCount += " where (1=1) " + filtersSqlData
					
					SortSqlStr = currentPrimaryKey + " DESC "
					if (IsDefined(sortData) && Length(sortData) > 0)
					
						SortSqlStrfull = " order by " + sortData[ 1 ].property + " " + sortData[ 1 ].direction
					end
					
					sqlGetData = "WITH  " + dictionaryTableName + "_tmp AS "
					sqlGetData += "("
		    		sqlGetData += "SELECT ROW_NUMBER() over(order by " + SortSqlStr + ") as rownumber, * "
		    		sqlGetData += "FROM " + dictionaryTableName + " "
					sqlGetData += ") "
					sqlGetData += "SELECT * "
					sqlGetData += "FROM " + dictionaryTableName + "_tmp "
					sqlGetData += "WHERE (rownumber between " + Str.ValueToString(startRow) + " and " + Str.ValueToString(endRow) + ") " + filtersSqlData + SortSqlStrfull
				end
			else
				
				OK = FALSE
				errMsg = "Request response: Can not Dictionary table name from DB."
			end
			
			if (OK)
				dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetDataTotalCount);
				if (dbResults.ok && Length(dbResults.data) > 0)
					TotalCount = dbResults.data[1].totalCount
				end	
			end
			
			if (OK)
				dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetData)
				if (dbResults.ok)
					OK = TRUE
					for item in dbResults.data
						
						for item1 in colData
							
							if (IsFeature(item, item1.InternalAttrName) && item1.InternalDataType == 'ObjectRef')
								
								if (IsFeature(item, item1.InternalAttrName))
									
									Integer val = item.(item1.InternalAttrName)
									if (IsDefined(val))
										
										Dynamic	dNode = DAPI.GetNodeByID(Ses, val)
										if IsDefined (dNode) && IsNotError (dNode)
											//item.(item1.InternalAttrName + '_DisplayAttrValue') = "<a href='" + Str.Format('%1?func=ll&objId=%2&objAction=browse&NextUrl=',.Url(), val) + "' target='_blank'>" + dNode.pNAME + " </a>"
											item.(item1.InternalAttrName + '_DisplayAttrValue') = "<a href='#' title='" + [KPODICTIONARIES.OpenObjectXLATEMsg] + "' onclick='window.open(""" + Str.Format('%1?func=ll&objId=%2&objAction=browse&NextUrl=',.Url(), val) + """, ""_blank"", ""toolbar=no, scrollbars=yes, resizable=yes, top=50, left=50, width=800, height=600"")' >" + dNode.pNAME + " </a>"
										end
									end
								end
							end
						end
					end
					//
					retData = $KPODICTIONARIES.Utils.ConvertToJSONEsc(prgCtx, dbResults.data)
					retData.currentPrimaryKey = currentPrimaryKey
					retData.totalCount = TotalCount
					return retData
				else
					OK = FALSE
					errMsg = "Request response: Can not Dictionary table name from DB."
				end
			end
			return Assoc{"OK" : OK, "errMsg" : errMsg}
		end
	endscript

	script getCurrentDictionaryType
		function Assoc getCurrentDictionaryColumns(Object prgCtx, Integer currentDictionaryID)
			
			Dynamic		dbResults
			Assoc		res
			
			String		sqlGetTypeTmpl	=	"select da.refDictId, dl.TableName from PMEDocs_DictionariesAttrs as da " + \
														"left join PMEDocs_DictionariesList as dl on da.refDictId = dl.ID " + \
														"where DictId = %1 and refDictId is not NULL and InternalDataType = N'DictRef'", \
						sqlGetType	=	Str.Format(sqlGetTypeTmpl, currentDictionaryID),\
						sqlGetPrimaryKeyTmpl = "select InternalAttrName from PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
						sqlGetPrimaryKey = "", \
						PK = "TablePrimaryKey", currentPK = "TablePrimaryKey"
			
			sqlGetPrimaryKey = Str.Format(sqlGetPrimaryKeyTmpl, currentDictionaryID)
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetPrimaryKey)
			if (dbResults.ok && Length(dbResults.data) > 0)
				currentPK = dbResults.data[1].InternalAttrName
			end
			
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetType)
			if (dbResults.ok && Length(dbResults.data) > 0)
				
				res.type =  'compound'
				Integer rID = dbResults.data[ 1 ].refDictId
				res.refDictId = rID
				res.refTableName = dbResults.data[ 1 ].TableName
				sqlGetPrimaryKey = Str.Format(sqlGetPrimaryKeyTmpl, rID)
				dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetPrimaryKey)
				if (dbResults.ok && Length(dbResults.data) > 0)
					PK = dbResults.data[1].InternalAttrName
				end
				res.PK = PK
				res.currentPK = currentPK
			else
				res.type =  'simple'
				res.refDictId = ''
				res.PK = PK
				res.currentPK = currentPK
			end
			
			return res
		end
	endscript
	
	override function void SetPrototype()
		.fPrototype = {\
				{'currentDictionaryID', IntegerType, "currentDictionaryID", FALSE},\
				{'DictionaryTableName', StringType, "DictionaryTableName", FALSE}\
			}
	end
end