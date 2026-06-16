package KPOMARKETING::EventScripts

public Object SetInitiatedWork inherits KPOMARKETING::GeneralCallback

	public		String	fKPO_SetInitiatedWork = 'KPO: Marketing: Set initiated workflow'
	
	override	Boolean	fEnabled = true
	
	public script KPO_SetInitiatedWork
		
		function assoc KPO_SetInitiatedWorkExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Assoc res = $KPOMARKETING.WorkUtils.SetInitiatedWorkflows(prgCtx, workID, subWorkID, taskID)
			if(!res.ok)
				$KPOMARKETING.LOG( Str.Format("SetInitiatedWork failed: %1", res.errMsg))
				return $KPOMARKETING.ERR(str.Format([KPOMARKETING.SetInitiatedWorkFail]))
			end
			
	 		return $KPOMARKETING.OK() 
		end
	endscript
end