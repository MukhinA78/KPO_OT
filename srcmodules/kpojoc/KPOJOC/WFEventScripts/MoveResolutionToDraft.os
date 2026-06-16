package KPOJOC::WFEventScripts

public object MoveResolutionToDraft inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveResolutionToDraft = 'KPO: Move resolution to draft'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveResolutionToDraft
	
		function assoc KPO_MoveResolutionToDraft( \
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
																"Draft")
		end
	endscript
end
