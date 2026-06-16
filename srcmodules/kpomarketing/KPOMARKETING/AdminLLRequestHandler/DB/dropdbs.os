package KPOMARKETING::AdminLLRequestHandler::DB

public Object dropdbs inherits KPOMARKETING::AdminLLRequestHandler::DB::basedbs
	
	override	Boolean	fEnabled = true
	override script Execute
		function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
									
			Assoc		result = dropDBSchema_SQL( prgCtx )
			$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( result ) )
			return Undefined
		end
		
		function Assoc dropDBSchema_SQL(Object	prgCtx)
			
			Assoc result = Assoc.CreateAssoc()
			Dynamic res
			String	path = $Kernel.ModuleSubsystem.GetItem('KPOMARKETING').PathPrefix() + 'dbscripts' + File.Separator()
			String	schemaName = prgCtx.fDbConnect.fDbInfo.username,
					querySrcipt = .SubstScriptParams(path + 'drop_kpo_marketing.sql', {schemaName})
			if(isDefined (querySrcipt) && querySrcipt <> '')
				//Adding script schema
				res = $SSCommon.Utils.execSQL( prgCtx, this, querySrcipt, true )
				if ( !res.ok )
					result.OK = FALSE
					result.errMsg = 'Problem in dropping KPO Marketing tables. ' + Error.ErrorToString( res )
					return result
				end
			end
			
			result.ok = TRUE
			result.errMsg = ''
			
			return result
		end
				
	endscript
end