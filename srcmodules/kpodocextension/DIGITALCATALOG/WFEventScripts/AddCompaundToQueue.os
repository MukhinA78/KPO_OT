package DIGITALCATALOG::WFEventScripts

public object AddCompaundToQueue inherits DIGITALCATALOG::WFEventScripts::EventScripts
	public		String	fKPO_DC_AddCompaundToQueue = 'KPO : DC: Add MDR Project to Queue'
	override	Boolean	fEnabled = true
	
	public script KPO_DC_AddCompaundToQueue
	
		function assoc KPO_DC_AddCompaundToQueueExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			object	orignPrgCtx = prgCtx
			prgCtx = $SSCommon.Utils.getAdminPrgCtx()
			object		wapiCtx = prgCtx.WSession()
			
			dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
									WorkID, \
									SubWorkID, \
									TaskID )
			if IsError(taskInfo)
				return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
			end
			
			.log( str.format( "ES::AddCompaundToQueue: with WF workID: %1, has been finished. Attempt add data to Qeue.", workID ) )
			integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
			assoc res = $DIGITALCATALOG.DCUtils.addProjectToQueue( prgCtx, mainDocID, orignPrgCtx )
			
			if( res.ok )
				
				.log( str.format( "ES::AddCompaundToQueue: Data successfully added to Qeue for WF workID: %1.", workID ) )
				return assoc{"ok" : true, "errMsg" : "" } 
			else
				
				.log( str.format( "ERROR ES::AddCompaundToQueue: Error add to Qeue for WF workID: %1. Description: ", workID, res.errMsg ) )
				return assoc{"ok" : false, "errMsg" : res.errMsg } 
			end
		end
	endscript
end