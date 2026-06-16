package SSCOMMON::Logger

public Object updateLogSettingsFromIni inherits SSCOMMON::SSCommonLLRequestHandler
	override	Boolean	fEnabled = TRUE
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
			
		String 		result = $SSCOMMON.Utils.toJSON( $sscommon.LoggerSubsystem.updateLogSettingsFromIni() )
		$SSCOMMON.Utils.sendJSON( ctxOut, this, result )
		return	undefined
	end
end
