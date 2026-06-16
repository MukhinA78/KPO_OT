package KPOJOC::WFEventScripts

public object MoveResolutionToApproved inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveResolutionToApproved = 'KPO: Move resolution to approved'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveResolutionToApproved
	
		function assoc KPO_MoveResolutionToApproved( \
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
																"Approved")
		end
	endscript
end
