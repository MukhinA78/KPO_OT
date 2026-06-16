package KPOJOC::WFEventScripts

public object MoveResolutionToExecuted inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveResolutionToExecuted = 'KPO: Move resolution to executed'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveResolutionToExecuted
	
		function assoc KPO_MoveResolutionToExecuted( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			return $KPOJOC.ResolutionsUtils.MoveResolutionTo(	prgCtx, \
																work, \
																workID, \
																subWorkID, \
																taskID, \
																"Executed")
		end
	endscript
end
