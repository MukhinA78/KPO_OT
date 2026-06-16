package KPOJOC::WFEventScripts

public object MoveResolutionToRejected inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveResolutionToRejected = 'KPO: Move resolution to rejected'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveResolutionToRejected
	
		function assoc KPO_MoveResolutionToRejected( \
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
																"Rejected")
		end
	endscript
end
