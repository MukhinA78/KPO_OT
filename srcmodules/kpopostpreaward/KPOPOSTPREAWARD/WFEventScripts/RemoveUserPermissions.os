package KPOPOSTPREAWARD::WFEventScripts

public object RemoveUserPermissions inherits KPOPOSTPREAWARD::WFEventScripts::EventScript
	
	public		String	fKPO_RemoveUserPermissions = 'KPO : MIVQ Remove User Permissions.'
	override	Boolean	fEnabled = true
	
	public Script KPO_RemoveUserPermissions
		function assoc KPO_RemoveUserPermissionsExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession()
			
			dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
			if( !isDefined( cs ) )
				return assoc{ "ok" : false, "errMsg" : "Module KPOPostPreAward is't configured." }
			end
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
								
			if IsError( currentTaskInfo )
				
				return assoc{ "ok" : false, "errMsg" : Str.String( currentTaskInfo ) }
			end
			
			dapinode mainDoc
			integer	mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			object	dapiCtx	= prgCtx.DSession()
			mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if isUndefined( mainDoc ) or isError ( mainDoc )
				
				return assoc{ "ok" : false, "errMsg" : "Cant get mainDoc node: " + Str.String( mainDoc ) }
			end
			// Update rights
			SetPermissions( prgCtx, mainDoc, cs )
			return assoc{"ok":true,"errMsg":""}
		end
		
		function dynamic SetPermissions( object prgCtx, dapinode node, dynamic cs )
		
			object	admPrgCtx = $sscommon.Utils.GetAdminPrgCtx()
			object	dapiCtx = admPrgCtx.DSession()
			object	llnode
			
			node = DAPI.GetNodeById( dapiCtx.fSession, DAPI.BY_DATAID, node.pID )
			llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			
			list		changeList, rightIDs = {cs.UserRoleID }
			assoc		addEntry
			integer		rightID
			for rightID in rightIDs
				addEntry = Assoc.CreateAssoc()
				
				addEntry.Type = $LLIApi.UpdateRightRemove	//	Add ACL.
				addEntry.PermType = DAPI.PERMTYPE_ACL
				addEntry.RightID = rightID
				addEntry.Permissions = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCheckout | $PCreateNode
				
				changeList = { @changeList, addEntry }
			end
			
			llnode.NodeRightsUpdate( node, changeList )
			
			return true
		end
	endscript
end