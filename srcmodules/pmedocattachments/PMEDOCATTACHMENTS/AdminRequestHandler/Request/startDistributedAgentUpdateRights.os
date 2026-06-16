package PMEDOCATTACHMENTS::AdminRequestHandler::Request

public object startDistributedAgentUpdateRights inherits PMEDOCATTACHMENTS::AdminRequestHandler::AdminRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		checkVal = $DistributedAgent.MapReducePkg.Map( prgCtx, "PMEDOCATTACHMENTS_updateSubAttachmentsRights", {1,1}, 100, Date.Now() )
		//if( checkVal.ok )
		//	taskID = Str.String( checkVal.taskID )
		//end
		//Dynamic	status = $DistributedAgent.Utils.GetWorkerStatusByID( prgCtx, taskID )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( checkVal ) )
	end
end
