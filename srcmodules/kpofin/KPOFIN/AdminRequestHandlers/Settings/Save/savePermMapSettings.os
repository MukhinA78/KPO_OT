package KPOFIN::AdminRequestHandlers::Settings::Save

public object savePermMapSettings inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean		fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		String		resultStr
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		Assoc		result = Assoc{"ok": true, "errMsg":""}
		if(	dataForSave )
			if( length(dataForSave.map) > 0 )
				list map = dataForSave.map
				integer i = 1
				dynamic rec
				recArray records = RecArray.Create({ "status", "logicalParent", "sourceType", "source", "sourceName", "see", "seeContent", "edit", "add", "fullAccess"})
				for( i = 1; i <= length( map ); i +=1 )
					rec = map[i]
					RecArray.AddRecord( records,  {
						rec.status,
						rec.logicalParent,
						rec.sourceType,
						rec.source,
						rec.sourceName,
						(rec.see)?1:0,
						(rec.seeContent)?1:0,
						(rec.edit)?1:0, 
						(rec.add)?1:0, 
						(rec.fullAccess)?1:0 } )
				end
				string sqlStr = "delete from [KPO_FIN_Invoice_Permissions_Map]"
				assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
				if( !res.ok )
					return res
				end
				sqlStr = "insert into [KPO_FIN_Invoice_Permissions_Map] ( " + \
					"[status], [logicalParent], [sourceType], [source], [sourceName], [see], [seeContent], [edit], [add], [fullAccess] ) " + \
					"values ( :A1, :A2, :A3, :A4, :A5, :A6, :A7, :A8, :A9, :A10 )"
				res = $SSCOMMON.Utils.execSQLN( prgCtx, this, sqlStr, records, true )
				if( !res.ok )
					if( res.errMsg == '' )
						res.errMsg = Error.ErrorToString( res.data )
					end
					return res
				end
			end
			Assoc.Delete( dataForSave, 'map' )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpofin', 'InvoicesPermMap', Web.FromJSON( r.data ) )
			
			result = Assoc{ 'ok':true, 'errMsg' : '' }
		else
			result = Assoc{ 'ok' : false, 'errMsg' : 'Incorrect data saving.' }
		end
		resultStr = $SSCOMMON.Utils.toJSON( result )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
