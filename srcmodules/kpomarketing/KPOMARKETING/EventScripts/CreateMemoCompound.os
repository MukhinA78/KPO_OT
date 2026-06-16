package KPOMARKETING::EventScripts

public Object CreateMemoCompound inherits KPOMARKETING::GeneralCallback
	
	public String fKPO_CreateMemoCompound = 'KPO: Marketing: Create invoice compound for fin'
	
	override Boolean	fEnabled = true
	
	string _priorityAttrName = 'Priority'
	
	public script KPO_CreateMemoCompound
	
		function assoc KPO_CreateMemoCompoundExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Dynamic priority
			string errorMessage
			
			//get PriorityValue
			Assoc res = $KPOMARKETING.WorkUtils.GetWfAttrValueByName( prgCtx, work, workID, ._priorityAttrName )
			if ( !res.ok )
				errorMessage = Str.Format([KPOMARKETING.CantGetWorkAttributes], ._priorityAttrName)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Marketing: create invoice compound for fin failed: %1 (error: %2)", errorMessage, res.errMsg))							
				return $KPOMARKETING.ERR(errorMessage)
			end
			
			if(!IsDefined(res.value))
				errorMessage = Str.Format([KPOMARKETING.WfAttributeValueIsNotSet], ._priorityAttrName)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Marketing: create invoice compound for fin failed: %1", errorMessage))							
				return $KPOMARKETING.ERR(errorMessage)
			end
			priority  = res.value
			
			res = $KPOMARKETING.MemoToFinUtils.CreateMemoCompound(prgCtx, work, workID, subWorkID, taskID, priority)
			if(!res.ok)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Marketing: create invoice compound for fin failed: %1", res.errMsg))	
				return res
			end
			
	 		return $KPOMARKETING.OK()
		end
	endscript
end
