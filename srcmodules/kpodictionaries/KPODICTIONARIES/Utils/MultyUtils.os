package KPODICTIONARIES::Utils

public object MultyUtils inherits KPODICTIONARIES::Root
	
	function assoc GetMDictDisplayValue(
				Object prgCtx, \
				integer dict_id, \
				integer attribute_value,
				string	pk = undefined,
				integer count_limit = 2)
		
		integer page = 1
		
		if (isUndefined(pk)) 
			pk = $KPODICTIONARIES.Utils.getPK(prgCtx, dict_id)
		end
		
		assoc	colData = $KPODICTIONARIES.CSUIUItils.getDictionaryColumns(prgCtx, dict_id, pk)
		recarray filters = RecArray.Create({"name", "value", "xtype"}) 
		
		assoc	data = $KPODICTIONARIES.Utils.getCurrentDictionaryData(	prgCtx,
																			dict_id,
																			colData.data.dict_type,
																			colData,
																			page,
																			count_limit,
																			filters,//filtersValueData,
																			undefined,//sortData,
																			"",//.Url(), 
																			Undefined, 
																			true,//r.IsAttribute,
																			false,//r.IsSearch,
																			attribute_value)
		
		if (!data.ok)
			return data
		end
		integer i, j, limit = (count_limit)?count_limit:length(data.rawData.data)
		
		list resArray = List.Allocate(limit)
		for (j=1; j<=limit; j+=1) 
			resArray[j] = ''
		end
		recArray rawData = data.rawData.data
		if (limit < Length(data.rawData.data))
			limit = Length(data.rawData.data)
		end
		for (i = 1; i<=Length(colData.data.columns); i+=1)
			record column = colData.data.columns[ i ]
			if (column.IsShowInAttribute)
				for (j=1; j<=limit; j+=1)
					string div = ((resArray[j] != '') ? column.AttrValuesDivider : '')
					dynamic _field =rawData[j].(column.name)
					string field = str.string((_field)?_field:'')
					resArray[j] +=  ((div)?div:'') + field
				end
			end
		end
		
		return assoc{"ok":true, "data":resArray}
	end
	
	function assoc updateDisplayValue(Object prgCtx, integer dict_id, integer value)
		
		assoc displayData = .GetMDictDisplayValue(prgCtx, dict_id, value, undefined, undefined)
		string dbStrValue = "[]"
		if (displayData.ok)
			dbStrValue = Web.ToJSON(displayData.data)
		end
		string sqlMargeDisplayValues = "merge [KPO_MDicts_DisplayValues] targ " +
								"using (select %1 Value) source " +
								"on targ.Value = source.Value " +
								"when matched then update set [DisplayValue]=N'%2' " +
								"when not matched then insert ([Value], [DisplayValue]) values (%1, N'%2'); "
		sqlMargeDisplayValues = str.format(sqlMargeDisplayValues, value, dbStrValue)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlMargeDisplayValues, true)
		return res
	end
	
	function assoc markMValueAsBinded(Object prgCtx, integer value)
		
		string markSql = "update [KPO_MDicts_Values] SET [Binded] = 1 where [Value] = %1"
		markSql = str.format(markSql, value)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, markSql, true)
		return res
	end
	
	function assoc deleteMValues(Object prgCtx, integer value)
		
		string clearSql = "delete from [KPO_MDicts_Values] where [Value]=%1 and [RecordID] is not null"
		clearSql = str.format(clearSql, value)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, clearSql, true)
		return res
	end
	
	function assoc setValueByValue(
				Object prgCtx, \
				integer valueTo,
				integer valueFrom,
				integer dictionaryID = 0)
		string setSql = "insert into [KPO_MDicts_Values] ([Value], [RecordID], [DictID], [Binded]) "
		setSql += "(select %1 [Value], [RecordID], %3, 1 [Binded] from [KPO_MDicts_Values] where [Value]=%2 and [RecordID] is not null)"
		setSql = str.format(setSql, valueTo, valueFrom, dictionaryID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, setSql, true)
		return res
	end
	
	function assoc updateValue(
				Object prgCtx, \
				integer value,
				list values,
				integer dictionaryID = 0)
		string delSql = str.format("delete from [KPO_MDicts_Values] where [Value] = %1 and [RecordID] is not null", value)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, delSql, true)
		
		integer i
		for (i = 1; i<=Length(values); i+=1)
			string setSql = "insert into [KPO_MDicts_Values] ([Value], [RecordID], [DictID], [Binded]) "
			setSql += "values (%1, %2, %3, 1)"
			setSql = str.format(setSql, value, values[i], dictionaryID)
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, setSql, true)
		end
		
		return res
	end
	
	public function Integer generateUniqueMValue(Object prgCtx = Undefined, boolean isOldSchema = false)
		
		Integer	value
		if (!IsDefined(prgCtx))
			prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		end
		//PMEDocMValues
		String	sqlStr = "SELECT NEXT VALUE FOR PMEDocMValuesSequence AS NextVal"
		Dynamic retVal = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true)
		if (retVal.ok)
			value = retVal.data[1].NextVal
		else
			return undefined
		end	
		
		if (retVal.ok)
			// By default (on wizard step) we have not binding object [Binded] = 0
			sqlStr = "INSERT INTO [KPO_MDicts_Values]([Value]) values (%1)"
			sqlStr = str.format(sqlStr, value)
			retVal = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true)
		end
		
		return value
	end
	
	function assoc setHistoryValueByValue(Object prgCtx, integer hValue, integer value)
		
		string setSql = "insert into [KPO_MDicts_HistValues] ([Value], [RecordID]) "
		setSql += "(select %1 [Value], [RecordID] from [KPO_MDicts_Values] where [Value]=%2)"
		setSql = str.format(setSql, hValue, value)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, setSql, true)
		return res
	end
	
	function assoc setHistoryValue(Object prgCtx, integer value)
		
		string clearHistSql = "delete from [KPO_MDicts_HistValues] where [Value]=%1"
		clearHistSql = str.format(clearHistSql, value)
		$SSCOMMON.Utils.execSQL(prgCtx, this, clearHistSql, true)
		string fillHistSql = "insert into [KPO_MDicts_HistValues] ([Value], [RecordID]) "
		fillHistSql += "(select [Value], [RecordID] from [KPO_MDicts_Values] where [Value]=%1)"
		fillHistSql = str.format(fillHistSql, value)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, fillHistSql, true)
		return res
	end
	
	function assoc returnValueOfHistory(
				Object prgCtx, \
				integer value,
				integer dictionaryID = 0)
		string returnSql = "insert into [KPO_MDicts_Values] ([Value], [RecordID], [DictID] [Binded]) "
		returnSql += "(select [Value], [RecordID], %2 as [DictID], 1 [Binded] from [KPO_MDicts_HistValues] where [Value]=%1)"
		returnSql = str.format(returnSql, value, dictionaryID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, returnSql, true)
		return res
	end
	
	function integer vlidateAndSetAttributeValue(Object prgCtx, Dynamic request, Dynamic data, Assoc parent, Assoc attr, Dynamic value)
		DAPINODE parentnode, currentNode
		boolean llnodeParentIsFind = false,
				attrsParentIsFind = false,
				isgenerated = false,
				isCategoryEdit = false
		dynamic llParentnode, attrParentData, parentAttrDefData
		assoc parentNodeData
		list defineDocCategories
		
		if (request.parentID)
			parentnode = DAPI.GetNodeByID(prgCtx.DSession().fSession, request.parentID)
			if (isNotError(parentnode))
				llParentnode = $LLIApi.LLNodeSubsystem.GetItem(parentnode.pSubType)
				if (IsNotError(llParentnode))
					llnodeParentIsFind = true
				end
			end
		elseif (request.objID)
			currentNode = DAPI.GetNodeByID(prgCtx.DSession().fSession, request.objID)
			if (isNotError(currentNode))
				parentnode = DAPI.GetNodeByID(prgCtx.DSession().fSession, currentNode.pPARENTID)
				if (isNotError(parentnode))
					llParentnode = $LLIApi.LLNodeSubsystem.GetItem(parentnode.pSubType)
					if (IsNotError(llParentnode))
						llnodeParentIsFind = true
					end
				end
			end
		end
		
		if (llnodeParentIsFind)
			parentNodeData = llParentnode.NodeCategoriesGet(parentnode)
			if (parentNodeData.OK)
				attrParentData = parentNodeData.AttrData
				parentAttrDefData = parentNodeData.AttrData.fDefinitions
				attrParentData = attrParentData.fData
				defineDocCategories  = parentNodeData.AttrData.AttrGroupList()
				attrsParentIsFind = true
			end
		end
		
		dynamic c, ad
		if (attrsParentIsFind)
			for c in defineDocCategories
				for ad in  parentAttrDefData.(c).Children
					if (ad.Type != $PME_DocsDictionaryMAttr)
						continue
					end
					Dynamic k
					for k in attrParentData.(c).Values[1]
						if (k.ID != ad.ID)
							continue
						end
						if ((IsFeature(request, 'objAction') && request.objAction == 'webdaveditattrvaluesedit') ||
							(IsFeature(request, 'objAction') && request.objAction == 'wizard'))
							
							list old_v = {value}
							value = $KPODICTIONARIES.Utils.generateUniqueMValue(prgCtx)
							
							list new_v = {value}
							$KPODictionaries.MultyUtils.setValueByValue(prgCtx, new_v[1], old_v[1], ad.DictionaryID)
							value = new_v[1]
						end
					end
				end
			end
		end
		
		if (value)
			isgenerated = true
		end
		
		if ((!isCategoryEdit && !value) ||
			(IsFeature(request, 'objAction') && request.objAction == 'wizard') ||
			(IsFeature(request, 'objAction') && request.objAction == 'webdaveditattrvaluesedit') ||
			Type(value) != IntegerType	)
			if (!isgenerated || (isgenerated && Type(value) != IntegerType))
				value = $KPODICTIONARIES.Utils.generateUniqueMValue()
			end
		end
		return value
	end
	
	function Assoc copyAttrData(Object prgCtx, Dynamic sourceFData, Dynamic fDefinitions)
		Assoc retVal = assoc{"ok":false, "errMsg":Undefined, "data":sourceFData}
		
		Assoc res
		Dynamic		catDefList, attrDef
		//Loop over node categories
		for catDefList in Assoc.Keys(fDefinitions)
				
				// Loop over category attributes
				for attrDef in fDefinitions.(catDefList).Children
					if (!isDefined(attrDef))
						continue
					end
					if (isFeature(attrDef, "ID") && isFeature(sourceFData, catDefList) && isFeature(sourceFData.(catDefList).Values[1], attrDef.ID))
						if attrDef.Type in {620, 621} //multi dictionary
							
							retVal.ok = true
							List _values = { $KPODICTIONARIES.Utils.generateUniqueMValue() }
							integer oldValue = sourceFData.(catDefList).Values[1].(attrDef.ID).Values[1]
							if!(oldValue)
								oldValue = -1000
			 				end
							sourceFData.(catDefList).Values[1].(attrDef.ID).Values = _values
							// Binding data to new Value 
							res = $KPODICTIONARIES.MultyUtils.setValueByValue(prgCtx, _values[1], oldValue, attrDef.DictionaryID)
							if (res.ok)
								res = $KPODICTIONARIES.MultyUtils.setHistoryValueByValue(prgCtx, _values[1], oldValue)
							end
							
							$KPODICTIONARIES.MultyUtils.updateDisplayValue(
								prgCtx, \
								attrDef.DictionaryID, \
								_values[1])
						end
						
					end
				end

		end
	
		return retVal
		
		
	end
end
