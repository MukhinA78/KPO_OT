package KPOBRAVAEXTENSION::AdminRequestHandlers::Settings::db

public object runSQLScript inherits KPOBRAVAEXTENSION::AdminRequestHandlers::AdminRequestHandler
	
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		String		scriptsPath = r.scriptsPath, scriptName = r.scriptName
		String		schemaName = prgCtx.fDbConnect.fDbInfo.username
		String		querySrcipt = .SubstScriptParams( scriptsPath + scriptName, {schemaName} )
		Dynamic		res
		Dynamic		installParams
		if( r.installParams )
			installParams = Web.FromJSON(  r.installParams )
			installParams = List.SetAdd( installParams, schemaName )
			querySrcipt = .SubstScriptParams( scriptsPath + scriptName, installParams )
		end
		
		if(isDefined (querySrcipt) && querySrcipt <> '')
			
			res = $SSCommon.Utils.execSQL(prgCtx, this, querySrcipt, false )
			if( res.ok )
				return .ok( ctxOut )
			end
			return .err( ctxOut, "RH::runSQLScript[ execSQL ] Error: " + res.errMsg + " SQL: ( " + querySrcipt + " )")
		else
			return .err( ctxOut, "RH::runSQLScript[ Get Script ] Error: " + "Script not found [" + scriptName + "]" )
		end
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
		
		querySrcipt = Str.FormatList( querySrcipt, valueListStr )
		return querySrcipt
	end
end
