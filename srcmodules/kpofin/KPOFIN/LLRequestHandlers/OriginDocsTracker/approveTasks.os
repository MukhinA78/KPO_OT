package KPOFIN::LLRequestHandlers::OriginDocsTracker

public Object approveTasks inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true

	override	List fPrototype =\
		{\
			{ "tasks", StringType, "Tasks for approve", false }
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		retVal = assoc{"ok":true, "errMsg":Undefined}
		
		List rawTasks = Web.FromJSON(r.tasks)
		Assoc res
		String rawTask
		Record rec = RecArray.CreateRecord({"WorkID", "SubWorkID", "TaskID", "xAction", "Disposition", "Comment" })
		for rawTask in rawTasks
		
			Object		wapiCtx = prgCtx.WSession()
			List taskElements = Str.Elements(rawTask, "_")	
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
											Str.StringToInteger(taskElements[1]), \
											Str.StringToInteger(taskElements[2]), \
											Str.StringToInteger(taskElements[3]) )
											
											
											
											
			if !($WFMain.WAPIPkg.CheckTaskAssignedToUser( prgCtx, taskInfo[1] ))					
				.CheckError($WFMain.WAPIPkg.AcceptTask( prgCtx, taskInfo[1] ) )
				if( .fError )
					retVal.ok = false
					retVal.errMsg = .fError
					.fError = Undefined
					return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( retVal ) )
				end
			end
			
			rec.WorkID = Str.StringToInteger(taskElements[1])
			rec.SubWorkID = Str.StringToInteger(taskElements[2])
			rec.TaskID = Str.StringToInteger(taskElements[3])
			rec.xAction = 'Custom'
			rec.Disposition = 'Approve'
			rec.Comment = Undefined
			
			res = $WFMain.WAPIPkg.SendOnWorkflow(prgCtx, rec, taskInfo[1] )
			if !res.ok
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( res ) )
			end
			
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( retVal ) )
	end
	

end
