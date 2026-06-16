package KPODOCEXTENSION::LLRequestHandler

public object BulkPkgsQueueRunupload inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
	override boolean fEnabled = true
	
	override function dynamic Execute(dynamic ctxIn, dynamic ctxOut, record request)
		
		object prgCtx = .PrgSession()
		assoc res = KPODOCEXTENSION::Utils::BulkUtils.processesBulkPkgQueue(prgCtx)
		echo(res)
		
		.fLocation = Str.Format('%1?func=kpodocex.BulkPkgsQueueViewer', .Url())
		return undefined
	end
	
end

