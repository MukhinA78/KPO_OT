package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object getDicFieldsByAttr inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {
		{'CatID', IntegerType, 'CatID', false},
		{'AttrID', 2, 'IntegerType', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object		prgCtx = .PrgSession()
		Assoc		ret	= Assoc{"ok":true,"errMsg":"","data":undefined}
		
		Integer		dictionaryID
		Dynamic		attrData, attrDefs, attrDef, item
		
		attrData = $LLIAPI.AttrUtil.AttrDefGet(prgCtx, r.CatID)
		if (attrData.OK) 
			attrDefs = AttrData.Definition
			for item in AttrDefs.Children
				if (item.ID == r.AttrID)
					AttrDef = item
					break
				end 
			end
			if isDefined(AttrDef) && isFeature(AttrDef, 'DictionaryID') && (AttrDef.Type == 620 || AttrDef.Type == 621)
				dictionaryID = attrDef.DictionaryID
			else
				ret.ok = false
				ret.errMsg = "Assign attribute is't 'multi-dictionary attribute'"
			end 
		else
			ret.ok = false
			ret.errMsg = AttrData.errMsg
		end
		
		Assoc	fieldsData
		if(ret.ok)
			if isDefined(dictionaryID)
				
				fieldsData = $KPODICTIONARIES.uTILS.GetDictionaryFields(prgCtx, dictionaryID)
				if (!fieldsData.ok)
					ret.ok = false
					ret.errMsg = fieldsData.errMsg
				else
					ret.data = fieldsData.value
					ret.tableName = AttrDef.DictionaryTableName
					ret.teblePK = AttrDef.CurrentPrimaryKey
				end
			else
				ret.ok = false
				ret.errMsg = "Paremeter 'DictionaryID' is empty."
			end
		end
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
	
	override function void SetPrototype()
		.fPrototype = {	
			{'CatID', 2, 'CatID', FALSE},
			{'AttrID', 2, 'AttrID', FALSE}}
	end
end