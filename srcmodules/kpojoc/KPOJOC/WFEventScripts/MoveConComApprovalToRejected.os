package KPOJOC::WFEventScripts

public object MoveConComApprovalToRejected inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveConComApprovalToRejected = 'KPO: Move ConCom approval to rejected'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveConComApprovalToRejected
	
		function assoc KPO_MoveConComApprovalToRejected( \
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
																"Rejected")
		end
	endscript
end
