package PAWDATTRIBUTES::LLRequestHandlers

public object getSAPCalcValues inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession();
		Assoc		ret = Assoc{"ok":true, "errMsg":""}
		Assoc		SAPData
		
		if( r.SAPSystemID )
			
			if( r.RFCName )	
				
				if( r.RFCInputParam )
				
					if( r.PassingData )
					
						SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams(
									prgCtx,
									r.SAPSystemID,
									"",
									r.RFCName,
									Assoc{r.RFCInputParam: Assoc{ "name": r.RFCInputParam,
																  "value": r.PassingData },
																  "I_USER": Assoc{ "name": "I_USER", "value": "OTEXT" } }
									//r.RFCOutputParam 
								  )
								
						if( SAPData.ok )
							
							ret = Assoc{"ok":true, "SAPreturn":Web.ToJSON( SAPData.SAPreturn ),"errMsg":"" }
						else
							ret = Assoc{"ok":false, "errMsg": SAPData.errMsg }
						end
					else
						ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.PassingNotAssignedXLATEMsg]}
					end
				else
					ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.RFCInputParamNotAssignedXLATEMsg]}
				end
			else
				ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.RFCNameNotAssignedXLATEMsg]}
			end
		else
			ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.SAPSystemIDIsNotAssignedXLATEMsg]}
		end 
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end