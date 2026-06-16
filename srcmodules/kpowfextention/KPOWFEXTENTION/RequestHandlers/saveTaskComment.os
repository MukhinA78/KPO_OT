package KPOWFEXTENTION::RequestHandlers

public object saveTaskComment inherits KPOWFEXTENTION::RequestHandlers::RequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = { \ 
		{ 'workID', integerType, 'workID', FALSE }, \
		{ 'subWorkID', integerType, 'subWorkID', FALSE }, \
		{ 'taskID', integerType, 'taskID', FALSE }, \
		{ 'comment', stringType, 'comment', FALSE } \
	}
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
			
		Object		prgCtx		= .PrgSession()
		Object		wapiCtx = prgCtx.WSession()
		Integer		flags = WAPI.STARTTASK_FLAG_REEXECUTE | WAPI.STARTTASK_FLAG_NOAUDIT
		
		dynamic taskInfo = wapiCtx.LoadTaskStatus( \
				r.WorkID, \
				r.SubWorkID, \
				r.taskID \
			)
		WAPIWORK	work = prgCtx.WSession().AllocWork()
		dynamic status = WAPI.StartTask( \
										work, \
										r.WorkID, \
										r.SubWorkID, \
										r.TaskID, \
										flags )
		if ( .CheckError( status, [Web_ErrMsg2.CouldNotStarttask] ) )
			RecArray packages = $WFMain.WAPIPkg.GetWorkPackages( prgCtx, work, taskInfo[1] )
			if ( .CheckError( packages, [Web_ErrMsg2.CouldNotAccessWorkpackage] ) )
				if( r.comment != "" )
				
					$WFMain.WAPIPkg._SaveComment( prgCtx, taskInfo[1], packages, work, r.comment )
				end
			end
		end
		WAPI.FreeWork( work )
		if( .fError )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{"ok" : false, "errMsg" : .fError } ) )
		else
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{"ok" : true } ) )
		end
	end
end
