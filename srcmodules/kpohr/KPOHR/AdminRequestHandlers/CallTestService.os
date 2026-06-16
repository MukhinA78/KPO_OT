package KPOHR::AdminRequestHandlers

public object CallTestService inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List	fPrototype = { \
		{ 'url', StringType, 'url', FALSE }, \
		{ 'login', StringType, 'login', FALSE }, \
		{ 'password', StringType, 'password', FALSE } \
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Assoc		ret = $KPOHR.Utils.HttpsRequest( "", r.url, r.login, r.password )
		if( ret.ok && Length( ret.data ) > 1200 )
			//ret.data = ret.data[1:1200]
		end
		
		String 		resultStr = Web.ToJSON( ret )
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
