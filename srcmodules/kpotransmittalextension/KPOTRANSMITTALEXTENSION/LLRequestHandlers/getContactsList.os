package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public Object getContactsList inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		ret
		
		String		sqlStr
			sqlStr =  " select top 20 * from ( "
			sqlStr += " select rmc.dataid recipID,  +ISNULL(rc.lastname,'') + ' ' + ISNULL(rc.firstname,'') + ' (' +ISNULL(rc.organization,'')  + ', e-mail:' + ISNULL(rc.email,'') + ')'  recipName " 
			sqlStr += " from recip_contacts rc inner join recip_matrix_contacts rmc on rc.dataid = rmc.contactid "
			sqlStr += " left join KUAF k ON k.ID = rc.lluserid and k.Deleted != 1 "
			sqlStr += " ) q WHERE upper(recipName) like upper('%" + r.query + "%')"
		
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr );
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) );
	end

end
