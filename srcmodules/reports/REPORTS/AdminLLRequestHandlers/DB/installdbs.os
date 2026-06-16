package REPORTS::AdminLLRequestHandlers::DB

public Object installdbs inherits REPORTS::AdminLLRequestHandlers::DB::basedbs
	
	override	Boolean	fEnabled = true
	
	override script Execute
		function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
			Assoc		result = InstallDBSchema_SQL( prgCtx )
			$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( result ) )
			return Undefined
		end
		
		function Assoc InstallDBSchema_SQL(Object	prgCtx)
			
			Assoc result = Assoc.CreateAssoc()
			Dynamic res
			String path = $Kernel.ModuleSubsystem.GetItem('REPORTS').PathPrefix() + 'dbscripts' + File.Separator()
			
			String schemaName = prgCtx.fDbConnect.fDbInfo.username
			String querySrcipt = .SubstScriptParams(path + 'install_reports.sql', {schemaName})
			
			if( isDefined (querySrcipt) && querySrcipt <> '' )
				//Adding script schema
				res = $SSCommon.Utils.execSQL( prgCtx, this, querySrcipt, true )
				if ( !res.ok )
					
					result.OK = FALSE
					result.errMsg = 'Problem in creating reports tables. ' + res.errMsg
					return result
				end
			end
			
			result.ok = true
			result.errMsg = ''
			return result
		end
				
	endscript
end