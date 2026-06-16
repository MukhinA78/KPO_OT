package KPOFIN::Utils

public object WFUtils inherits KPOFIN::KpofinRoot
	
	function assoc stopWF(Integer workId, Integer UserID)
		
		return .changeWFStatus(workId, UserID, WAPI.WORK_STATUS_STOPPED, undefined)
	end
	
	function assoc deleteWF(Integer workId, Integer UserID, Integer compaundID)
		
		return .changeWFStatus(workId, UserID, $WFMain.WFConst.kWFDelete, compaundID)
	end
	
	private function assoc changeWFStatus(Integer workId, Integer UserID, Integer status, Integer compaundID)
		
		String userLogin
		Object admPrgCtx = $sscommon.Utils.getAdminPrgCtx()
		dynamic userResult = UAPI.GetUserByID(admPrgCtx.uSession().fSession , UserID)
		if (isError(userResult) || length(userResult) <= 0)
			
			return assoc{"ok":false, "errMsg": Str.Format("Can't get User by ID=%1", UserID)}
		end
		
		userLogin = userResult[ 1 ].Name
		
		assoc res = $KPOFIN.Utils.getUserSession(admPrgCtx, userLogin)
		
		if !res.ok
			return assoc{"ok":false, "errMsg": Str.Format("Can't get User Session for User %1", userLogin)}
		end
		
		Object userPrgCtx = res.data
		// allocate work
		WAPIWORK work = userPrgCtx.WSession().AllocWork()
		
		if (!IsError(work))
			
			if (WFMAIN::WAPIPkg.SetWFStatus(userPrgCtx, work, status, workId) != status)
				
				return assoc{"ok":false, "errMsg": Str.Format([WORKFLOWSERVICE_ERRMSG.UnableToChangeStatusTo1], status)}
			end
		end
		
		String sqlStr = str.format("delete from [KPO_InitiateWF_Data] where [WorkID] = %1", workId)
		$SSCOMMON.Utils.execSQL(admPrgCtx, this, sqlStr, false)
		
		if (compaundID) 
			Dynamic node = DAPI.GetNodeByID(admPrgCtx.DapiSess(), DAPI.BY_DATAID, compaundID )
			if isError(node)
				return assoc{"ok":false, "errMsg": Error.ErrorToString(node)}
			end
			assoc settings = $KPOFIN.Utils.getFCOrigDocTrackSettings(admPrgCtx)
			if IsError( settings ) || IsUnDefined( settings )
				return assoc{"ok":false, "errMsg": "Incorrect settings"}
			end
			
			Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			Assoc nodeData = llnode.NodeCategoriesGet( node )
			if( !nodeData.ok )
				return assoc{ "ok":false, "errMsg": "Cannot get node category data" }
			end
			
			dynamic attrData
			attrData = nodeData.AttrData
					
			$SSCOMMON.Utils.SetAttrValue(attrData, settings.CategoryODT, settings.AttrODTInitiated, Undefined)
			$SSCOMMON.Utils.SetAttrValue(attrData, settings.CategoryODT, settings.AttrODTInitiator, Undefined)
			
			res = llNode.NodeCategoriesUpdate(node, attrData)
			if !res.ok
				return res
			end
			
		end
		
		return assoc{"ok":true}
	end
end
