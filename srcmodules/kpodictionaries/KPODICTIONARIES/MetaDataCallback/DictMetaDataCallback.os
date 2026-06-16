package KPODICTIONARIES::MetaDataCallback

public object DictMetaDataCallback inherits INDEXLIBRARY::MetaDataCallback
	
	override	Boolean	fEnabled = true
	
	override 	function Assoc Execute(Object prgCtx, \
							DAPINODE node, \
							DAPIVERSION	version = Undefined,\
							Assoc		dataPkg = Undefined)
		
		Assoc 		retVal, result, mCats, curCatDef, attrsID, geionsName = Assoc.CreateAssoc()
		Integer		versionNum
		Dynamic 	apiError, cat, rec, attr
		String		errMsg, attrName
		List		allCats, attrs
		Boolean		ok = true
		
		attrsID = Assoc.CreateAssoc()
		Assoc AttrsDefinitions = Assoc.CreateAssoc()
		
		if (IsNotError(version) && IsDefined(version))
			versionNum = version.pNumber
		else
			versionNum = node.pVersionNum
		end
		result = $LLIApi.AttrUtil.GetValuesForIndexing(prgCtx, node.pID, versionNum, 'Attr')
		if (! result.ok)
			ok = false
			retVal = result
		else
			allCats = Assoc.Keys(result.Categories)
			for cat in allCats
				for rec in result.records
					if (rec.CatID == cat)
						mCats.(cat) = Assoc.CreateAssoc()
						mCats.(cat).CatID = cat
						mCats.(cat).CatVer = rec.CatVerNum
						break
					end
				end
				
				if !IsFeature(mCats, cat)
					continue
				end
				curCatDef = $LLIApi.AttrUtil.AttrDefGet(prgCtx, mCats.(cat).CatID, mCats.(cat).CatVer)
				if (curCatDef.ok)
					for attr in curCatDef.Definition.Children
						if (attr.Type == 600 || attr.Type == 601)
							attrName = 'Attr_' + Str.String(mCats.(cat).CatID) + '_' + Str.String(attr.ID)
							//geionsName.(attrName) = curCatDef.Definition.DisplayName + ":" + attr.DisplayName + " (View)"
							geionsName.(attrName) = attrName + "_DV"
							attrs = List.SetAdd(attrs, attrName)
							attrsID.(attrName) = attr.ID
							AttrsDefinitions.(attrName) = attr
						end
					end
				else
					ok = false
					errMsg = curCatDef.errMsg
					apiError = curCatDef.apiError
					break
				end
			end
			
			if (ok)
				for rec in result.records
					
					if (rec.Name in attrs)
						
						attr = AttrsDefinitions.(rec.Name)
						if (rec.value && attr.DictionaryID && attr.DictionaryTableName && attr.CurrentPrimaryKey)
							String dValue = $kpodictionaries.Utils.GetDisplayValueForSearch(prgCtx, attr/*attr definition*/, rec.value)
							$IndexObject.IndexObjectUtils.MetaString(geionsName.(rec.Name), /*valueList*/dValue, dataPkg )
						end
					end
				end
			end
		end
		
		if (IsUndefined(retVal.ok))
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.metaString = ''
		end
		
		return retVal
	end
	
	override function Assoc Registration()
		Assoc	a
		a.include = true
		a.applTypes = {}
		a.nodetypes = {848, 144, 136, 0}
		if isDefined($ELSEARCH)
			a = .ExcludeELTypes(a)
		end
		return a
	end
end
