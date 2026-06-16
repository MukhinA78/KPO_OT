package KPOJOC::WFEventScripts

public object MoveConComApprovalToDraft inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveConComApprovalToDraft = 'KPO: Move ConCom approval to draft'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveConComApprovalToDraft
	
		function assoc KPO_MoveConComApprovalToDraft( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			return $KPOJOC.ResolutionsUtils.MoveConComApprovalTo(	prgCtx, \
																work, \
																workID, \
																subWorkID, \
																taskID, \
																"Draft")
		end
	endscript
end
