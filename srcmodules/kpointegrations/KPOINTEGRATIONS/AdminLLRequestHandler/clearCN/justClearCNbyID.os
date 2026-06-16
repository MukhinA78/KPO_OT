package KPOINTEGRATIONS::AdminLLRequestHandler::clearCN

public object justClearCNbyID inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = TRUE
	
	override	List	fPrototype = { \
							{ 'data_id', IntegerType, 'Data id', false }
						}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		string sqlStr = ""
		sqlStr = "delete from CN_Attributes where SequenceId = ( select top 1 Id from CN_Sequences where DataId=%1 )"
		sqlStr = str.format( sqlStr, r.data_id )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		sqlStr = "delete from CN_Sequences where DataId=%1"
		sqlStr = str.format( sqlStr, r.data_id )
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) )
	end
end
