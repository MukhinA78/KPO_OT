package KPODICTIONARIES::Attrs

public object LLAttrMultiInteger inherits LLIAPI::LLAttribute::#'Integer'#
	
	override	Boolean	fEnabled = TRUE
	override	String	fName = [KPODICTIONARIES.PmeDocDictionayMAttrXLATEMsg]
	override	Integer	fType = 620
	public		String	fLabelDisplay  = ""
	
	override function Assoc DefNewSubclass(Object prgCtx, Assoc newInfo)
		
		Assoc		defAssoc = newInfo.DefAssoc
			
		if IsFeature(newInfo, 'DictionaryID')
			
			defAssoc.DictionaryID = newInfo.DictionaryID
		else
			
			defAssoc.DictionaryID = undefined
		end
		if IsFeature(newInfo, 'DictionaryTableName')
			
			defAssoc.DictionaryTableName = newInfo.DictionaryTableName
		else
			
			defAssoc.DictionaryTableName = undefined
		end
		if IsFeature(newInfo, 'CurrentPrimaryKey')
			
			defAssoc.CurrentPrimaryKey = newInfo.CurrentPrimaryKey
		else
			
			defAssoc.CurrentPrimaryKey = undefined
		end
		
		return assoc{"ok":true, "ErrMsg":"", "ApiError":""}
	end
	
	override function List DefSpecsSubclass()
		List	specs
		specs = { \
					{ "DictionaryID", IntegerType, FALSE }, \
					{ "DictionaryTableName", StringType, FALSE }, \
					{ "CurrentPrimaryKey", StringType, FALSE } \
		}
		return specs
	end
	
	override function Assoc DefUpdateSubclass(Object prgCtx, Assoc updateInfo)
		
		Assoc		defAssoc = updateInfo.DefAssoc
		
		if IsFeature(updateInfo, 'DictionaryID')
			
			defAssoc.DictionaryID = updateInfo.DictionaryID
		else
			
			defAssoc.DictionaryID = undefined
		end	
		if IsFeature(updateInfo, 'DictionaryTableName')
			
			defAssoc.DictionaryTableName = updateInfo.DictionaryTableName
		else
			
			defAssoc.DictionaryTableName = undefined
		end
		if IsFeature(updateInfo, 'CurrentPrimaryKey')
			
			defAssoc.CurrentPrimaryKey = updateInfo.CurrentPrimaryKey
		else
			
			defAssoc.CurrentPrimaryKey = undefined
		end
		
		return assoc{"ok":true, "ErrMsg":"", "ApiError":""}
	end
	
	override function Assoc SearchInfoGetSubclass(Object prgCtx, Assoc defAssoc, Assoc options)
		
		Assoc		info			= options.SearchInfo
		
		info.DictionaryID			= defAssoc.DictionaryID
		info.DictionaryTableName	= defAssoc.DictionaryTableName
		info.CurrentPrimaryKey		= defAssoc.CurrentPrimaryKey
		
		return assoc{"ok":true, "ErrMsg":"", "ApiError":""}
	end
end