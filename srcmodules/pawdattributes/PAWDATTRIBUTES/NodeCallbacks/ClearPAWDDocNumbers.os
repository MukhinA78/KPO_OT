package PAWDATTRIBUTES::NodeCallbacks

public object ClearPAWDDocNumbers inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144, 136}
	
	override function Assoc CBDeleteInfo( \
			DAPINODE	node, \
			Dynamic		deleteInfo, \
			Dynamic		context = UNDEFINED )
			
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError, ct, cRet, clssif
		Boolean		ok = true, go = false
		Object prgCtx = $cmbase.Utils.GetAdminPrgCtx()
		Object dapiCtx = prgCtx.DSession()
		
		//-----------Is this post-award object---------------------------------------------------------
		cRet = CAPI.IniGet( dapiCtx.fprgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
		
		if IsNotError( cRet ) && IsDefined( cRet )
			
			if IsFeature( cRet, 'classMain' ) && IsDefined( cRet.classMain )
				
				clssif = $Doctemplates.Util.GetClassifications( dapiCtx.fprgCtx, node, true )
				
				if( clssif.ok )
					
					for ct in clssif.data
						
						if( ct.pID == cRet.classMain )
							
							go = true
						end
					end
				end
			end
		end
		
		if ( go == false )
			
			rtnVal.ok = true
			return rtnVal
		end
		
		//---------------------------------------------------------------------------------------------
		
		String sqlDelete = "delete from [PAWDDocNumbers] where [NodeID]=" + Str.String( node.pID )
		$SSCommon.Utils.execSQL( prgCtx, this, sqlDelete )
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		
		return rtnVal
	end
end
