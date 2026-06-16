package KPOEDPM::AdminRequestHandlers

public Object KPOEDPMAdminRequestHandler inherits WEBADMIN::AdminLLRequestHandler

	override	String	fFuncPrefix = 'kpoedpm'
	override	Boolean	fEnabled = true
	
	function assoc ok( Dynamic ctxOut, dynamic data = undefined )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true, "data" : data, "errMsg": "" } ) )
	end
	
	function assoc err( Dynamic ctxOut, string message )
		string prefix = str.format( "Performer: %1(%2), Request[%3], Error: ",
			.fPrgCtx.fUSession.fUserName, .fPrgCtx.fUSession.fUserId,
			this.fFuncPrefix + "." + this.OSParent.OSName )
			
		if( $KPOEDPM.fLoging )
			$KPOEDPM.log( prefix + message )
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": message } ) )
	end
	
	function assoc _ok( dynamic data = undefined )
		
		return $KPOEDPM.ok( data )
	end
	
	function Assoc _err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		return $KPOEDPM.err( errMsg, args )
	end
	
	function void _log( Dynamic errMsg, string fileName = $KPOEDPM.fLogFileName )
		
		$KPOEDPM.log( errMsg, fileName )
	end
end
