package KPOWFEXTENTION::WFEventScripts

public object CheckReservedInitNode inherits KPOWFEXTENTION::WFEventScripts::EventScripts
	public		String	fKPO_CheckReservedInitNode = 'KPO: Check reserved init document.'
	override	Boolean	fEnabled = true
	
	public Script KPO_CheckReservedInitNode
		function assoc KPO_CheckReservedInitNode( \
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
			Integer mainDocID
			
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
								
			if IsError(currentTaskInfo)
				return assoc{"ok":false, "errMsg":Str.String(currentTaskInfo)}
			end
			if IsDefined(currentTaskInfo[1].Work_CustomData.wfinitiation.DocID)
				mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			end
			
			DAPINODE mainNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			
			if ( DAPI.NODE_NOT_RESERVED != mainNode.pReserved && $LLIAPI.NodeUtil.UnreservableByID( prgCtx.DSession(), mainNode.pReservedBy ) )
				return assoc{ "ok" : false, "errMsg" : "Document is reserved. Please make unreserve for proceed."}
			end
			
			return assoc{"ok":true}
		end
	endscript
end