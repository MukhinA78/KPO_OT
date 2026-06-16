package KPOPOSTPREAWARD::AdminLLRequestHandler::Settings

public object testCallSAP  inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		Dynamic		settings	=	$KPOPOSTPREAWARD.Utils.getSAPSettings( prgCtx )
		if IsUndefined(settings)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( assoc{"ok": false, "errMsg": "Err: Can't read settings"} ) )
		end
		
		assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams(
									prgCtx, 
									settings.SAPSystem,
									"", 
									settings.SAPFM,
									assoc{	settings.InputParamName: assoc{
										"name" : settings.InputParamName,
										"value":r.ContractNumber } },
									undefined,
									{	assoc{"value":settings.OutputParamName},
										assoc{"value":settings.OutputParamName2}, assoc{"value":"EV_VENDOR_STATUS"} }
									)
		if( !SAPData.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( SAPData ) )
		end
		
		Record rec
		if( !isFeature( SAPData, 'SAPreturn') || !SAPData.SAPreturn )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( assoc{"ok":false, "errMsg":"Nothing returned."} ) )
		end
		for rec in SAPData.SAPreturn.( settings.OutputParamName ) 
			echo (Str.TAB, Str.Catenate(RecArray.GetRecord(rec), Str.TAB))
		end
		
		if( !SAPData.ok )
			return .err( ctxOut, SAPData.errMsg )
		end
		
		return .ok( ctxOut, SAPData.SAPreturn )
	end
end
