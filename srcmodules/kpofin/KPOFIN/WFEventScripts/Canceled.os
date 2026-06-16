package KPOFIN::WFEventScripts

public object Canceled inherits KPOFIN::WFEventScripts::EventScripts
	public		String	fKPO_CanceledForFCApproval = 'KPO FIN: Canceled for FC Approval'
	override	Boolean	fEnabled = true
	
	public script KPO_CanceledForFCApproval
	
		function assoc KPO_CanceledForFCApproval( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object		wapiCtx = prgCtx.WSession()
			Object		dapiCtx	= prgCtx.DSession()
			
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
									WorkID, \
									SubWorkID, \
									TaskID )
			if IsError(taskInfo)
				return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
			end
			Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
			DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if  isUndefined( mainDoc ) or isError ( mainDoc )
				return assoc{"ok" : false, "errMsg" : "Cant get mainDoc node: " + Str.String(mainDoc) } 
			end
			
			DAPINODE	parNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, mainDoc.pParentID )
			if  isUndefined( parNode ) or isError ( parNode )
				return assoc{"ok" : false, "errMsg" : "Cant get parent for mainDoc node: " + Str.String( parNode ) } 
			end
			
			Assoc res = ._checkParentUserFolder(prgCtx, parNode.pID)
			if !res.ok
				return res
			end
			
			DAPI.DeleteNode( parNode )
			return assoc{"ok":true, "errMsg":Undefined}
			
		end
	endscript
	
		private function Assoc _checkParentUserFolder(Object prgCtx, Integer nodeID)
		Assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		
		string sqlStr = str.format( "select t.AncestorID, c.Name from DTreeAncestors t " + \
 									" inner join DTreeCore c on c.DataID = t.AncestorID and c.Deleted = 0 " + \
									" where t.DataID = %1 and t.AncestorID <> %1 and t.DataID > 0 and t.AncestorID = %2",
									nodeID, settings.invDepartmentsParentID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if ( !res.ok )
			return res
		end
		if length(res.data) == 0
			return assoc{"ok":false, "errMsg": "You cannot cancel the task because the attached document is not in the user's folder. You can stop the workflow or contact the administrator."}
		end
		return assoc{"ok":true, "errMsg":Undefined}
	end
end