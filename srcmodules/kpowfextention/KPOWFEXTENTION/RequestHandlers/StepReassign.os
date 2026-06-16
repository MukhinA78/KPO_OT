package KPOWFEXTENTION::RequestHandlers

public object StepReassign inherits KPOWFEXTENTION::RequestHandlers::RequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = { \ 
		{ 'workID',			integerType,	'workID', false }, \
		{ 'subWorkID',		integerType,	'subWorkID', false }, \
		{ 'taskID',			integerType,	'taskID', false }, \
		{ 'NewUserID',		integerType,	'NewUserID', true }, \
		{ 'comment',		stringType,		'Comment', true } \
	}
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
			
		Object		prgCtx		= .PrgSession()
		Assoc		info, retVal, tempTaskRec
		Dynamic		errMsg, status, user
		Object		obj
		Record		taskRec, workData
		WAPIWORK	work
		
		Boolean		ok		 = true
		Object		uSession = prgCtx.USession()
		
		integer NewUserID = (  r.NewUserID ) ?  r.NewUserID : prgCtx.fUserID
		
		info = $WFMain.WAPIPkg.GetMapStatusInfo( prgCtx, r.WORKID, r.SUBWORKID )
		
		if ( info.OK )
			workData = info.WorkRec
			taskRec = info.MapRecord.TASKS[ r.TaskID + 1 ]
			
			obj = $WebWork.WFTaskSubsystem.GetItem( { taskRec.TYPE, taskRec.SUBTYPE } )
			
			if ( !$WFMain.WAPIPkg.CheckWFPermissions( prgCtx, workData, $WFMain.WFConst.kWFChangeWork ) )
				.fError = [WebWork_ErrMsg.YouDoNotHavePermissionToReassignThisStep]
			end
			
			if ( !IsDefined( obj ) )
				errMsg = [WebWFP_ErrMsg.CouldNotFindTaskType]
				ok = false
			end
		else
			errMsg = [WebWork_ErrMsg.CouldNotLoadWorkflowInformation]
			ok = FALSE
		end
		
		if ( !IsDefined( errMsg ) )
			user = UAPI.GetByID( uSession.fSession, NewUserID )
			
			if ( !IsError( user ) )
				user = user[ 1 ]
			else
				errMsg = [WebWork_ErrMsg.CouldNotGetUserInformation]
				ok = false
			end
		end
		
		if ( !IsDefined( errMsg ) )
			
			work = prgCtx.WSession().AllocWork()
			tempTaskRec = Assoc.FromRecord( taskRec )
			
			if ( IsFeature( r, "comment" ) )
				
				tempTaskRec.COMMENT = r.comment
			end
			
			tempTaskRec.WORKID = r.WORKID
			tempTaskRec.SUBWORKID = r.SUBWORKID
			tempTaskRec.NEWUSERID = r.newuserid
			
			taskRec = Assoc.ToRecord( tempTaskRec )
			
			status = obj.ReassignStep( \
								prgCtx, \
								taskRec, \
								user, \
								workData, \
								work )
			errMsg = status.ErrMsg
			ok = status.OK
			
			WAPI.FreeWork( work )
		end
		
		retVal.errMsg = .fError
		retVal.status = status
		retVal.ok = ok
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
	end
end
