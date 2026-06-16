package KPOBRAVAEXTENSION::AdminRequestHandlers::Settings::db
public object dropdbs inherits KPOBRAVAEXTENSION::AdminRequestHandlers::AdminRequestHandler

	override	Boolean	fEnabled = true
	override script Execute
		
		function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
			//
			assoc		res = dropDBSchema_SQL( prgCtx )
			if( res.ok )
				return .ok( ctxOut )
			end
			return .err( ctxOut, "RH::dropdbs[ dropDBSchema_SQL ] Error: " + res.errMsg )
		end
		
		function Assoc dropDBSchema_SQL(Object	prgCtx)
			
			dynamic res
			String	path = $Kernel.ModuleSubsystem.GetItem( "KPODOCEXTENSION" ).PathPrefix() + \
				'dbschema' + File.Separator() + \
				'sql' + File.Separator() + \
				'KpoBravaExtension' + File.Separator()
			String	schemaName = prgCtx.fDbConnect.fDbInfo.username,
					querySrcipt = SubstScriptParams(path + 'dropAll.sql', {schemaName})
			if(isDefined (querySrcipt) && querySrcipt <> '') 
				//Adding script schema
				res = $SSCommon.Utils.execSQL( prgCtx, this, querySrcipt, true )
				if ( !res.ok )
					return ._err( "RH::installdbs->dropDBSchema_SQL[ execSQL ] Error: "  + Error.ErrorToString( res ) + " Script: ( " + querySrcipt + " )" )
				end
			end
			return ._ok()
		end
		
		function String SubstScriptParams(String scriptFileName, List valueListStr)
		
			//String querySrcipt = Str.FileToString( scriptFileName )
			String querySrcipt = GetScriptFromFile(scriptFileName)
			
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
	endscript
end
