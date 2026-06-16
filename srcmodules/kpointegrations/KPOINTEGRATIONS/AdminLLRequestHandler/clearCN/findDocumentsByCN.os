package KPOINTEGRATIONS::AdminLLRequestHandler::clearCN

public object findDocumentsByCN inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = true
	override	List	fPrototype = { \
							{ 'cnumber', StringType, 'Complite number', false }
						}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		string sqlStr = str.format( "select top 1 * from CN_Sequences where [CompleteNumber] = N'%1'", r.cnumber )
		Assoc  res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) )
	end
end
