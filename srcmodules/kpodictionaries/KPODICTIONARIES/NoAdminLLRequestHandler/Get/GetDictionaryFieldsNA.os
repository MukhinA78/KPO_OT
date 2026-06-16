package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetDictionaryFieldsNA inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {{'DictID', IntegerType, 'DictID', FALSE}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		
		Object		prgCtx	= .PrgSession()
		Dynamic		Ses = prgCtx.fDSession.fSession, dbResults, item
		String		outString
		integer		i
		Assoc		result, \
					RefDictionaryAttrs, \
					DictionaryAttrs = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, request.DictID), \
					dictType = $KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, request.DictID)
		
		if(dictType.type == 'compound')
			
			result.refAttrsStructure = {}
			result.refDictID = {}
			for (i = 2;i<=Length(dictType.refDictId); i+=1)
				
				RefDictionaryAttrs = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, dictType.refDictId[i])
				if (RefDictionaryAttrs.OK)
					
					result.refAttrsStructure = List.setAdd(result.refAttrsStructure, RefDictionaryAttrs.value)
					result.refDictID = List.setAdd(result.refDictID,dictType.refDictId[i])
				end
			end
		end
		
		if (DictionaryAttrs.OK)
			
			result.OK = true
			result.attrsStructure = DictionaryAttrs.value
			result.attrsValue = Assoc.CreateAssoc()
			result.attrsValue.showInAttr = 0
			result.attrsValue.showInSearch = 0
			
			outString = Web.ToJSON(result)
		else
			
			result.OK = false
			Result = DictionaryAttrs
		end
		
		if(result.OK && IsFeature(request, 'pk') && IsFeature(request, 'pkValue') && request.pk != '' && request.pkValue != '')
			
			String SqlGetValue = "select * from " + request.DictTableName + " where " + request.pk + " = " + request.pkValue
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, SqlGetValue)
			if(dbResults.ok)
				
				result.OK = true
				for item in DictionaryAttrs.value
					
					if(item.InternalDataType == 'ObjectRef')
						
						Integer objID = dbResults.data[1].(item.InternalAttrName)
						if(IsDefined(objID))
							
							Dynamic dNode = DAPI.GetNodeByID(Ses, objID)
							if IsDefined (dNode) && IsNotError (dNode)
								
								dbResults.data[1].(item.InternalAttrName + "_DisplayAttrValue") = dNode.pName
							end
						end
					else
						if(dbResults.data[1].(item.InternalAttrName) == 'NULL')
							
							dbResults.data[1].(item.InternalAttrName) = ''
						end
					end
				end
				//
				result.attrsValue = dbResults.data[1]
				outString = Web.ToJSON(result)
			else
				
				result.OK = FALSE
				result.errMsg = 'Error. Can`t get values of dictionary.'
				outString = Web.ToJSON(result)
			end
		end
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, outString)
	end
	
	override function void SetPrototype()
		
		.fPrototype ={{'DictID', IntegerType, "DictID", false}}
	end
end