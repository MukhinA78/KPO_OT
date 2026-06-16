package KPODDM

public Object KPODDMGlobals inherits KERNEL::Globals
	
	public Object Utils = KPODDM::Utils::Utils
	public Object SQLUtils = KPODDM::Utils::SQLUtils
	public Object WorkUtils = KPODDM::Utils::WorkUtils
	
	public Object DDMUtils = KPODDM::Utils::DDMUtils
	public Object DisciplinesExtendedUtils = KPODDM::Utils::DisciplinesExtendedUtils
	public Object ReportUtils = KPODDM::Utils::ReportUtils
	public Object DDMWorkUtils = KPODDM::Utils::DDMWorkUtils
	public Object NotificationUtils = KPODDM::Utils::NotificationUtils
	public Object AuditUtils = KPODDM::Utils::AuditUtils
	public Object WFRoleTaskAssignmentUtils = KPODDM::Utils::WFRoleTaskAssignmentUtils
	public Object OverrideUtils = KPODDM::Utils::OverrideUtils

	public Object Logger
	public list agents
	
	public Integer MDRColumnsRowIndex = 7
	public List MDRColumns = {
		'Document Drawing Number / Ref.', 
		'Discipline',
		'Document/Drawing Title',
		'Book index',
		'Book number'
	}
	
	private string serverName = undefined
	
	public function Assoc ok(Dynamic value = Undefined, Assoc args = undefined)
		Assoc res = Assoc{'ok':true, 'warning': false, 'value': value}

		if .isNotEmpty(args)
			res = Assoc.Merge(res, args)
		end

		return res
	end

	public function Assoc warn(Dynamic errMsg = 'Warning', Dynamic args = Undefined, Dynamic value = Undefined)
		String message = Str.String(errMsg)

		if .isNotEmpty(args)
			message = Type(args) == ListType ? Str.FormatList(message, args) : Str.Format(message, Str.String(args))
		end

		return Assoc{'ok':true, 'warning': true, 'errMsg': message, 'value': value}
	end

	public function Assoc err(Dynamic errMsg = 'Error', Dynamic args = Undefined, String apiError = Undefined)
		String message = Str.String(errMsg)

		if .isNotEmpty(args)
			message = Type(args) == ListType ? Str.FormatList(message, args) : Str.Format(message, Str.String(args))
		end

		assoc res = Assoc{'ok':false, 'warning': false, 'errMsg': message}
		if IsDefined(apiError)
			res.apiError = apiError
		end

		return res
	end
	
	function endTransReturnRes(Object prgCtx, Assoc res, boolean commit = false)
		commit ? prgCtx.fDbConnect.EndTrans(true) : prgCtx.fDbConnect.EndTrans(false)
		return res
	end
	
	public function Boolean isEmpty(Dynamic value, Dynamic key = Undefined)
		if IsUndefined(value)
			return true
		end

		Integer valueType = Type(value)

		if valueType == Assoc.AssocType
			if Length(Assoc.keys(value)) == 0
				return true
			end

			if IsDefined(key)
				if !IsFeature(value, key)
					return true
				end
				return .isEmpty(value.(key))
			else
				return Length(Assoc.keys(value)) == 0
			end

		elseif valueType == RecArray.RecordType
			List values = RecArray.getRecord(value)
			if Length(values) == 0
				return true
			end

			if IsDefined(key)
				if !IsFeature(value, key)
					return true
				end
				return .isEmpty(value.(key))
			end
			return false
		
		elseif valueType == ListType
			if Length(value) == 0
				return true
			end

			if Length(value) == 1 and .isEmpty(value[1])
				return true
			end

			if IsDefined(key)
				if Length(value) < key
					return true
				end
				return .isEmpty(value[key])
			end
			return false

		elseif valueType == ObjectType || valueType==Frame.FrameType
			if Length(value) == 0
				return true
			end

			if IsDefined(key)
				if !IsFeature(value, key)
					return true
				end
				return .isEmpty(value.(key))
			end

			return false
		end

		return value == '' or length(value) == 0
	end

	public function Boolean isNotEmpty(Dynamic value, Dynamic key = Undefined)
		return !.isEmpty(value, key)
	end
	
	public function dynamic ifNULL(dynamic value, dynamic substitute)
		return .isEmpty(value) ? substitute : value
	end
	
	public function boolean isString(dynamic value, string key = undefined)
		if isUndefined(value)
			return false
		end
		if isDefined(key) and Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if !isFeature(value, key)
				return false
			end
			return .isString(value.(key))
		end

		return Type(value) == StringType
	end

	public function boolean isInteger(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isInteger(value.(key))
				end
			end
		end

		return Type(value) == IntegerType
	end
	
	public function boolean isReal(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isReal(value.(key))
				end
			end
		end

		return Type(value) == RealType
	end
	
	public function boolean isBoolean(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isBoolean(value.(key))
				end
			end
		end

		return Type(value) == BooleanType
	end

	public function boolean isDate(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isDate(value.(key))
				end
			end
		end

		return Type(value) == DateType
	end

	public function boolean isList(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isList(value.(key))
				end
			end
		end

		return Type(value) == ListType
	end
	
	public function boolean isAssoc(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if(.isEmpty(key))
				return true
			end

			if !isFeature(value, key)
				return false
			else
				return .isAssoc(value.(key))
			end
		elseif Type(value) == RecArray.RecordType
			if(.isEmpty(key))
				return false
			end
			if !isFeature(value, key)
				return false
			else
				return .isAssoc(value.(key))
			end
		end

		return false
	end
	
	public function boolean isRecArray(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isRecArray(value.(key))
				end
			end
		end

		return Type(value) == RecArray.RecArrayType
	end
	
	public function boolean isRecord(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isRecord(value.(key))
				end
			end
		end

		return Type(value) == RecArray.RecordType
	end
	
	public function boolean isDAPINode(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isDAPINode(value.(key))
				end
			end
		end

		return Type(value) == DAPI.DAPINodeType
	end
	
	public function list cleanList(list l, integer valueType = undefined, boolean uniqueOnly = false, boolean removeEmpty = false, boolean removeErrors = false)
		if $KPODDM.isEmpty(l)
			return {}
		end
		l = List.setRemove(l, undefined)

		dynamic item
		list tmp
		for item in l
			continueif (isDefined(valueType) && Type(item) != valueType)
			continueif (removeEmpty && $KPODDM.isEmpty(item))
			continueif (removeErrors && isError(item))
			tmp = {@tmp, item}
		end

		if uniqueOnly
			tmp = Set.fromList(tmp).toList()
		end
		return tmp
	end
	
	public function list crossLists(list a, list b)
		if $KPODDM.isEmpty(a) or $KPODDM.isEmpty(b)
			return a
		end

		list cross = {}
		dynamic val
		for val in a
			continueif !(val in b)
			cross = List.setAdd(cross, val)
		end
		return cross
	end
	
	public function list exceptList(list a, list b)
		if $KPODDM.isEmpty(a) or $KPODDM.isEmpty(b)
			return a
		end

		list res = {}
		dynamic val
		for val in a
			continueif val in b
			res = List.setAdd(res, val)
		end
		return res
	end
	
	public function boolean equalsList(list a, list b)
		a = .uniqueList(a)
		b = .uniqueList(b)

		if Length(a) != Length(b)
			return false
		end

		dynamic val
		for val in a
			continueif (val in b)
			return false
		end

		return true
	end
	
	public function list uniqueList(list a)
		list b = {}
		dynamic item

		for item in a
			b = List.SetAdd(b, item)
		end

		return b
	end
	
	public function dynamic fromJSON(dynamic value, boolean noChange = false, boolean compressSpaces = true)
		if !$KPODDM.isString(value)
			return undefined
		end
		
		if !noChange
			value = Str.trim(value)
			value = compressSpaces ? Str.compress(value) : value
			value = Str.replaceAll(value, Str.EOL(), '')
			value = Str.replaceAll(value, Str.Tab(), '')
		end
		if (value[1] != '{' && value[1] != '[') //JSON string could start only from [ or { symbol
			return undefined
		end
		return WEB.fromJSON(value)
	end
	
	// TODO - not in use
	public function string toString(dynamic value)
		return .isString(value) ? value : Str.ValueToString(value)
	end

	public function dynamic convertValue(dynamic value, integer target = undefined)
		if .isEmpty(value)
			return Undefined
		end
		if .isList(value)
			value = value[1]
		end
		if Type(value) == target
			return value
		end

		if .isString(value) && isUndefined(target)
			value = Str.StringToValue(value)
			if isError(value) or isUndefined(value)
				return Undefined
			end
		elseif .isString(value) && target == IntegerType
			value = Str.StringToInteger(value)
			if isError(value) or isUndefined(value)
				return Undefined
			end
		elseif target == StringType
			value = Str.ValueToString(value)
		end
		return value
	end
	
	function Assoc ReplaceSubstringInAssocKeys(Assoc dataIn, string fromStr, string toStr, boolean makeCopy = true, boolean forceReplace = true)
		if $KPODDM.isEmpty(dataIn) || $KPODDM.isEmpty(fromStr) || $KPODDM.isEmpty(toStr)
			return dataIn
		end
		assoc data = makeCopy ? Assoc.Copy(dataIn) : dataIn
		
		string key
	    for key in Assoc.Keys(data)
	    	continueif $KPODDM.isEmpty(Str.Locate(key, fromStr))
	    	
	        String newKey = Str.ReplaceAll(key, fromStr, toStr)
	    	continueif Assoc.IsKey(data, newKey) && !forceReplace
	    	
        	data.(newKey) = data.(key)
            Assoc.Delete(data, key)
	    end
	
	    return data
	end
	
	function List ReplaceSubstringInListStringValues(List lst, String fromStr, String toStr)
		if $KPODDM.isEmpty(lst) || $KPODDM.isEmpty(fromStr) || $KPODDM.isEmpty(toStr)
			return lst
		end
		
		Integer i
		for (i = 1; i <= Length(lst); i += 1)
			continueif !$KPODDM.isString(lst[i])
			continueif $KPODDM.isEmpty(Str.Locate(lst[i], fromStr))
			
			lst[i] = Str.ReplaceAll(lst[i], fromStr, toStr)
		end

		return lst
	end
	
	function Dynamic UnexpandValue(Dynamic valueIn, Integer valueType = undefined)
		Dynamic value = undefined
		
		if Type(valueIn) == ListType
			if $KPODDM.isEmpty(valueIn)
				return undefined
			end
			value = valueIn[1]
		else
			value = valueIn
		end
		
		if isDefined(valueType) && Type(value) != valueType
			return undefined
		end
		
		return value
	end
	
	function Assoc UnexpandAssocValues(Assoc dataIn, Integer valueType = undefined, Boolean makeCopy = true)
		if $KPODDM.isEmpty(dataIn)
			return dataIn
		end
		
		Assoc data = makeCopy ? Assoc.Copy(dataIn) : dataIn
		
		String key
		for key in Assoc.Keys(data)
			data.(key) = .UnexpandValue(data.(key), valueType)
		end
		
		return data
	end
	
	function Assoc ReplaceAssocKeysByMap(Assoc dataIn, Assoc keyMap, Boolean makeCopy = true, Boolean forceReplace = true)
		if $KPODDM.isEmpty(dataIn) || $KPODDM.isEmpty(keyMap)
			return dataIn
		end
		
		Assoc data = makeCopy ? Assoc.Copy(dataIn) : dataIn
		
		String oldKey
		for oldKey in Assoc.Keys(keyMap)
			continueif !Assoc.IsKey(data, oldKey)
			
			String newKey = keyMap.(oldKey)
			continueif $KPODDM.isEmpty(newKey)
			continueif Assoc.IsKey(data, newKey) && !forceReplace
			
			data.(newKey) = data.(oldKey)
			Assoc.Delete(data, oldKey)
		end
		
		return data
	end
	
	function Assoc ReplaceAssocKeysByLists(Assoc dataIn, List fromKeys, List toKeys, Boolean makeCopy = true, Boolean forceReplace = true)
	    if $KPODDM.isEmpty(dataIn) || $KPODDM.isEmpty(fromKeys) || $KPODDM.isEmpty(toKeys)
	        return dataIn
	    end
	    if Length(fromKeys) != Length(toKeys)
	        return dataIn
	    end
	
	    Assoc keyMap = Assoc{}
	    Integer i
	    for (i = 1; i <= Length(fromKeys); i += 1)
	        keyMap.(fromKeys[i]) = toKeys[i]
	    end
	
	    return .ReplaceAssocKeysByMap(dataIn, keyMap, makeCopy, forceReplace)
	end
	
	public function string getServerName()
		if isDefined(.serverName)
			return .serverName
		end
		string res = $Kernel.SystemPreferences.GetPrefGeneral('Server')
		.serverName = res
		return .serverName
	end
end
