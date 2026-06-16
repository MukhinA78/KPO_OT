package KPODOCEXTENSION::Utils

public object DictionaryUtils inherits KPODOCEXTENSION::KpodocextensionRoot
	
	public function Assoc getRecordDisplayValue(Object prgCtx, Integer DictionaryID, String DictionaryTableName, String CurrentPrimaryKey, dynamic value)
		
		assoc ret
		if IsUndefined(DictionaryTableName) or (DictionaryTableName == '')
			ret.ok = false
			ret.errMsg = 'Invalid function parameter DictionaryTableName'
			return ret
		end
		
		assoc res = $KPODICTIONARIES.Utils.GetCurrentDictionaryAttrs(prgCtx, DictionaryID)
		if !res.ok
			ret.ok = false
			ret.errMsg = res.errMsg
			return ret
		end
		
		recarray attributes = res.value
		if length(attributes) == 0
			ret.ok = false
			ret.errMsg = 'Failed to get dictionary attributes'
			return ret
		end
		
		string query = str.format("select * from [%1] where %2 = %3", DictionaryTableName, CurrentPrimaryKey, Str.SQLString(value))
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, query)
		if !res.ok
			ret.ok = false
			ret.errMsg = res.errMsg
			return ret
		end
		if length(res.data) == 0
			ret.ok = false
			ret.errMsg = 'Failed to get dictionary data'
			return ret
		end
		record dictRecord = res.data[1]
		
		string displayValue = ''
		dynamic attr
		for attr in attributes
			if attr.IsShowInAttribute == 0
				continue
			end
			if IsDefined(attr.AttrValuesDivider) and Length(attr.AttrValuesDivider) > 0
				displayValue += ' ' + attr.AttrValuesDivider + ' '
			end
			dynamic valAttr = dictRecord.(attr.InternalAttrName)
			displayValue += (attr.InternalDataType != 'String') ? Str.ValueToString(valAttr) : valAttr
		end
		
		ret.ok = true
		ret.value = displayValue
		return ret
	end
	
	public function Assoc getRecordAttrValue(Object prgCtx, String DictionaryAttrName, String DictionaryTableName, String CurrentPrimaryKey, dynamic value)
		
		assoc ret
		if IsUndefined(DictionaryAttrName) or (DictionaryAttrName == '')
			ret.ok = false
			ret.errMsg = 'Invalid function parameter DictionaryAttrName'
			return ret
		end
		
		assoc res = .getRecordDataByGid(prgCtx, DictionaryTableName, CurrentPrimaryKey, value)
		if !res.ok
			return res
		end
		
		record dictRecord = res.value
		
		if not IsFeature(dictRecord, DictionaryAttrName)
			ret.ok = false
			ret.errMsg = 'Failed to get dictionary attribute'
			return ret
		end
		
		dynamic attrValue = dictRecord.(DictionaryAttrName)
		
		if Type(attrValue) != StringType
			attrValue = Str.ValueToString(attrValue)
		end
		
		ret.ok = true
		ret.value = attrValue
		return ret
		
		/*
		assoc ret
		if IsUndefined(DictionaryTableName) or (DictionaryTableName == '')
			ret.ok = false
			ret.errMsg = 'Invalid function parameter DictionaryTableName'
			return ret
		end
		
		if IsUndefined(DictionaryAttrName) or (DictionaryAttrName == '')
			ret.ok = false
			ret.errMsg = 'Invalid function parameter DictionaryAttrName'
			return ret
		end
		
		string query = str.format("select * from [%1] where %2 = %3", DictionaryTableName, CurrentPrimaryKey, Str.SQLString(value))
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, query)
		if !res.ok
			ret.ok = false
			ret.errMsg = res.errMsg
			return ret
		end
		if length(res.data) == 0
			ret.ok = false
			ret.errMsg = 'Failed to get dictionary data'
			return ret
		end
		
		record dictRecord = res.data[1]
		
		if not IsFeature(dictRecord, DictionaryAttrName)
			ret.ok = false
			ret.errMsg = 'Failed to get dictionary attribute'
			return ret
		end
		
		dynamic attrValue = dictRecord.(DictionaryAttrName)
		
		if Type(attrValue) != StringType
			attrValue = Str.ValueToString(attrValue)
		end
		
		ret.ok = true
		ret.value = attrValue
		return ret */
	end
	
	public function assoc getRecordGidByFirstAttr(object prgCtx, integer DictionaryID, string DictionaryTableName, string CurrentPrimaryKey, dynamic value)
		
		assoc ret
		string query = Str.Format(
			"select InternalDataType, InternalAttrName from PMEDocs_DictionariesAttrs " + 
			"where DictId = %1 and IsAPrimaryKey = 0 order by DisplayOrder", DictionaryID 
		)
		dynamic dbr = capi.exec(prgCtx.fDBConnect.fConnection, query)
		if IsError(dbr)
			ret.ok = false
			ret.errMsg = Error.ErrorToString(dbr)
			return ret
		end 
		if length(dbr) == 0
			ret.ok = false
			ret.errMsg = 'Failed to get dictionary attributes'
			return ret
		end
		
		record attrKey = dbr[1]
		query = Str.Format("select %1, %3 from %2 where %3 = %4", CurrentPrimaryKey, DictionaryTableName, attrKey.InternalAttrName, Str.SQLString(value))
		dbr = capi.exec(prgCtx.fDBConnect.fConnection, query)
		if IsError(dbr)
			ret.ok = false
			ret.errMsg = Error.ErrorToString(dbr)
			return ret
		end 
		
		integer recId = (length(dbr) > 0) ? dbr[1].(CurrentPrimaryKey) : undefined
		
		ret.ok = true
		ret.value = recId
		return ret
	end
	
	public function assoc getRecordDataByGid(object prgCtx, string DictionaryTableName, string CurrentPrimaryKey, dynamic value)
		
		assoc ret
		if IsUndefined(DictionaryTableName) or (DictionaryTableName == '')
			ret.ok = false
			ret.errMsg = 'Invalid function parameter DictionaryTableName'
			return ret
		end
		
		string query = str.format("select * from [%1] where %2 = %3", DictionaryTableName, CurrentPrimaryKey, Str.SQLString(value))
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, query)
		if !res.ok
			ret.ok = false
			ret.errMsg = res.errMsg
			return ret
		end
		if length(res.data) == 0
			ret.ok = false
			ret.errMsg = 'Failed to get dictionary data'
			return ret
		end
		
		record dictRecord = res.data[1]
		
		ret.ok = true
		ret.value = dictRecord
		return ret
	end
	
	public function assoc getDictionaryAttributesList(object prgCtx, string DictionaryTableName)
		
		assoc ret
		if IsUndefined(DictionaryTableName) or (DictionaryTableName == '')
			ret.ok = false
			ret.errMsg = 'Invalid function parameter DictionaryTableName'
			return ret
		end
		
		string query = str.format( "select * from [%1] where (1=-1)", DictionaryTableName )
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, query)
		if !res.ok
			ret.ok = false
			ret.errMsg = res.errMsg
			return ret
		end
		
		ret.ok = true
		ret.value = RecArray.FieldNames(res.data)
		return ret
	end
	
	function void _test()
		
		assoc p = KPODOCEXTENSION::Utils::SysUtils.getAdminPrgCtx()
		object prgCtx = p.prgCtx
		
		assoc a = $KPODICTIONARIES.Utils.GetCurrentDictionaryAttrs(prgCtx, 50004)
		assoc b = $KPODICTIONARIES.Utils.GetCurrentDictionaryStructure(prgCtx, 50004)
		assoc c = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, 50004) 
		echo(a)
		
		/*
		dynamic res
		res = .getRecordDataByGid(prgCtx, 'KPO_EDPM_DocumentClasses', 'Attr_RecordID', 2)
		res = .getRecordAttrValue(prgCtx, 'Attr_Code', 'KPO_EDPM_DocumentClasses', 'Attr_RecordID', 2)
		res = .getRecordDisplayValue(prgCtx, 50000, 'KPO_EDPM_DocumentClasses', 'Attr_RecordID', 2)
		res = .getRecordGidByFirstAttr(prgCtx, 50000, 'KPO_EDPM_DocumentClasses', 'Attr_RecordID', 'ENG')
		
		res = .getRecordGidByFirstAttr(prgCtx, 24004, 'KPO_Vendor_AreaLocations', 'Attr_RecordID', '')
		echo(res)*/
	end
	
end
