package DIGITALCATALOG::AdminRequestHandlers

public object AdminRequestHandler inherits WEBADMIN::AdminLLRequestHandler
	override boolean fEnabled = true
	override	String	fFuncPrefix = 'ddcatalog'
	
	function assoc ok( Dynamic ctxOut, dynamic data = undefined )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true, "data" : data, "errMsg": "" } ) )
	end
	
	function assoc err( Dynamic ctxOut, string message )
		string prefix = str.format( "Performer: %1(%2), Request[%3], Error: ",
			.fPrgCtx.fUSession.fUserName, .fPrgCtx.fUSession.fUserId,
			this.fFuncPrefix + "." + this.OSParent.OSName )
			
		if( $DIGITALCATALOG.fLoging )
			$DIGITALCATALOG.log( prefix + message )
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": message } ) )
	end
	
	function assoc _ok( dynamic data = undefined )
		
		return $DIGITALCATALOG.ok( data )
	end
	
	function Assoc _err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		return $DIGITALCATALOG.err( errMsg, args )
	end
	
	function void _log( Dynamic errMsg, string fileName = $DIGITALCATALOG.fLogFileName )
		
		$DIGITALCATALOG.log( errMsg, fileName )
	end
end
