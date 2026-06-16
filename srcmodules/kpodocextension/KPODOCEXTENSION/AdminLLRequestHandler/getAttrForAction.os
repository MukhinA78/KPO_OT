package KPODOCEXTENSION::AdminLLRequestHandler

public object getAttrForAction inherits KPODOCEXTENSION::AdminLLRequestHandler::AdminLLRequestHandler
	
	override boolean fEnabled = true
	
	public assoc fResponse
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
	
		String 		query
		Dynamic		dbres
		
		
		if isDefined(r.action)
			query = Str.Format("select a.displayname, a.bdname, %1 from  Attr_Mapping a where a.%2 is not null order by %3", r.action, r.action, r.action )
			dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
			if Length(dbres)>0
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(dbres) );
			end
		end
	
	return undefined
		
	end
	
end
