package PMEDOCSNOTIFICATIONS::AdminRequestHandlers::db

public object installdbs inherits PMEDOCSNOTIFICATIONS::#'PMEDocsNotifications ADminRequestHandlers'#
	override script Execute
				
		function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
			Assoc		result = InstallDBSchema_SQL( prgCtx )
			String 		resultStr = $SSCOMMON.Utils.toJSON( result )
			return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
		end
				
		function Assoc InstallDBSchema_SQL(Object	prgCtx)
		
			Assoc result = Assoc.CreateAssoc()
			Dynamic res
			String path = $Kernel.ModuleSubsystem.GetItem('pmedocsnotifications').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()				
			String schemaName = prgCtx.fDbConnect.fDbInfo.username				 
			String querySrcipt = SubstScriptParams(path + 'install_pmedocsnotifications.sql', {schemaName})				
			if(isDefined (querySrcipt) && querySrcipt <> '')						
				//Adding script schema
				res = CAPI.Exec(prgCtx.fDbConnect.fConnection, querySrcipt)					
				if isError(res)							
					result.ok = false
					result.errMsg = 'Problem in creating schema tables. ' + Error.ErrorToString( res )
					return result
				end													
			end			
		
			result.ok = true
			result.errMsg = ''
			return result
		end
		
		function String SubstScriptParams(String scriptFileName, List valueListStr)
		
			String querySrcipt = GetScriptFromFile(scriptFileName);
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
			String res = '', s = '';
			File	fr;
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
