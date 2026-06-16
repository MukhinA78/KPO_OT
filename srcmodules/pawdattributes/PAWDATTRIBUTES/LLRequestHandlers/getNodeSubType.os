package PAWDATTRIBUTES::LLRequestHandlers

public object getNodeSubType inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { { 'id', 2, 'node ID', FALSE } }
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		object		prgCtx		=	$sscommon.Utils.GetAdminPrgCtx()
		string		sqlStr = "select [SubType] from [DTree] where [DataID]=%1"
		sqlStr = str.format( sqlStr, r.id )
		assoc	ret = assoc{ "ok" : false, "errMsg": str.format( "Can't get subtype by node ID = %1", r.id ) },
				res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStr)
		if( res.ok && length( res.data ) > 0 )
			ret = assoc{ "ok" : true, "value" : res.data[ 1 ].SubType }
		end
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		return undefined
	end
end