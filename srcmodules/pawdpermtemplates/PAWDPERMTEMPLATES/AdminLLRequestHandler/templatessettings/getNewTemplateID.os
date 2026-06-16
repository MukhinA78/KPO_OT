package PAWDPERMTEMPLATES::AdminLLRequestHandler::templatessettings

public object getNewTemplateID inherits PAWDPERMTEMPLATES::AdminLLRequestHandler::AdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		String		sqlStr =  "SET LOCK_TIMEOUT 180000 SET TRANSACTION ISOLATION LEVEL SERIALIZABLE BEGIN TRANSACTION "
					sqlStr += "update PAWDPermTemplatesIDS "
					sqlStr += "set ID = "
					sqlStr += "(select case "
  					sqlStr += "when max(ID) IS NULL then 1 "
  					sqlStr += "else max(ID) + 1 "
					sqlStr += "end "
					sqlStr += "as ID "
					sqlStr += "FROM PAWDPermTemplatesIDS "
					sqlStr += ") "
					sqlStr += "select * from PAWDPermTemplatesIDS "
					sqlStr += "COMMIT TRANSACTION "
					
		Assoc		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		String 		resultStr = $SSCOMMON.Utils.toJSON( ret )
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
