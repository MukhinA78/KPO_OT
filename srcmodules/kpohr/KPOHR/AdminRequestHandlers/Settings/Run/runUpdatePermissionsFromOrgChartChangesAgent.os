package KPOHR::AdminRequestHandlers::Settings::Run

public object runUpdatePermissionsFromOrgChartChangesAgent inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	=	.PrgSession()
		Assoc		ret
		
		String logFile = KPOHR::Agent::UpdatePermissionsFromOrgChartChanges.fLogFile
		
		$SSCOMMON.Utils.AgentLog("*** Manual start ***", logFile)
		ret = $KPOHR.Utils.runUpdatePermissionsFromOrgChartChangesAgent( prgCtx );
		if( !ret.ok )
			$SSCOMMON.Utils.AgentLog(str.format( "Error: %1", ret.errMsg ), logFile)
		end
		String	resultStr = $SSCOMMON.Utils.toJSON( ret );
		$SSCOMMON.Utils.AgentLog("*** Manual finished ***", logFile)
		$SSCOMMON.Utils.AgentLog(" ", logFile)
		
		return	$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr );
	end
end
