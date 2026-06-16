package PAWDATTRIBUTES::LLRequestHandlers

public object getDataForAttrUserOfGroup inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {		
		{ 'query', StringType, 'query', true },
		{ 'group', IntegerType, 'group', true }
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession();
		Assoc		ret = Assoc{"ok":true, "data": Undefined, "errMsg":""}
		
		String		sqlStr
		
		if( r.group  )
			sqlStr = "with groups as (" +\
					 "	select kf.ID from KUAF kf where kf.ID = :A1 " +\
					 "  UNION ALL " +\
					 "  select kc.ChildID from KUAFChildren kc " +\
					 "    join KUAF kf on kf.ID = kc.ChildID and kf.Type = 1 " +\
					 "    join groups gr on gr.ID = kc.ID " +\
					 "), Data(id,text) as (" + \
  					 " select distinct kf.ID as id, ' ' + IsNull(kf.LastName,'') + ' ' + IsNull(kf.FirstName,'') + ' (' + IsNull(kf.Name,'') + ')' as text from KUAF kf " +\
					 "   join KUAFChildren kc on kf.ID = kc.ChildID " + \
					 "  where kf.Type = 0 " + \
					 "    and kc.ID in (select ID from groups)) " + \
					 "select TOP 50 * from Data "
			
			if isDefined(r.query) && Length(r.query) > 0
					 sqlStr += " where UPPER(text) like '%"+Str.Upper( r.query )+"%'"
			end
			
			sqlStr += " order by text asc"
			ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false, {r.group} )
			
		end
		
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		return undefined
	end
end
