package KPOPOSTPREAWARD::AdminLLRequestHandler::DB

public object installdbs inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
 
	override script Execute
		
		function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			Object		prgCtx	 = .PrgSession()
			Assoc		res = InstallDBSchema_SQL( prgCtx )
			if( res.ok )
				return .ok( ctxOut )
			end
			return .err( ctxOut, res.errMsg )
		end
		
		function Assoc InstallDBSchema_SQL(Object	prgCtx)
			
			Assoc result = Assoc.CreateAssoc()
			Dynamic res
			String path = $Kernel.ModuleSubsystem.GetItem('KPOPOSTPREAWARD').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()				
			String schemaName = prgCtx.fDbConnect.fDbInfo.username
			String querySrcipt = SubstScriptParams(path + 'installAll.sql', {schemaName})
			if(isDefined (querySrcipt) && querySrcipt <> '')
				//Adding script schema
				res = CAPI.Exec(prgCtx.fDbConnect.fConnection, querySrcipt)
				if isError(res)
					result.ok = false
					result.errMsg = 'Problem in creating tables. ' + Error.ErrorToString( res )
					return result
				end
			end
		
			result.ok = true
			result.errMsg = ''
			return result
		end
		
		function String SubstScriptParams(String scriptFileName, List valueListStr)
		
			String querySrcipt = GetScriptFromFile(scriptFileName)
			if( !isDefined (querySrcipt) || querySrcipt == '')
				return querySrcipt
			end
			String findPat, res = querySrcipt
			Integer i
			
			for( i = 1; i <= Length(valueListStr); i += 1 )
				if ( i < 10 )
					findPat = '%0' + Str.ValueToString(i)
				else
					findPat = '%' + Str.ValueToString(i)
				end
				res = Str.ReplaceAll(res, findPat, valueListStr[i])
			end
			return res
		end
		
		function String GetScriptFromFile(String fileName)
			String res = '', s = ''
			File	fr
			fr = File.Open( fileName, File.ReadMode )
			if ( !IsError( fr ) )
				for ( s = File.Read( fr ); \
					s != File.E_Eof; \
					s = File.Read( fr ) )
					res += s + ' '
				end
				File.Close( fr )
			end
			return res
		end
	endscript
end
