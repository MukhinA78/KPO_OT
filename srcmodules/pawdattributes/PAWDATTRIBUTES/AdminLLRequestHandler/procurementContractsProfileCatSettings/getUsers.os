package PAWDATTRIBUTES::AdminLLRequestHandler::procurementContractsProfileCatSettings

public object getUsers inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession();
		Assoc		ret
		
		String		sqlStr =  " select top 20 * from ( "
					sqlStr += " select ID userID, '""' +ISNULL(LastName,'') + ' ' + ISNULL(FirstName,'') + ' (' +ISNULL(Name,'') + ')""'  userName from KUAF where Type = 0 and Deleted = 0 "
					sqlStr += " ) q WHERE upper(userName) like upper('%" + r.query + "%')"
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
