package PAWDATTRIBUTES::LLRequestHandlers

public object testSAPRFCFunc1 inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		SAPData = $SSCommon.Utils.CallSAPRFCMultiParams( 
						prgCtx, r.SAPSystemID, 
						"", r.RFCFuncName, 
						Assoc{r.RFCInputParam: Assoc{ "name": r.RFCInputParam, "value": r.RFCInputParamValue }, "I_USER": Assoc{ "name": "I_USER", "value": "OTEXT" }}, ( IsFeature( r, 'RFCOutputParam') && r.RFCOutputParam )? r.RFCOutputParam : Undefined )
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( SAPData ) )
		return undefined
	end
end