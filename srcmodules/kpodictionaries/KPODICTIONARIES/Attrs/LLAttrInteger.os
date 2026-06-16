package KPODICTIONARIES::Attrs

public object LLAttrInteger inherits LLIAPI::LLAttribute::#'Integer'#
	
	override	Boolean	fEnabled = TRUE
	override	String	fName = [KPODICTIONARIES.PmeDocDictionayAttrXLATEMsg]
	override	Integer	fType = 600
	override	String	fSearchHTMLComponentSimple = 'attr\dictAttrSimple.html'
	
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
		
		if IsFeature(newInfo, 'DictionaryDisplayFieldName')
			
			defAssoc.DictionaryDisplayFieldName = newInfo.DictionaryDisplayFieldName
		else
			
			defAssoc.DictionaryDisplayFieldName = undefined
		end
		
		if IsFeature(newInfo, 'TableFieldName')
			
			defAssoc.TableFieldName = newInfo.TableFieldName
		else
			
			defAssoc.TableFieldName = undefined
		end	
		
		if IsFeature(newInfo, 'AnotherAttrNum')
			
			defAssoc.AnotherAttrNum = newInfo.AnotherAttrNum
		else
		
			defAssoc.AnotherAttrNum = undefined
		end
		
		return assoc{"ok":true, "ErrMsg":"", "ApiError":""}
	end
	
	override function List DefSpecsSubclass()
		
		List	specs
		specs = { \
					{ "DictionaryID", IntegerType, FALSE }, \
					{ "DictionaryTableName", StringType, FALSE }, \
					{ "CurrentPrimaryKey", StringType, FALSE }, \
					{ "DictionaryDisplayFieldName", StringType, FALSE}, \
					{ "TableFieldName", StringType, FALSE}, \
					{ "AnotherAttrNum", IntegerType, FALSE }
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
		
		if IsFeature(updateInfo, 'DictionaryDisplayFieldName')
			
			defAssoc.DictionaryDisplayFieldName = updateInfo.DictionaryDisplayFieldName
		else
			
			defAssoc.DictionaryDisplayFieldName = undefined
		end
		
		if IsFeature(updateInfo, 'TableFieldName')
			
			defAssoc.TableFieldName = updateInfo.TableFieldName
		else
			
			defAssoc.TableFieldName = undefined
		end	
		
		if IsFeature(updateInfo, 'AnotherAttrNum')
			
			defAssoc.AnotherAttrNum = updateInfo.AnotherAttrNum
		else
			
			defAssoc.AnotherAttrNum = undefined
		end
		
		return assoc{"ok":true, "ErrMsg":"", "ApiError":""}
	end
	
	override function Assoc SearchInfoGetSubclass(Object prgCtx, Assoc defAssoc, Assoc options)
		
		Assoc		info			= options.SearchInfo
		
		info.DictionaryID			= defAssoc.DictionaryID
		info.DictionaryTableName	= defAssoc.DictionaryTableName
		info.CurrentPrimaryKey		= defAssoc.CurrentPrimaryKey
		info.DictionaryDisplayFieldName = defAssoc.DictionaryDisplayFieldName
		info.TableFieldName			= defAssoc.TableFieldName
		info.AnotherAttrNum			= defAssoc.AnotherAttrNum
		
		return assoc{"ok":true, "ErrMsg":"", "ApiError":""}
	end
	
	/*
	 * Returns the HTML file to use when rendering this attribute on Simple Search / Custom View Search pages.
	 * 
	 * @param	{Object}	prgCtx				A program context for DB access
	 * @param	{Dynamic}	request				The current request.
	 * 
	 * @return	{Assoc}		retVal
	 * @returnFeature {Boolean}	ok				TRUE if there were no errors, FALSE otherwise.
	 * @returnFeature {String}	errMsg			An error message, if applicable.
	 * @returnFeature {Dynamic}	apiError		An API error, is applicable.
	 * @returnFeature {String}	HTMLComponent	The HTML Component to use.
	 */
	override function Assoc SearchGetHTMLComponentSimple(Object	prgCtx, Dynamic	request)
		
		String	HTMLPrefix = $Kernel.ModuleSubsystem.GetItem("kpodictionaries").HTMLPrefix()
		return	Assoc{'ok':TRUE, 'errMsg':'', 'apiError':Undefined, 'HTMLComponent':'', "HTMLComponent": HTMLPrefix + .fSearchHTMLComponentSimple}
	end
end