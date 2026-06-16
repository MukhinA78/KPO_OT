package SSCOMMON::AdminRequestHandlers

public object runSQLScript inherits SSCOMMON::SSCommonAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		String		resultStr, scriptsPath = r.scriptsPath, scriptName = r.scriptName
		String		schemaName = prgCtx.fDbConnect.fDbInfo.username
		String		querySrcipt = .SubstScriptParams( scriptsPath + scriptName, {schemaName} )
		Dynamic		res
		Assoc		result
		Dynamic		installParams
		if( r.installParams )
			installParams = Web.FromJSON(  r.installParams )
			installParams = List.SetAdd( installParams, schemaName )
			querySrcipt = .SubstScriptParams( scriptsPath + scriptName, installParams )
		end
		
		if(isDefined (querySrcipt) && querySrcipt <> '')
			
			res = $SSCommon.Utils.execSQL(prgCtx, this, querySrcipt, false );
			result.OK = res.ok
			result.errMsg = res.errMsg;
		else
			
			result.OK = FALSE
			result.errMsg = [SSCOMMON.SQLScriptIsNotFind] + " [" + scriptName + "]"
		end
		
		resultStr = Web.ToJSON( result )
		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
		return Undefined
	end

	
	public function String GetScriptFromFile(String fileName)
		
		String	res = '', s = ''
		File	fr
		fr = File.Open( fileName, File.ReadMode )
		if ( !IsError( fr ) )
			for ( s = File.Read( fr ); \
				s != File.E_Eof; \
				s = File.Read( fr ) )
				
				res += s + ' '
			end
			File.Close( fr );
		end
		return res
	end
	
	public function String SubstScriptParams(String scriptFileName, List valueListStr)
		
		String querySrcipt = .GetScriptFromFile(scriptFileName)
		
		if( !isDefined (querySrcipt) || querySrcipt == '')
			return querySrcipt;
		end
		
		//String res = querySrcipt
		//Integer i
		//String findPat
		/*
		for( i = 1; i <= Length(valueListStr); i += 1 )
			if ( i < 10 )
				findPat = '%0' + Str.ValueToString(i)
			else
				findPat = '%' + Str.ValueToString(i)
			end
			res = Str.ReplaceAll(res, findPat, valueListStr[i])
		end
		*/
		querySrcipt = Str.FormatList( querySrcipt, valueListStr )
		return querySrcipt
	end

end
