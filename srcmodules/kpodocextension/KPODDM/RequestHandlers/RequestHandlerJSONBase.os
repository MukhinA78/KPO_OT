package KPODDM::RequestHandlers

public object RequestHandlerJSONBase inherits KPODDM::RequestHandlers::RequestHandlerBase
	
	public boolean doPrettify = false
	
	override function dynamic result(dynamic ctxIn, dynamic ctxOut, dynamic res)
		return res.ok ? .sendOk(ctxOut, this, res) : .sendError(ctxOut, this, res)
	end

	public function dynamic sendOk(Dynamic ctxOut, Object obj, dynamic res = undefined)
		res = isDefined(res) ? res : $KPODDM.ok()
		
		if .doPrettify && $KPODDM.isAssoc(res)
			res = .AssocToPrettyString(res)
		end
		
		return $KPODDM.Utils.sendJSON(ctxOut, obj, res)
	end

	public function dynamic sendError(Dynamic ctxOut, Object obj, dynamic res = undefined)
		res = isDefined(res) ? res : $KPODDM.err('Error')
		
		if .doPrettify && $KPODDM.isAssoc(res)
			res = .AssocToPrettyString(res)
		end
		
		return $KPODDM.Utils.sendJSON(ctxOut, obj, res)
	end
	
	function String AssocToPrettyString(Assoc data, Integer level = 0)
		if $KPODDM.isEmpty(data)
			return ""
		end
		
		String result = ""
		String indent = .GetIndent(level)
		
		String key
		for key in Assoc.Keys(data)
			Dynamic value = data.(key)
			
			if Type(value) == Assoc.AssocType
				result += indent + key + " = {" + Str.EOL()
				result += .AssocToPrettyString(value, level + 1)
				result += indent + "}" + Str.EOL()
			elseif Type(value) == ListType
				result += indent + key + " = " + .ListToPrettyString(value, level) + Str.EOL()
			else
				result += indent + key + " = " + .ValueToPrettyString(value) + Str.EOL()
			end
		end
		
		return result
	end
	
	function String ListToPrettyString(List l, Integer level = 0)
		if $KPODDM.isEmpty(l)
			return "{}"
		end
		
		Boolean hasComplexItems = false
		Dynamic item
		for item in l
			if Type(item) == Assoc.AssocType || Type(item) == ListType
				hasComplexItems = true
				break
			end
		end
		
		if !hasComplexItems
			String result = "{"
			Integer i
			for (i = 1; i <= Length(l); i += 1)
				if i > 1
					result += ", "
				end
				result += .ValueToPrettyString(l[i])
			end
			result += "}"
			return result
		end
		
		String result = "{" + Str.EOL()
		Integer i
		for (i = 1; i <= Length(l); i += 1)
			Dynamic value = l[i]
			String indent = .GetIndent(level + 1)
			
			if Type(value) == Assoc.AssocType
				result += indent + "{" + Str.EOL()
				result += .AssocToPrettyString(value, level + 2)
				result += indent + "}"
			elseif Type(value) == ListType
				result += indent + .ListToPrettyString(value, level + 1)
			else
				result += indent + .ValueToPrettyString(value)
			end
			
			if i < Length(l)
				result += ","
			end
			result += Str.EOL()
		end
		
		result += .GetIndent(level) + "}"
		return result
	end
	
	function String ValueToPrettyString(Dynamic value)
		if !isDefined(value)
			return "undefined"
		end
		
		if isError(value)
			return "[error] " + Str.ValueToString(value)
		end
		
		return Str.ValueToString(value)
	end
	
	function String GetIndent(Integer level)
		String indent = ""
		Integer i
		for (i = 1; i <= level; i += 1)
			indent += Str.Tab()
		end
		return indent
	end
end