package WAREHOUSEDOCS::WFEventScripts

public Object CheckCommentOnReject inherits WAREHOUSEDOCS::WFEventScripts::EventScripts
	public		String	fKPO_CheckCommentOnReject = 'KPO : WAREHOUSE : MRR : Check Comment On Reject'
	override	Boolean	fEnabled = true
	
	public Script KPO_CheckCommentOnReject
		
		function assoc KPO_CheckCommentOnReject( \ 
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			/*Object		wapiCtx = prgCtx.WSession()
			String		nameDocID = "DocID", nameSigner = "SubWorkTask_PerformerID"
			Dynamic		DocID, Signer, res
			List		eList
			*/
			Dynamic dispositionData = $WFMain.WAPIPkg.GetDispositionData( prgCtx,	workID,	TaskID )
			
			if dispositionData[1].VALUE != 'Reject'
				return assoc{ "ok" : true}
			end
				
			string comment = $KPOWFEXTENTION.WFUtils.getTaskComment( prgCtx, workID, subWorkID, taskID )
			if IsUndefined( comment ) || Length( comment ) == 0
				return assoc{ "ok" : false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetComment] }				
			end
						
			return assoc{"ok":true}
			
		end
		
	endscript

end
