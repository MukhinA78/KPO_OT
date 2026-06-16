package PAWDATTRIBUTES::LLRequestHandlers

public object getUserByID inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	override	List	fPrototype = { 
		{ 'userID', IntegerType, 'userID', FALSE } \
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession();
		Assoc		ret = Assoc{"ok":false, "errMsg":"user undefined", "data":undefined}
		Dynamic		data
		
		if( r.userID )
			data = UAPI.GetUserByID( prgCtx.USession().fSession, r.userID )
			if( length( data ) > 0 )
				data = data[1]
				ret = Assoc{"ok":true, "errMsg":"", "data":data}
			end
		else
			ret = Assoc{"ok":false, "errMsg":"Missing parameter userID"}
		end 
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
	end
end