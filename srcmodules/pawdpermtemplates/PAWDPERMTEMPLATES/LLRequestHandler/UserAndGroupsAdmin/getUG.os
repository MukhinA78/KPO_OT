package PAWDPERMTEMPLATES::LLRequestHandler::UserAndGroupsAdmin

public object getUG inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	
	override	List	fPrototype = { 
		{ 'type', IntegerType, 'type', false }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		Object		prgCtx	= $SSCommon.Utils.getAdminPrgCtx()
		Assoc		ret
		
		String		sqlStr
		if( r.type == 0 ) 
			sqlStr =  " select top 20 * from ( "
			sqlStr += " select ID userID, ISNULL(LastName,'') + ' ' + ISNULL(FirstName,'') + ' (' +ISNULL(Name,'') + ')' oName from KUAF where Type = 0 and Deleted = 0 "
			sqlStr += " ) q WHERE upper(oName) like upper('%" + r.query + "%')"
		elseif( r.type == 1 )
			sqlStr =  " select top 20 * from ( "
			sqlStr += " select ID groupID, Name oName from KUAF where Type = 1 and Deleted = 0 "
			sqlStr += " ) q WHERE upper(q.oName) like upper('%" + r.query + "%')" 
		end
		
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( ret.ok )
			if( r.type == 0)
				
				RecArray resArray = RecArray.Create({"userID", "oName"})
				RecArray.AddRecord(resArray, {Undefined, "..."})
				record rec
				integer i = 1
				for rec in ret.data
					
					RecArray.InsertRecordAt(resArray, rec, i+1)
					i+=1
				end
				
				return .ok( ctxOut, resArray )
			else
				return .ok( ctxOut, ret.data )
			end
		else
			return .err( ctxOut, ret.errMsg )
		end
	end
end
