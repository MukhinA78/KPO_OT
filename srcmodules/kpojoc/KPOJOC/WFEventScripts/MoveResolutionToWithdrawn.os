package KPOJOC::WFEventScripts

public object MoveResolutionToWithdrawn inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveResolutionToWithdrawn = 'KPO: Move resolution to withdrawn'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveResolutionToWithdrawn
	
		function assoc KPO_MoveResolutionToWithdrawn( \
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
																"Withdrawn")
		end
	endscript
end
