package PAWDATTRIBUTES::NodeCallbacks

public object autoDocNumbering inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 
	
	override 	Boolean fEnabled = true
	override	List fApplTypes = {144, 136}
	
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		Assoc		rtnVal, ret, clssif
		String		errMsg
		Dynamic		apiError, cRet, cl
		Boolean		ok = TRUE
		
		if dapiCtx.fSession.Login.UserID == 34901641//Test1
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		//-----------Is this post-award object---------------------------------------------------------
		cRet = CAPI.IniGet( dapiCtx.fprgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
		
		if IsNotError( cRet ) && IsDefined( cRet )
			
			if IsFeature( cRet, 'classMain' ) && IsDefined( cRet.classMain )
				
				clssif = $Doctemplates.Util.GetClassifications( dapiCtx.fprgCtx, node, true )
				
				if ( clssif.ok )
					
					for cl in clssif.data
					
						if ( cl.pID == cRet.classMain )
						
							ret = $PAWDATTRIBUTES.CallBacksUtils.autoGenRegNum( dapiCtx, node, createInfo, context )
							ok = ret.ok
							errMsg = ret.errMsg
						end
					end
				end
			end
		end
		
		//---------------------------------------------------------------------------------------------
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		
		return rtnVal
	end
end
