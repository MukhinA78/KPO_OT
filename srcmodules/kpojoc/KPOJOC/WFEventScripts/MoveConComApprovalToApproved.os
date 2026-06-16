package KPOJOC::WFEventScripts

public object MoveConComApprovalToApproved inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveConComApprovalToApproved = 'KPO: Move ConCom approval to approved'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveConComApprovalToApproved
	
		function assoc KPO_MoveConComApprovalToApproved( \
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
																"Approved")
		end
	endscript
end
