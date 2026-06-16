package warehousedocs::LLRequestHandlers::ReportMRR

public Object getTasks inherits warehousedocs::LLRequestHandlers::LLRequestHandler

override	Boolean	fEnabled = true



	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		res
		
		/*String		query
		dynamic 	dbr
		Assoc 		settings = $Warehousedocs.SettingsUtils.getMRRSettings( prgCtx )
		
		query = Str.Format(" select distinct(upper(wm.MapTask_Title)) as taskNames " + \
							" from WMap map " + \
							" inner JOIN WMapTask wm ON wm.MapTask_MapID = map.Map_MapID " + \
							" where wm.MapTask_SubType = 101 " + \
							" and map.Map_MapObjID = %1 ", settings.MRRMapID )
										
		dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
		if (dbr)&& Length(dbr)>0
			res.ok = true
			res.values = dbr
		else
			res.ok = false
			res.errMsg = "Error geting project names"
		end*/
			
		res = $Warehousedocs.Utils.getTasksArray(prgCtx)
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.toJSON( res ) )
	end
	
	
end