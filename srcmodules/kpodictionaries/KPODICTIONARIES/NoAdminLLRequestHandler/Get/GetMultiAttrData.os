package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetMultiAttrData inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {\
		{'currentDictionaryID', IntegerType, 'currentDictionaryID', false}, \
		{'currentDocID', IntegerType, 'currentDocID', false} \ 
	}
	
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r)
		
		Object		prgCtx	= .PrgSession()
		String		outString, colColumnsStr, filtersColumnsStr
		
		Assoc		colAssocData, dictType =  $KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, r.currentDictionaryID)
		Dynamic		colDataStr, filtersValueData = undefined, sortData = undefined
		if (IsFeature(r, 'filtersData'))
			filtersValueData = Web.FromJSON(r.filtersData)
		end
		if (IsFeature(r, 'sort'))
			sortData = Web.FromJSON(r.sort)
		end
		colAssocData		=	$KPODICTIONARIES.Utils.getCurrentDictionaryColumns(prgCtx, r.currentDictionaryID, dictType, filtersValueData)
		colColumnsStr		=	web.toJSON(colAssocData.columns)//colJSONData.outString
		filtersColumnsStr	=	web.toJSON(colAssocData.filters)//colAssocData.filtersJSONData.outString 
		//
		if (IsFeature(r, 'IsAttribute') && IsDefined(r.IsAttribute) && r.IsAttribute ==  '1')
			if (IsFeature(r, 'IsSearch') && IsDefined(r.IsSearch) && r.IsSearch ==  '1')
				colDataStr	=	$KPODICTIONARIES.Utils.getCurrentDictionaryData(
									prgCtx,
									r.currentDictionaryID,
									dictType,
									colAssocData,
									Str.StringToValue(r.page),
									Str.StringToValue(r.limit),
									filtersValueData,
									sortData,
									.Url(),
									Undefined,
									r.IsAttribute,
									r.IsSearch,
									r.currentDocID)
			else
				colDataStr	=	$KPODICTIONARIES.Utils.getCurrentDictionaryData(
									prgCtx,
									r.currentDictionaryID,
									dictType,
									colAssocData,
									Str.StringToValue(r.page),
									Str.StringToValue(r.limit),
									filtersValueData,
									sortData,
									.Url(),
									Undefined,
									r.IsAttribute,
									Undefined,
									r.currentDocID)
			end
		else
			if (IsFeature(r, 'IsSearch') && IsDefined(r.IsSearch) && r.IsSearch ==  '1')
				colDataStr	=	$KPODICTIONARIES.Utils.getCurrentDictionaryData(
									prgCtx,
									r.currentDictionaryID,
									dictType,
									colAssocData,
									Str.StringToValue(r.page),
									Str.StringToValue(r.limit),
									filtersValueData,
									sortData,
									.Url(),
									Undefined,
									Undefined,
									r.IsSearch,
									r.currentDocID)
			else
				colDataStr	=	$KPODICTIONARIES.Utils.getCurrentDictionaryData(
									prgCtx,
									r.currentDictionaryID,
									dictType,
									colAssocData,
									Str.StringToValue(r.page),
									Str.StringToValue(r.limit),
									filtersValueData,
									sortData,
									.Url(),
									Undefined,
									Undefined,
									Undefined,
									r.currentDocID)
			end
		end
		//
		if (!IsDefined(colColumnsStr))
			colColumnsStr = '[]'
		end
		if (!IsDefined(filtersColumnsStr))
			filtersColumnsStr = '[]'
		end
		if (!IsDefined(filtersColumnsStr))
			filtersColumnsStr = '[]'
		end
		
		outString	=  "{""ok"":true,""columnData"":"	+ colColumnsStr
		outString	+= ","
		outString	+= """filtersData"":"	+ filtersColumnsStr
		outString	+= ","
		
		if (IsFeature(r, 'filtersData') && IsDefined(r.filtersData))
			outString	+= """filtersValueData"":"	+ r.filtersData
			outString	+= ","
		end
		
		if (IsDefined(colDataStr))
			outString	+= """DicrionaryGridData"":"	+ colDataStr.outString //Web.ToJSON(colDataStr.rawData)//
			outString	+= ","
			outString	+= """totalCount"":"	+ Str.ValueToString(colDataStr.totalCount)
			outString	+= ","
			outString	+= """currentPrimaryKey"":"""	+ colDataStr.currentPrimaryKey + """}"
		else
			outString	+= """DicrionaryGridData"":"	+ '[]'
			outString	+= ","
			outString	+= """totalCount"":"	+ '0'
			outString	+= ","
			outString	+= """currentPrimaryKey"":"""	+ "null" + """}"
		end
		outString = str.replaceAll(outString, str.CRLF, " ")
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, outString)
	end
end