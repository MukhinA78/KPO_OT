package KPODICTIONARIES::AdminRequestHandler::DB

public object dropdbs inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler

	override	Boolean	fEnabled = true
	override script Execute
		function Dynamic Execute(\
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request)
			
			Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
			
			Dynamic		item
			Assoc		dbResults
			String		TName, dropDTableTmpl = " drop table %1", dropDTable
			
			String sqlGetDictionariesTable = "select TableName from PMEDocs_DictionariesList"
			dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlGetDictionariesTable, true)
			
			if (IsNotError(dbResults.ok) && Length(dbResults.data) > 0)
				
				for item in dbResults
					
					TName = item.TableName
					dropDTable = Str.Format(dropDTableTmpl, TName)
					dbResults = $SSCommon.Utils.execSQL(prgCtx, this, dropDTable, true)
				end
			end
			//
			Assoc	result = dropDBSchema_SQL(prgCtx)
			$SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(result))
			return Undefined
		end
		
		function Assoc dropDBSchema_SQL(Object	prgCtx)
			
			Assoc result = Assoc.CreateAssoc()
			Dynamic res
			String	path = $Kernel.ModuleSubsystem.GetItem('KPODICTIONARIES').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()
			String	schemaName = prgCtx.fDbConnect.fDbInfo.username,
					querySrcipt = SubstScriptParams(path + 'drop_dictionary.sql', {schemaName})
			if (isDefined (querySrcipt) && querySrcipt <> '')
				//Adding script schema
				res = $SSCommon.Utils.execSQL(prgCtx, this, querySrcipt, true)
				if (!res.ok)
					result.OK = FALSE
					result.errMsg = 'Problem in dropping dictionarys tables. ' + Error.ErrorToString(res)
					return result
				end
			end
			
			result.ok = TRUE
			result.errMsg = ''
			
			return result
		end
		
		function String SubstScriptParams(String scriptFileName, List valueListStr)
			
			//String querySrcipt = Str.FileToString(scriptFileName)
			String querySrcipt = GetScriptFromFile(scriptFileName)
			
			if (!isDefined (querySrcipt) || querySrcipt == '')
				return querySrcipt
			end
			
			String res = querySrcipt
			Integer i
			String findPat
			
			for (i = 1; i <= Length(valueListStr); i += 1)
				if (i < 10)
					findPat = '%0' + Str.ValueToString(i)
				else
					findPat = '%' + Str.ValueToString(i)
				end
				res = Str.ReplaceAll(res, findPat, valueListStr[i])
			end
			return res
		end
		
		function String GetScriptFromFile(String fileName)
			
			String res = ''
			File	fr
			fr = File.Open(fileName, File.ReadMode)
			Dynamic s
			if (!IsError(fr))
				for (s = File.Read(fr); \
					s != File.E_Eof; \
					s = File.Read(fr))
					res += s + ' '
				end
				File.Close(fr)
			end
			return res
		end
	endscript
end