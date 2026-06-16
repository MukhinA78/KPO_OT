package KPOJOC::WFEventScripts

public object MoveOpComApprovalToApproved inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveOpComApprovalToApproved = 'KPO: Move OpCom approval to approved'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveOpComApprovalToApproved
	
		function assoc KPO_MoveOpComApprovalToApproved( \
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
																"Approved")
		end
	endscript
end
