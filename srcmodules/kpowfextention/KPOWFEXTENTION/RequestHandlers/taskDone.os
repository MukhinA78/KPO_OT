package KPOWFEXTENTION::RequestHandlers

public object taskDone inherits KPOWFEXTENTION::RequestHandlers::RequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = { \ 
		{ 'workID', integerType, 'workID', FALSE }, \
		{ 'subWorkID', integerType, 'subWorkID', FALSE }, \
		{ 'taskID', integerType, 'taskID', FALSE }, \
		{ 'xAction', stringType, 'xAction', FALSE }, \
		{ 'Disposition', stringType, 'Disposition', FALSE } \ 
	}
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
			
		Object		prgCtx		= .PrgSession()
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "BakesS" ).pSession//MIVQ
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "KlimeY" ).pSession//UM
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "KonarM" ).pSession//EX
		//prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "RasmuI" ).pSession//U
		Dynamic		taskInfo, retVal
		Object		wapiCtx = prgCtx.WSession()
		
		// get a task record
		
		taskInfo = wapiCtx.LoadTaskStatus( \
									r.WorkID, \
									r.SubWorkID, \
									r.TaskID )
		
		// allocate a work handle
		
		if( .CheckError( taskInfo, [Web_ErrMsg2.CouldNotAccessTaskstatus] ) )
			
			taskInfo = taskInfo[ 1 ]
			if ( r.xAction == 'Accept' )
				.CheckError( $WFMain.WAPIPkg.AcceptTask( prgCtx, taskInfo ) )
			elseif( r.xAction != 'NoAccept' )
			
				// Doing the permission check only for the User step, 101 is the subtype of User step
				if( taskInfo.MapTask_SubType == 101 )
					
					retVal = $WFMain.WAPIPkg.SendOnWorkflowWithPermCheck( prgCtx, r, taskInfo )
				else
					
					retVal = $WFMain.WAPIPkg.SendOnWorkflow( prgCtx, r, taskInfo )
				end
				
				if ( !retVal.ok )
					
					return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
				end
			end
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{"ok" : true } ) )
	end
end
