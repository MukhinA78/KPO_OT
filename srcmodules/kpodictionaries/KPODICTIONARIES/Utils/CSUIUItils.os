package KPODICTIONARIES::Utils

public object CSUIUItils inherits KPODICTIONARIES::Root

	function Assoc getDictionaryColumns(object prgCtx, integer dict_id, string pk)
		
		recarray defaultSort = RecArray.Create({"key", "key1", "SortOrder"})
		recarray colArr = RecArray.Create({
			"title", \
			"width", \
			"css",
			"align", \
			"name", \
			"sorting", \
			"filtering",\
			"order", \
			"type", \
			"editing", \
			"IsShowInAttribute", \
			"AttrValuesDivider"
		})
		
		String	locale = "_en_US"
		locale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		string	selectFieldsSQLStr,
				sqlGetGridAttrs	=	"select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
									"left join PMEDocs_AttrNames as an on da.ID = an.ID " + \
									"where da.DictId = :A1 AND da.IsAPrimaryKey = 0 and IsShowInTable = 1 and an.languageCode = N'" + locale + "' order by da.[SortOrder] asc"
		assoc	res, dbRes, compaundKeys, dTypeData = $KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, dict_id)
		string	dict_type, fieldPrefix, indexPrefix
		List	dictList = {dict_id}
		
		if (!dTypeData.ok)
			
			return res
		else
			
			res = dTypeData
		end
		
		dict_type = res.type
		list ref_dict_id
		
		if (dict_type == 'compound')
			
			ref_dict_id = res.refDictId
			dictList = List.SetUnion(dictList, ref_dict_id)
			if (Length(dictList) == 1)
				
				dict_type = 'simple'
			end
		end
		
		RecArray.AddRecord(colArr, {
			"ID", //"text"
			 "50",//"width"
			 "js-grid-dict-cell",
			 "center",
			 pk,//"dataIndex"  
			 0,// "sortable" item.IsOrdering
			 0,//filtering
			 Undefined,//"order"   
			 'number',//"type"
			 false,//"editor"
			 Undefined,//item.IsShowInAttribute
			 Undefined//item.AttrValuesDivider
		})
		
		dynamic itemDict
		RecArray rawColumns
		integer	dictsCount= Length(dictList), i = dictsCount, j = 1
		for itemDict in dictList
			
			dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetGridAttrs, true, {itemDict})
			if (dbRes.ok)
				//
				Assoc head = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, dict_id)
				RecArray newRec = RecArray.Create(RecArray.FieldNames(dbRes.data))
				if (head.ok && IsFeature(head,'DictHeader') && IsDefined(head.DictHeader) && IsFeature(head.DictHeader, locale) && IsFeature(head.DictHeader.(locale), 'TableName'))
					
					string sqlGetRealTableHeader = "select * from  " + head.DictHeader.(locale).TableName + " where 2=1"
					dynamic dRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetRealTableHeader)
					if (dRes.ok)
						
						dynamic _e, _e1, fNam = RecArray.FieldNames(dRes.data)
						for _e in fNam
							
							integer kk = 1
							for _e1 in dbRes.data
								
								if (_e1.InternalAttrName == _e)
									
									Integer l = Length(newRec)
									RecArray.InsertRecordAt(newRec, dbRes.data[kk], l+1)
								end
								kk+=1
							end
						end
						dbRes.data = RecArray.copy(newRec)
					end
				end
				if (Length(rawColumns)>0) 
					
					Record rec, raw
					for rec in dbRes.data
						
						boolean find = false
						for raw in rawColumns
							
							if (rec.InternalAttrName == raw.InternalAttrName)
								find = true
								break
							end
						end
						if (!find)
							
							RecArray.AddRecord(rawColumns, RecArray.GetRecord(rec))
						end
					end
				else
					
					rawColumns = RecArray.copy(dbRes.data)
					rawColumns = RecArray.Sort(rawColumns, 'SortOrder')
				end
				dynamic item
				for item in dbRes.data
					
					indexPrefix =''
					if (j > 1)
						
						selectFieldsSQLStr += ','
					end
					
					if (item.InternalDataType == 'DictRef')
						
						fieldPrefix = "ReferenceTableFieldPrefix_" + Str.string(item.refDictId) + "_" 
					else
						
						fieldPrefix = "" 
					end
					
					if (item.InternalDataType == 'ObjectRef')
						
						item.InternalAttrName = item.InternalAttrName + '_DisplayAttrValue'
						item.IsOrdering = 0
					end
					if (item.InternalDataType == 'UserAndGroups')
						
						item.InternalAttrName = item.InternalAttrName + '_DisplayAttrValue'
						item.IsOrdering = 0
					end
					
					if (item.InternalDataType != 'DictRef')
						
						if (i < dictsCount)
							
							indexPrefix = 'ReferenceTableFieldPrefix_'+str.string(itemDict)+'_'
						end
						
						if (i == 1)
							switch item.InternalDataType
								
								case 'LongString', 'String'
									RecArray.AddRecord(colArr, {
										item.DisplayAttrName, \//"text"
										"150",//"width"
										"js-grid-dict-cell",
										"center",
										indexPrefix + item.InternalAttrName, \//"dataIndex""
										item.IsOrdering, \//"sortable"
										1,//filtering
										item.DisplayOrder + 10000, \//"order"
										'text', \//"type"
										false, \//"editor"
										item.IsShowInAttribute, \//
										item.AttrValuesDivider
									})
								end
								
								case 'Date'
									RecArray.AddRecord(colArr, {
										item.DisplayAttrName, \//text
										"150",//"width"
										"js-grid-dict-cell",
										"center",
										indexPrefix + item.InternalAttrName, \//"dataIndex"
										item.IsOrdering, \//"sortable"
										1,//filtering
										item.DisplayOrder + 10000, \//"order" 
										'date', \//"type"
										false, \//"editor"
										item.IsShowInAttribute, \
										item.AttrValuesDivider \
									})
								end
								
								default
									RecArray.AddRecord(colArr, {
										item.DisplayAttrName, \//text
										"150",//"width"
										"js-grid-dict-cell",
										"center",
										indexPrefix + item.InternalAttrName, \//"dataIndex"
										item.IsOrdering, \//"sortable"
										1,//filtering
										item.DisplayOrder + 10000, \//"order"
										'number', \//"type"
										false, \//"editor"
										item.IsShowInAttribute, \
										item.AttrValuesDivider \
									})
								end
							end
						else
							
							switch item.InternalDataType
								
								case 'LongString', 'String'
									RecArray.AddRecord(colArr, {
										item.DisplayAttrName, \
										"150",//"width"
										"js-grid-dict-cell",
										"center",
										indexPrefix + fieldPrefix + item.InternalAttrName, \
										item.IsOrdering, \
										1,//filtering
										item.DisplayOrder, \
										'text', \
										false, \
										item.IsShowInAttribute, \
										item.AttrValuesDivider
									})
								end
								
								case 'Date'
									RecArray.AddRecord(colArr, {
										item.DisplayAttrName, \//text
										"150",//"width"
										"js-grid-dict-cell",
										"center",
										indexPrefix + item.InternalAttrName, \//"dataIndex"
										item.IsOrdering, \//"sortable"
										1,//filtering
										item.DisplayOrder, \//"order" 
										'date', \//"type"
										false, \//"editor"
										item.IsShowInAttribute, \
										item.AttrValuesDivider \
									})
								end
								
								default
									RecArray.AddRecord(colArr, {
										item.DisplayAttrName, \
										"150",//"width"
										"js-grid-dict-cell",
										"center",
										indexPrefix + fieldPrefix + item.InternalAttrName, \
										item.IsOrdering, \
										1,//filtering
										item.DisplayOrder, \
										'number', \
										false, \
										item.IsShowInAttribute, \
										item.AttrValuesDivider
									})
								end
							end
						end
					end
					
					if (item.IsFiltering && item.InternalDataType != 'ObjectRef' && item.InternalDataType != 'DictRef')
						// !!!!!!!!!!!!!!-------- FILTERING --------!!!!!!!!!!!!!! 
					end
					// -------------------------------------------
					if (i == dictsCount && j == 1)
						
						selectFieldsSQLStr = 't' + Str.ValueToString(i) + '.[' + pk + "] as " + pk + ','
					end
					
					if (dictsCount == i)
						
						selectFieldsSQLStr += 'case when (CAST(t' + Str.ValueToString(i) + '.[' + item.InternalAttrName + ']  as nvarchar)=''NULL'') THEN '' '' ELSE t' + Str.ValueToString(i) + '.[' + item.InternalAttrName + '] END as [' + item.InternalAttrName + ']'
						RecArray.AddRecord(defaultSort, {'[' + item.InternalAttrName + ']', 't' + Str.ValueToString(i) + '.[' + item.InternalAttrName + ']', item.SortOrder})
					else
						
						fieldPrefix = "ReferenceTableFieldPrefix_" + Str.string(item.DictId) + "_" 
						selectFieldsSQLStr += 'case when (CAST(t' + Str.ValueToString(i) + '.[' + item.InternalAttrName + ']  as nvarchar)=''NULL'') THEN '' '' ELSE t' + Str.ValueToString(i) + '.[' + item.InternalAttrName + '] END as [' + fieldPrefix + item.InternalAttrName + ']'
						RecArray.AddRecord(defaultSort, {'[' + fieldPrefix + item.InternalAttrName + ']', 't' + Str.ValueToString(i) + '.[' + item.InternalAttrName + ']', item.SortOrder})
					end
					
					if (dict_type == 'compound')
						
						compaundKeys.(fieldPrefix + item.InternalAttrName) = 't' + Str.ValueToString(i) + '.[' + item.InternalAttrName + ']'							
					else
						
						compaundKeys.(fieldPrefix + item.InternalAttrName) = 't' + Str.ValueToString(1) + '.[' + item.InternalAttrName + ']'
					end
					j+=1
				end
			end
			i -= 1
		end
		
		return assoc{	"ok":true,
						"errMsg": "",
						"data":assoc{
										"dict_type": dTypeData,
										"columns":colArr,
										"getDataSql": selectFieldsSQLStr
									},
						"colRAWData": rawColumns,
						"defaultSort": defaultSort,
						"selectFieldsSQLStr": selectFieldsSQLStr,
						"compaundKeys": compaundKeys
					}
	end
	
	function Assoc getDysplayValue(object prgCtx, integer dictionaryID, integer recordID, string dictionaryTableName, string currentPrimaryKey, urlPrefix)
		
		Dynamic		dbResults, DictAtributes, DictValues, item, Ses = prgCtx.fDSession.fSession, dNode
		String		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		String		errMsg, strResult = "", fieldName, fieldValue, fieldDiv
		Boolean		ok = false
		Integer		i = 1, countAttrs = 0
		String		sqlGetGridAttrs	=	"select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
						"left join PMEDocs_AttrNames as an on da.ID = an.ID " + \
						"where da.DictId = :A1 AND da.IsAPrimaryKey = 0 and IsShowInAttribute = 1 and an.languageCode = N'" + actualLocale + "' order by da.DisplayOrder asc", \
					sqlGetGridValues	=	"select * from " + dictionaryTableName + " where " + currentPrimaryKey + " = " + Str.ValueToString(recordID)
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetGridAttrs, false, {dictionaryID})
		if (dbResults.ok && Length(dbResults.data) > 0)
			
			countAttrs = Length(dbResults.data)
			ok = true
			DictAtributes = dbResults.data
		else
			
			ok = false
			errMsg = [KPODICTIONARIES.NotVisibleValueForAttrXLATEMsg]
		end
		if (OK)
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetGridValues)
			if (dbResults.ok && Length(dbResults.data) > 0)
				
				ok = true
				DictValues = dbResults.data
			elseif (!dbResults.ok)
				
				ok = false
				errMsg = [KPODICTIONARIES.ErrorGetDictionaryValue]
			else
				
				ok = false
				errMsg = [KPODICTIONARIES.NotDictValuesXLATEMsg]
			end
		end
		
		if (ok)
			for item in DictAtributes
				
				if (Type(DictValues[ 1 ].(item.InternalAttrName)) == IntegerType)
					
					if (item.InternalDataType == 'ObjectRef')
						
						dNode = DAPI.GetNodeByID(Ses, DictValues[ 1 ].(item.InternalAttrName))
						if IsDefined (dNode) && IsNotError (dNode)
							
							fieldValue	= "<a href='#' title='" + [KPODICTIONARIES.OpenObjectXLATEMsg] + "' onclick='window.open(""" + Str.Format('%1?func=ll&objId=%2&objAction=browse&NextUrl=',urlPrefix, DictValues[ 1 ].(item.InternalAttrName)) + """, ""_blank"", ""toolbar=no, scrollbars=yes, resizable=yes, top=50, left=50, width=800, height=600"")' >" + dNode.pNAME + " </a>"
						else
							
							fieldValue	= Str.ValueToString(DictValues[ 1 ].(item.InternalAttrName))
						end
					else
						fieldValue	= Str.ValueToString(DictValues[ 1 ].(item.InternalAttrName))
					end
				else
					if (item.InternalDataType == 'LongString')
						if (countAttrs > 2 && item.AttrDisplayType ==0)
							
							fieldValue	= "\n" + DictValues[ 1 ].(item.InternalAttrName)
							fieldValue	= Str.ReplaceAll(fieldValue, "\n", "</br>")
						else
							
							fieldValue	= "\n" + DictValues[ 1 ].(item.InternalAttrName)
							fieldValue	= Str.ReplaceAll(fieldValue, "\n", "")
						end
					else
						fieldValue	= str.string(IsDefined(DictValues[ 1 ].(item.InternalAttrName)) ? DictValues[ 1 ].(item.InternalAttrName) : '') 
					end	
				end
				
				switch item.AttrDisplayType
					case 0
						fieldName	=	item.DisplayAttrName
						if (i > 1)
							
							strResult	+=	"<br>"
						end
						
						strResult	+=	"<span style='font-weight: bold;'>" + fieldName + "</span>"
						strResult	+= ": " + fieldValue + ""
					end
					case 1
						fieldDiv	=	item.AttrValuesDivider
						strResult	+=	fieldDiv + " " + fieldValue + " "
					end
				end
				i += 1
			end
		end
		if (ok)
			
			return assoc{"ok": true, "data":strResult}
		else
			
			return assoc{"ok": false, "data":"", "errMsg": errMsg}
		end
	end
end