package KPOPOSTPREAWARD::AdminLLRequestHandler

public object AdminLLRequestHandler inherits WEBADMIN::AdminLLRequestHandler
	override	String	fFuncPrefix = 'postpreaward'
	override	Boolean fEnabled	= true
	
	function assoc ok( Dynamic ctxOut, dynamic data = undefined )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true, "data" : data, "errMsg": "" } ) )
	end
	
	function assoc err( Dynamic ctxOut, string message )
		
		string prefix = str.format( "Performer: %1(%2), requet[%3] :: ", 
			.fPrgCtx.fUSession.fUserName, .fPrgCtx.fUSession.fUserId,
			this.fFuncPrefix + "." + this.OSParent.OSName )
			
		if( $KPOPOSTPREAWARD.fLoging )
			$KPOPOSTPREAWARD.log( prefix + message )
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": message } ) )
	end
end
