package KPOINTEGRATIONS::AdminLLRequestHandler::PSR

public object SavePsrSettings inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean		fEnabled = true

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		String		resultStr
		Dynamic		dataForSave	= Web.FromJSON( r.data )
		Assoc		result = Assoc{"ok": true, "errMsg":""}
		
		string sqlStr = "delete from [KPO_PSR_Settings]"
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !res.ok )
			return res
		end				
		
		if(	dataForSave )
			if( length(dataForSave) > 0 )
				integer i = 1
				dynamic rec				
				recArray records = RecArray.Create({ "CategoryID", "PRAttrID", "AttrIDList" })
				for( i = 1; i <= length( dataForSave ); i +=1 )
					rec = dataForSave[i]
					RecArray.AddRecord( records,  {
						rec.category,
						rec.prAttrId,
						rec.attrList } )
				end
								
				sqlStr = 	"insert into [KPO_PSR_Settings]( [CategoryID], [PRAttrID], [AttrIDList] ) " + \
							"values ( :A1, :A2, :A3 )"
				res = $SSCOMMON.Utils.execSQLN( prgCtx, this, sqlStr, records, true )
				if( !res.ok )
					if( res.errMsg == '' )
						res.errMsg = Error.ErrorToString( res.data )
					end
					return res
				end
			end
						
			result = Assoc{ 'ok':true, 'errMsg' : '' }
		end
		
		resultStr = $SSCOMMON.Utils.toJSON( result )		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
	
end
