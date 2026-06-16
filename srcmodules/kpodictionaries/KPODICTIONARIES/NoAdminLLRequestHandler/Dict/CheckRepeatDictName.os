package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object CheckRepeatDictName inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object		prgCtx	= .PrgSession()
		String		DictTableName = Web.DecodeForURL(r.DictionaryTableName),\
					sqlExistTable = "SELECT TOP 1 * FROM ",\
					sqlStr = "", \
					whereRequestStr = ""
					
		Dynamic		dbResults, item
		Assoc		installed
		Integer		i = 1
		List		locales
		
		installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		
		for item in installed.installedLanguages
			
			locales = List.SetAdd(locales, item.langCode)
		end
		
		for item in locales
			
			if( i > 1 )
				
				whereRequestStr += " OR "
			end
			
			whereRequestStr += "( DictName = N'" + r.("DictName_" + item) + "' AND languageCode = N'" + item + "' ) "
			i +=1
		end
		
		sqlStr = "SELECT * FROM PMEDocs_DictNames where " + whereRequestStr
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		if(!dbResults.ok)
			
			return .err(ctxOut, dbResults.errMsg + " " + sqlStr)
		end
		if(Length(dbResults.data) > 0)
			
			return .ok(ctxOut, false, [KPODICTIONARIES.DictNameAlreadyExistXLATEMsg])
		end
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlExistTable + DictTableName)
		if(!dbResults.ok)
			
			return .ok(ctxOut, true)
		else
			
			return .ok(ctxOut, false, [KPODICTIONARIES.TableAlreadyExistXLATEMsg])
		end
	end
	
	override function void SetPrototype()
		.fPrototype = {}
	end
end