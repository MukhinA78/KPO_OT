package SSCOMMON::Testing

public object testToLog inherits SSCOMMON::SSCommonAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	/*
	* This is the method subclasses implement to provide their functionality.
	*
	* @param {Dynamic} ctxIn
	* @param {Dynamic} ctxOut
	* @param {Record} request
	*
	* @return {Dynamic} Undefined
	*/
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		//Object		prgCtx	= .PrgSession()
		//Dynamic		fDBConnection = prgCtx.fDbConnect.fConnection
		
		//String dddd = $SSCommon.Utils.formatErrorMessge( this, "message 1 error")
		
		return Undefined
	end
end
