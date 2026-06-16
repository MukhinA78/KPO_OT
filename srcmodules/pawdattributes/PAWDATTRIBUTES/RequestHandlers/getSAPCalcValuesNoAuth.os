package PAWDATTRIBUTES::RequestHandlers

public object getSAPCalcValuesNoAuth inherits WEBDSP::RequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fFuncPrefix = 'reports'
	override	List	fPrototype = { 
		{ 'RFCOutputData', StringType, 'RFCOutputData', FALSE }, \
		{ 'PassingData', StringType, 'PassingData', FALSE }
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Assoc		ret = Assoc{"ok":true, "errMsg":""}
		Assoc 		SAPData
		Boolean		ok = TRUE
		
		Dynamic 	pName, prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		String		SAPSystemID
		String		RFCName
		//String		SAPSystemID = 'KPO'
		//String		RFCName = 'ZF_MM122_GET_EBELN_DATA'
		List		RFCOutputData = Str.Elements( request.RFCOutputData, '|' )
		Assoc		retData
		Assoc		cRet
		
		cRet = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDSAPFUNCSETTINGS' )
		if IsNotError( cRet ) && IsDefined( cRet )
			if IsFeature( cRet, 'SAPSystemID' ) && IsDefined( cRet.SAPSystemID )
				SAPSystemID = cRet.SAPSystemID
			else
				ok = FALSE
			end
			if IsFeature( cRet, 'RFCName' ) && IsDefined( cRet.RFCName )
				RFCName = cRet.RFCName
			else
				ok = FALSE
			end
		else
			ok = FALSE
		end
		
		if (ok)
			Dynamic iop
			List oP
			for iop in RFCOutputData
				op = List.SetAdd( op, Assoc{ "value": iop } )
			end
			SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams(
				prgCtx, 
				SAPSystemID, 
				"", 
				RFCName, 
				Assoc{
					"I_EBELN"	: Assoc{ "name": "I_EBELN", "value": request.PassingData }, 
					"I_USER"	: Assoc{ "name": "I_USER", "value": "OTEXT" }
				},
				undefined,
				op )
			
			if( SAPData.ok )
			
				for pName in RFCOutputData
				
					if IsFeature( SAPData.SAPreturn, pName )
					
						retData.( pName ) = SAPData.SAPreturn.( pName )
					end
				end
				
				ret = Assoc{"ok":true, "SAPreturn": retData, "errMsg":"" }
			else
			
				ret = Assoc{"ok":false, "errMsg": SAPData.errMsg }
			end
		else
			ret = Assoc{"ok":false, "errMsg": 'Can not get sap calculating function settings' }
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
