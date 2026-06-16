package KPOMARKETING::AdminLLRequestHandler::DB

public Object basedbs inherits KPOMARKETING::AdminLLRequestHandler::KPOMarketingAdminRequestHandler
	
		function String SubstScriptParams(String scriptFileName, List valueListStr)
		
			String querySrcipt = .GetScriptFromFile(scriptFileName)
			if( !isDefined (querySrcipt) || querySrcipt == '')
				return querySrcipt
			end
			
			String res = querySrcipt
			Integer i
			String findPat
			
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
			String res = ''
			File	fr
			fr = File.Open( fileName, File.ReadMode )
			Dynamic s
			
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
end
