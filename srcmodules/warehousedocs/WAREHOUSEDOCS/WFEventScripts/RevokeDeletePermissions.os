package WAREHOUSEDOCS::WFEventScripts

public Object RevokeDeletePermissions inherits WAREHOUSEDOCS::WFEventScripts::EventScripts
	
	public		String	fKPO_RevokeDeletePermissions = 'KPO : WAREHOUSE : MRR : Revoke Delete Permissions'
	override	Boolean	fEnabled = true
	
	public Script KPO_RevokeDeletePermissions
		function assoc KPO_RevokeDeletePermissions( \ 
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			

			Object	wapiCtx = prgCtx.WSession()
			Object	dapiCtx	= prgCtx.DSession()
			Object 	adminCtx = $SSCOMMON.Utils.getAdminPrgCtx()
			
			Assoc constantsSettings = $Warehousedocs.SettingsUtils.getConstantsSettings( dapiCtx.fPrgCtx )
			if( isUndefined( constantsSettings ) )
				return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
			end
			
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \ 
				WorkID, \
				SubWorkID, \
				TaskID )
																
			if IsError(currentTaskInfo)
				return assoc{"ok":false, "errMsg":Str.String(currentTaskInfo)}
			end
			
			if !IsDefined(currentTaskInfo[1].Work_CustomData.wfinitiation.pdfID)
				return assoc{"ok":false, "errMsg": [WAREHOUSEDOCS_ERRMSG.CouldNotGetWFInitDoc]}
			end
			
			Integer docId = currentTaskInfo[1].Work_CustomData.wfinitiation.pdfID
			DAPINODE node = DAPI.GetNodeByID(adminCtx.DapiSess(), DAPI.BY_DATAID, docId)
			if IsError(node)
				return assoc{"ok":false, "errMsg": [WAREHOUSEDOCS_ERRMSG.CouldNotGetWFInitDoc]}
			end
			
			Object	llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
			
			List newRights = {}
			
			Boolean isRightsNeedUpdate = false
			Assoc right
						
			for right in llNode.NodeRightsGet(node).Rights
				Assoc newRight = Assoc{}
				newRight.Type = $LLIApi.UpdateRightAddReplace
				newRight.PermType = right.PermType
				newRight.RightID = right.RightID
				newRight.Permissions = right.Permissions
				
				if  (	(( right.Permissions & $PDelete ) == $PDelete) && 
						!(constantsSettings.fSCSHGroupID == right.RightID || constantsSettings.fICUserID == right.RightID))
					isRightsNeedUpdate = true
					newRight.Permissions = right.Permissions ^ $PDelete
				end
				newRights = List.SetAdd( newRights, newRight )
			end
			
			if( isRightsNeedUpdate )
				Assoc ret = llnode.NodeRightsUpdate( node, newRights )
				if !ret.ok
					return ret
				end
			end
			
			return assoc{"ok":true}
		end
	endscript
		
	function Assoc _test()
		Object prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		Integer workID = 10892470
		Integer subWorkID = 10892470
		Integer taskID = 12
		
		return .KPO_RevokeDeletePermissions(prgCtx, Undefined, workID, subWorkID, taskID, Undefined, Undefined, Undefined )
	end

end
