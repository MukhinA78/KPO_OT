package PAWDATTRIBUTES::LLRequestHandlers

public object getObjectsForUpdatePRRights inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	List	fPrototype = { 
		{ 'objID', IntegerType, 'objID', FALSE }
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		 
		Object		prgCtx	 = .PrgSession();
		Assoc		ret = Assoc{ "ok":true, "errMsg":""}
		String		sqlStr = "DECLARE @oID int;  SET @oID = ( select [OwnerID] from [DTree] where [DataID]= " + Str.String( r.objID ) + "); select DataID from [DTree] where [OwnerID] = @oID"
		ret = 		$SSCommon.Utils.execSQL( prgCtx, this, sqlStr ); 
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end