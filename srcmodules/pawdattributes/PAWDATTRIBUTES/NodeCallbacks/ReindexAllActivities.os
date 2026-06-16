package PAWDATTRIBUTES::NodeCallbacks

public object ReindexAllActivities inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 

	override 	Boolean fEnabled = true;
	override	List fApplTypes = {848};

	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		//if dapiCtx.fSession.Login.UserID == 1000
		//	return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		//end
		Assoc		rtnVal, sqlRet, res
		String		errMsg, sqlStr
		Dynamic		apiError, item, cRet, childNode
		Dynamic		classif, cl
		
		Boolean		ok = TRUE, isCON
		
		sqlStr = 'SELECT DataID, VersionNum, OwnerID, SubType FROM DTree WHERE OwnerID = ' + Str.String( node.pID )
		
		sqlRet = $SSCOMMON.Utils.execSQL( dapiCtx.fprgCtx, this, sqlStr )
		
		if ( sqlRet.ok )
			
			for item in sqlRet.data
				
				$IndexObject.UpdateUtils.AddEvent( dapiCtx.fprgCtx, DAPI.NOTIFY_UPDATE, item.DataID, item.VersionNum, item.OwnerID, item.SubType )
			end
		end
		
		// reindex all referenced CON
		cRet = CAPI.IniGet( dapiCtx.fprgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )	
		
		if IsNotError( cRet ) && IsDefined( cRet ) && IsFeature( cRet, 'classCON' ) && IsDefined( cRet.classCON )
			res = $otsapwksp.WorkspaceStructureInfo.ListChildNodes( dapiCtx.fprgCtx, node.pID, {} )
			if ( res.ok )
				for item in res.Contents
					isCON = FALSE
					childNode = DAPI.GetNodeByID( dapiCtx.fprgCtx.DSession().fSession, item.DataID )
					
					classif = $Doctemplates.Util.GetClassifications( dapiCtx.fprgCtx, childNode, TRUE )
					if ( classif.ok )
						for cl in classif.data
							if ( cl.pID == cRet.classCON )
								isCON = true
							end
						end
					end
					if (isCON)
						$IndexObject.UpdateUtils.AddEvent( dapiCtx.fprgCtx, DAPI.NOTIFY_UPDATE, item.DataID, item.VersionNum, item.OwnerID, item.SubType )
					end	
				end
			end
		end
		// end reindex referenced CON
			
		if IsUndefined( rtnVal.OK )	
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		
		return rtnVal
	end
	
	private function void _Test()
		Dynamic prgCtx = $Doctemplates.Util.getPrgCtx()
		
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, 60056 )
		
		Assoc result = $LLIApi.NodeUtil.FindDapiCtx( node )
		
		if result.OK
			Object	dapiCtx = result.DapiCtx
			
			.CBCategoriesUpdatePost(dapiCtx,node,Assoc.CreateAssoc(),prgCtx )
		end
	end
end
