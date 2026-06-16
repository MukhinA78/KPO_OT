package PAWDATTRIBUTES::NodeCallbacks

public object UpdateXRef inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 

	override 	Boolean fEnabled = true;
	override	List fApplTypes = {848, 0, 144, 136};
	
	override function Assoc CBRename( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Dynamic		newName, \
		Dynamic		context )
		
		Assoc		rtnVal, exeRes, checkVal, newValue
		String		errMsg, sqlStr
		Dynamic		apiError, item
		Boolean		ok = true
		
		// get all XRef
		sqlStr = "SELECT XDataID FROM RM_DocXRef WHERE DataID = :A1"
		exeRes = $SSCommon.Utils.execSQL( dapiCtx.fPrgCtx, this, sqlStr, FALSE, {node.pID} )
		if( exeRes.ok && Length( exeRes.data ) > 0 )
			for item in exeRes.data
				newValue = PAWDATTRIBUTES::Utils::Utils.XRefsForFacetAndColumn( dapiCtx.fPrgCtx, item.XDataID)
				
				if newValue.ok && ok
					checkVal = $LLIAPI.ColumnUtil.SetColumnValueList( dapiCtx.fPrgCtx, "sys_XReference", item.XDataID, { newValue.allXRefStr } )
					
					if ( checkVal.ok == FALSE )
						
						ok = FALSE
						errMsg = checkVal.errMsg
						apiError = checkVal.apiError
					end
				end
			end
		end
		
		if IsUndefined( rtnVal.OK )	
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		
		return rtnVal
	end
	
	override function Assoc CBDeletePre( \
		DAPINODE 	node, \
		Dynamic		deleteInfo = undefined, \
		Dynamic		context = undefined )
		
		Assoc		rtnVal, exeRes, checkVal, newValue
		String		errMsg, sqlStr
		Dynamic		apiError, item
		
		Integer		status = DAPI.OK
		Boolean		ok = true, reallyDelete = true
		
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		// get all XRef
		sqlStr = "SELECT XDataID FROM RM_DocXRef WHERE DataID = :A1"
		exeRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, FALSE, {node.pID} )
		if( exeRes.ok && Length( exeRes.data ) > 0 )
			for item in exeRes.data
				newValue = PAWDATTRIBUTES::Utils::Utils.XRefsForFacetAndColumn( prgCtx, item.XDataID, node.pID )
				
				if newValue.ok && ok
					checkVal = $LLIAPI.ColumnUtil.SetColumnValueList( prgCtx, "sys_XReference", item.XDataID, { newValue.allXRefStr } )
					
					if ( checkVal.ok == FALSE )
						
						ok = FALSE
						errMsg = checkVal.errMsg
						apiError = checkVal.apiError
						
					end
				end
			end
		end
		
		if IsUndefined( rtnVal.OK )	
			rtnVal.OK = ok
			rtnVal.ReallyDelete = reallyDelete
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			rtnVal.Status = status
		end
		
		return rtnVal
	end
end
