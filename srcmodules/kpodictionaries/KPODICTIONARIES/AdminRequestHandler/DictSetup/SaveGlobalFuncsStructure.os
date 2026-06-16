package KPODICTIONARIES::AdminRequestHandler::DictSetup

public object SaveGlobalFuncsStructure inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler

	override	Boolean	fEnabled = true
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()	
		List		StructureData
		Boolean		ok = false
		
		Dynamic		item, patItem
		Integer		currentGFuncID = undefined
		Assoc		retAssoc, dbResults
		
		String		errMsg, \
					sqlInsPMEDocs_Dictionaries_GlobalMethodsDefTmpl = "INSERT INTO PMEDocs_Dictionaries_GlobalMethodsDef (methodName, methodDescription, DictId) VALUES(N'%1', N'%2', %3)", \
					sqlInsPMEDocs_Dictionaries_GlobalMethodsDef = "", \
					sqlDelPMEDocs_Dictionaries_GlobalMethodsDef = "delete from PMEDocs_Dictionaries_GlobalMethodsDef", \
					sqlInsPMEDocs_Dictionaries_GlobalMethodsParamsTmpl = "INSERT INTO PMEDocs_Dictionaries_GlobalMethodsParams (methodId, paramName, fieldName) VALUES(%1, N'%2', N'%3')", \
					sqlInsPMEDocs_Dictionaries_GlobalMethodsParams = "", \
					sqlDelPMEDocs_Dictionaries_GlobalMethodsParams = "delete from PMEDocs_Dictionaries_GlobalMethodsParams", \
					sqlSelPMEDocs_Dictionaries_GlobalMethodsDefTmpl = "Select ID from PMEDocs_Dictionaries_GlobalMethodsDef where methodName = N'%1' and DictId = %2", \
					sqlSelPMEDocs_Dictionaries_GlobalMethodsDef = ""
		
		if (IsFeature(r, 'StructureData'))
			StructureData = Web.FromJSON(r.StructureData)
			ok = TRUE
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlDelPMEDocs_Dictionaries_GlobalMethodsDef)
			if (!dbResults.ok)
				ok = false
				retAssoc = Assoc{"OK":false, "errMsg":dbResults.errMsg }
			end
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlDelPMEDocs_Dictionaries_GlobalMethodsParams)
			if (!dbResults.ok)
				ok = false
				retAssoc = Assoc{"OK":false, "errMsg":dbResults.errMsg }
			end
		end
		
		if (ok)
			for item in StructureData
				
				String funcDescription = Web.DecodeForURL(item.globalFuncDescription)
				funcDescription = Str.ReplaceAll(funcDescription, "'", "''")
				funcDescription = Str.ReplaceAll(funcDescription, '"', '"')
				sqlInsPMEDocs_Dictionaries_GlobalMethodsDef = Str.Format(sqlInsPMEDocs_Dictionaries_GlobalMethodsDefTmpl, item.globalFuncName, funcDescription, item.globalFuncDict)
				
				dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlInsPMEDocs_Dictionaries_GlobalMethodsDef)
				ok = dbResults.ok
				
				if (!ok)
					errMsg = [KPODICTIONARIES.ErrorInsertingToPMEDocs_Dictionaries_GlobalMethodsDefXLATEMsg]
				end
				
				if (ok)
					
					sqlSelPMEDocs_Dictionaries_GlobalMethodsDef = Str.Format(sqlSelPMEDocs_Dictionaries_GlobalMethodsDefTmpl,  item.globalFuncName, item.globalFuncDict)
					dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlSelPMEDocs_Dictionaries_GlobalMethodsDef)
					if (dbResults.ok && Length(dbResults.data) > 0)
						
						ok = true
						currentGFuncID = dbResults[1].ID
					else
						
						ok = false
						errMsg = [KPODICTIONARIES.ErrorSelectingToPMEDocs_Dictionaries_GlobalMethodsDefXLATEMsg]
					end
					if (ok)
						
						for patItem in item.parameters
							
							sqlInsPMEDocs_Dictionaries_GlobalMethodsParams =	Str.Format(sqlInsPMEDocs_Dictionaries_GlobalMethodsParamsTmpl, currentGFuncID, patItem.parameterName, patItem.fieldName);
							dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlInsPMEDocs_Dictionaries_GlobalMethodsParams)													
							ok = dbResults.ok
							if (!dbResults.ok)
								
								errMsg = [KPODICTIONARIES.ErrorInsertigToPMEDocs_Dictionaries_GlobalMethodsParamsXLATEMsg]
							end
						end
					end
				end
			end
		end
		
		retAssoc.OK = ok 
		retAssoc.errMsg = errMsg
		$SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(retAssoc))
		return Undefined
	end
end