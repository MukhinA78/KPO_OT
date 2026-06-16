package DIGITALCATALOG::LLRequestHandler::Get

public Object getDDMWFTaskData inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "WorkID", IntegerType, "WorkID", false }, \
				{ "SubWorkID", IntegerType, "SubWorkID", false }, \
				{ "TaskID", IntegerType, "TaskID", true }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		assoc		data = Assoc.CreateAssoc()
		
		data.fWFStatusButtons = {}
		assoc WFStatusData = $kpowfextention.WFUtils.getWFStatusDataByTask( prgCtx, r.WorkID, r.SubWorkID, r.TaskID )
		if( WFStatusData.ok && length( WFStatusData.data ) > 0 )
			
			data.fWFStatusData = WFStatusData.data[1]
			data.fWFStatusData.comment = $kpowfextention.WFUtils.getTaskComment( prgCtx, data.fWFStatusData.WorkID, data.fWFStatusData.SubWorkID, data.fWFStatusData.TaskID )
			data.fWFStatusData.commentsHistory = $kpowfextention.WFUtils.getTaskCommentHistory( prgCtx, data.fWFStatusData.WorkID, data.fWFStatusData.SubWorkID, data.fWFStatusData.TaskID )
			
			assoc buttonsData = $kpowfextention.WFUtils.getActionWFButtons( prgCtx, data.fWFStatusData )
			if( buttonsData.ok )
				if( data.fWFStatusData.WF_Status != -1 ) //Completed
					
					data.fWFStatusButtons = buttonsData.data
				end
			end
		else
			data.fWFStatusData = Assoc.CreateAssoc()
		end
		
		return .ok( ctxOut, data )
	end
end