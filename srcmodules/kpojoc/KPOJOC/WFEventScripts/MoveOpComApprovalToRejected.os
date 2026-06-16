package KPOJOC::WFEventScripts

public object MoveOpComApprovalToRejected inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_MoveOpComApprovalToRejected = 'KPO: Move OpCom approval to rejected'
	override	Boolean	fEnabled = true
	
	public script KPO_MoveOpComApprovalToRejected
	
		function assoc KPO_MoveOpComApprovalToRejected( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			return $KPOJOC.ResolutionsUtils.MoveOpComApprovalTo( prgCtx, \
																work, \
																workID, \
																subWorkID, \
																taskID, \
																"Rejected")
		end
	endscript
end
