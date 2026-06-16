package KPODDM::RestAPI::Test

public Object SetWFAttrs inherits KPODDM::RestAPI::RestAPIBase
	override string fAction = 'SetWFAttrs'
	override boolean fEnabled = true
	
	override function assoc _Execute()
		return .SetWorkAttrs(.fPrgCtx, .params)
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'WorkID', IntegerType, true})
		recArray.addRecord(.paramsDef, {'SubWorkID', IntegerType, false})
		recArray.addRecord(.paramsDef, {'Silent', BooleanType, false})
		
		recArray.addRecord(.paramsDef, {'Attrs', Assoc.AssocType, true})
	end
	
	public function Assoc SetWorkAttrs(Object prgCtx, Assoc requestData)
		if $KPODDM.isEmpty(requestData)
			requestData = assoc{}
		end
		if $KPODDM.isEmpty(requestData, 'WorkID')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'WorkID'})
		end
		if $KPODDM.isEmpty(requestData, 'Attrs')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'Attrs'})
		end
		
		Integer workID = requestData.WorkID
		Integer subWorkID = $KPODDM.isEmpty(requestData, 'SubWorkID') ? workID : requestData.SubWorkID
		Boolean silent = $KPODDM.isEmpty(requestData, 'Silent') ? false : !!requestData.Silent
		
		Dynamic attrsData = requestData.Attrs
		if Type(attrsData) == StringType
			attrsData = Web.FromJSON(attrsData)
		end
		if Type(attrsData) != Assoc.AssocType
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonObjectInvalidFormat], {"Attrs"})
		end
		
		Assoc res = .BuildWorkAttrValuesFromRequest(attrsData)
		if !res.ok
			return res
		end
		Assoc attrValues = res.value
		
		res = $KPODDM.WorkUtils.GetWorkAttrValues(prgCtx, /*work*/undefined, workID, subWorkID, Assoc.Keys(attrValues), silent)
		if !res.ok
			return res
		end
		assoc attrsBeforeUpdate = res.value
		
		res = $KPODDM.WorkUtils.setWorkAttrValues(prgCtx, /*work*/undefined, workID, subWorkID, attrValues, silent)
		if !res.ok
			return res
		end
		List attrNames = Assoc.Keys(attrValues)
		
		res = $KPODDM.WorkUtils.GetWorkAttrValues(prgCtx, /*work*/undefined, workID, subWorkID, attrNames, silent)
		if !res.ok
			return res
		end
		assoc attrsUpdated = res.value
		
		return $KPODDM.ok(Assoc{
			'WorkID': workID,
			'SubWorkID': subWorkID,
			'attrsBeforeUpdate': attrsBeforeUpdate,
			'attrsUpdated': attrsUpdated
		})
	end
	
	private function Assoc BuildWorkAttrValuesFromRequest(Assoc attrsData)
		Assoc attrValues
		
		String attrName
		for attrName in Assoc.Keys(attrsData)
			if $KPODDM.isEmpty(attrName)
				continue
			end
			Dynamic attrData = attrsData.(attrName)
			
			if Type(attrData) != Assoc.AssocType
				return $KPODDM.err('Attribute data must be object. Attribute: ' + attrName)
			end
			if $KPODDM.isEmpty(attrData, 'Type')
				return $KPODDM.err('Attribute Type is required. Attribute: ' + attrName)
			end
			if !IsFeature(attrData, 'Value')
				return $KPODDM.err('Attribute Value is required. Attribute: ' + attrName)
			end
			
			Assoc res = .ConvertWorkAttrValue(attrData.Type, attrData.Value, attrName)
			if !res.ok
				return res
			end
			attrValues.(attrName) = res.value
		end
		
		if $KPODDM.isEmpty(attrValues)
			return $KPODDM.err('No attributes to update')
		end
		
		return $KPODDM.ok(attrValues)
	end
	
	private function Assoc ConvertWorkAttrValue(String valueType, Dynamic value, String attrName = undefined)
		if $KPODDM.isEmpty(valueType)
			return $KPODDM.err('Value type is required. Attribute: ' + $KPODDM.ifNULL(attrName, ''))
		end
		
		valueType = Str.Upper(valueType)
		
		switch(valueType)
			case 'DATE'
				return .ConvertWorkAttrDateValue(value, attrName)
			end
			case 'BOOLEAN'
				return .ConvertWorkAttrBooleanValue(value, attrName)
			end
			case 'INTEGER'
				return .ConvertWorkAttrIntegerValue(value, attrName)
			end
			case 'STRING'
				return $KPODDM.ok(Str.String(value))
			end
			case 'LIST'
				return .ConvertWorkAttrListValue(value, attrName)
			end
			default
				return $KPODDM.err('Unsupported attribute value type: ' + valueType + '. Attribute: ' + $KPODDM.ifNULL(attrName, ''))
			end
		end
	end
	
	private function Assoc ConvertWorkAttrDateValue(Dynamic value, String attrName = undefined)
		if IsUndefined(value)
			return $KPODDM.err('Date value is undefined. Attribute: ' + $KPODDM.ifNULL(attrName, ''))
		end
		if Type(value) == DateType
			return $KPODDM.ok(value)
		end
		if Type(value) != StringType
			return $KPODDM.err('Date value must be string or date. Attribute: ' + $KPODDM.ifNULL(attrName, ''))
		end
		
		Date parsedValue = .stringToDate(value)
		if IsUndefined(parsedValue)
			return $KPODDM.err('Invalid date value. Attribute: %1. Value: %2', {$KPODDM.ifNULL(attrName, ''), value})
		end
		
		return $KPODDM.ok(parsedValue)
	end
	
	private function Assoc ConvertWorkAttrBooleanValue(Dynamic value, String attrName = undefined)
		if Type(value) == BooleanType
			return $KPODDM.ok(value)
		end
		
		if Type(value) == StringType
			String stringValue = Str.Upper(value)
			
			if stringValue == 'TRUE' || stringValue == '1'
				return $KPODDM.ok(true)
			end
			
			if stringValue == 'FALSE' || stringValue == '0'
				return $KPODDM.ok(false)
			end
		end
		
		return $KPODDM.err('Invalid boolean value. Attribute: ' + $KPODDM.ifNULL(attrName, ''))
	end
	
	private function Assoc ConvertWorkAttrIntegerValue(Dynamic value, String attrName = undefined)
		Assoc res = $KPODDM.Utils.convertValueToInteger(value)
		if !res.ok
			return $KPODDM.err('Invalid integer value. Attribute: ' + $KPODDM.ifNULL(attrName, ''))
		end
		
		return $KPODDM.ok(res.value)
	end
	
	private function Assoc ConvertWorkAttrListValue(Dynamic value, String attrName = undefined)
		if Type(value) == ListType
			return $KPODDM.ok(value)
		end
		
		return $KPODDM.ok({value})
	end
	
	public function Date stringToDate(string dateStr)

		if ($KPODDM.isEmpty(dateStr))
			return UNDEFINED
		end

		if .isISODate(dateStr)
			return Date.StringToDate(dateStr, $Xml.XmlUtil.fISODateFormat)
		elseif .isOScriptDate(dateStr)
			return Str.StringToValue(dateStr)
		elseif .isShortDate(dateStr)
			dateStr = .replaceAll(dateStr, '.', '-')
			return Date.StringToDate(dateStr, '%d-%m-%Y')
		elseif .isLongDate(dateStr)
			dateStr = .replaceAll(dateStr, '.', '-')
			return Date.StringToDate(dateStr, '%d-%m-%Y %H:%M:%S')
		elseif .isSQLShortDate(dateStr)
			dateStr = .replaceAll(dateStr, '.', '-')
			return Date.StringToDate(dateStr, '%Y-%m-%d')
		elseif .isSQLLongDate(dateStr)
			dateStr = .replaceAll(dateStr, '.', '-')
			return Date.StringToDate(dateStr, '%Y-%m-%d %H:%M:%S')
		end
		return undefined
	end
	
	public function boolean isISODate(string dateStr)
		// 2022-12-13T00:00:00
		// 2022-12-13T00:00:00Z
		// 2022-12-13T00:00:00+03:00
		dateStr = .replace(dateStr, '.000Z', '')
		dateStr = .replace(dateStr, '.000', '')

		string pat = '[1-2][0-9][0-9][0-9]-[0,1][0-9]-[0123][0-9]T[0-2][0-9]:[0-5][0-9]:[0-5][0-9]'
		PatFind finder = .getPatFinder('isISODateRx', pat)
		boolean b = isDefined(Pattern.Find(dateStr, finder))
		return b
	end

	public function boolean isOScriptDate(string dateStr)
		// D/2022/12/13:0:0:0
		string pat = "D/[12][0-9]*/[01]*[0-9]*/[0123]*[0-9]:[012][0-9]*:[0-5][0-9]*:[0-5][0-9]*$"
		PatFind finder = .getPatFinder('isOScriptDateRx', pat)
		boolean b = isDefined(Pattern.Find(dateStr, finder))
		return b
	end

	public function boolean isShortDate(string dateStr)
		// 30-08-2022
		dateStr = .replaceAll(dateStr, '.', '-')

		string pat = "[0123][0-9]-[01][0-9]-[12][0-9][0-9][0-9]$"
		PatFind finder = .getPatFinder('isShortDateRx', pat)
		boolean b = isDefined(Pattern.Find(dateStr, finder))
		return b
	end

	public function boolean isLongDate(string dateStr)
		// 05-06-2018 16:11:09
		dateStr = .replaceAll(dateStr, '.', '-')

		string pat = "[0123][0-9]-[01][0-9]-[12][0-9][0-9][0-9] [012][0-9]:[0-5][0-9]:[0-5][0-9]$"
		PatFind finder = .getPatFinder('isLongDateRx', pat)
		boolean b = isDefined(Pattern.Find(dateStr, finder))
		return b
	end

	public function boolean isSQLShortDate(string dateStr)
		// 2018-06-20
		dateStr = .replaceAll(dateStr, '.', '-')

		string pat = "[12][0-9][0-9][0-9]*-[01][0-9]-[0123][0-9]$"
		PatFind finder = .getPatFinder('isSQLShortDateRx', pat)
		boolean b = isDefined(Pattern.Find(dateStr, finder))
		return b
	end

	public function boolean isSQLLongDate(string dateStr)
		//2018-06-20 16:11:09
		dateStr = .replaceAll(dateStr, '.', '-')

		string pat = "[12][0-9]*-[01][0-9]-[0123][0-9] [012][0-9]:[0-5][0-9]:[0-5][0-9]$"
		PatFind finder = .getPatFinder('isSQLLongDateRx', pat)
		boolean b = isDefined(Pattern.Find(dateStr, finder))
		return b
	end
	
	// ----- Переменные для метода stringToDate -----
	public dynamic isISODateRx = undefined
	public dynamic isOScriptDateRx = undefined
	public dynamic isShortDateRx = undefined
	public dynamic isLongDateRx = undefined
	public dynamic isSQLShortDateRx = undefined
	public dynamic isSQLLongDateRx = undefined
	// ----------------------------------------------
	// Метод имплементирует логику ленивого инициализирования скопилированных паттернов для функции
	// stringToDate. В качестве аргумента rxName могут выступать только isISODateRx, isOScriptDateRx,
	// isShortDateRx, isLongDateRx, isSQLShortDateRx, isSQLLongDateRx. При добавлении нового типа
	// формата даты необходимо объявить соответствующую переменную
	private function PatFind getPatFinder(string rxName, string pat)
		if !OS.isFeature(this, rxName)
			return undefined
		end

		if isUndefined(.(rxName))
			.(rxName) = Pattern.CompileFind(pat)
		end
		return .(rxName)
	end
	
	public function string replace(string src, string searchValue, string replaceValue)

		if Str.Locate(src, searchValue) >= 0
			return Str.Replace(src, searchValue, replaceValue)
		end
		return src
	end

	public function string replaceAll(string src, string searchValue, string replaceValue)

		while (Str.Locate(src, searchValue) >= 0)
			src = .replace(src, searchValue, replaceValue)
		end

		return src
	end
end