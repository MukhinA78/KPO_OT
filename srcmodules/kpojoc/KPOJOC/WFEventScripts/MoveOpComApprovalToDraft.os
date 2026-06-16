package KPOJOC::WFEventScripts

public object MoveOpComApprovalToDraft inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveOpComApprovalToDraft = 'KPO: Move OpCom approval to draft'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveOpComApprovalToDraft
	
		function assoc KPO_MoveOpComApprovalToDraft( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			return $KPOJOC.ResolutionsUtils.MoveOpComApprovalTo(	prgCtx, \
																work, \
																workID, \
																subWorkID, \
																taskID, \
																"Draft")
		end
	endscript
end
