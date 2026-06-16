package KPODDM::OverrideObjects

public Object WFMainWFPkg inherits KPODDM::OverrideObjects::Patch

	private object WFMainWFPkg = WFMAIN::WAPIPkg
	
	script SendForReviewOrDelegate
		
		function Assoc SendForReviewOrDelegate( \
			Object		prgCtx, \
			Record		r, \
			Boolean		review )
			
			// PATCH START
			boolean isDelegateProcess
			// PATCH END
			
			Assoc		checkVal
			Assoc		dataInput
			Assoc		expandInfo
			Assoc		taskData
			Assoc		tmp
			Boolean		read
			DAPINODE	node
			Dynamic		mapInfo
			Dynamic		status
			Dynamic		taskInfo
			Dynamic		userRec
			Integer		userID
			List		userRecords
			Object		taskType
			Object		visTaskType
			RecArray	packages
			Record		taskRec
			Record		mapRecord
			Record		submapData
			String		title
			Integer		commentID
			WAPIWORK	work
			Dynamic		errMsg
			Dynamic		apiError
			Assoc		retVal
			Assoc		rtnVal
			
			Boolean		isSubmap = RecArray.IsColumn( r, 'SubmapID' )
			Integer		flags = ( review ) ? WAPI.MAP_FLAG_RESUMEONRETURN : 0
			Object		wapiCtx = prgCtx.WSession()
		
			retVal.ok = True
			
			// initialize the comment id
			commentID = undefined
			
			if !wapiCtx.StartTrans()
				errMsg = [Web_ErrMsg2.CouldNotStarttransaction]
			else
		
				taskInfo = wapiCtx.LoadTaskStatus( r.WorkID, r.SubWorkID, r.TaskID )
		
				if !IsNotError( taskInfo )
					errMsg = [Web_ErrMsg2.CouldNotAccessTaskstatus]
					apiError = taskInfo
				else
					taskInfo = taskInfo[ 1 ]
		
					taskType = $WFMain.WFTaskSubSystem.GetItem( { taskInfo.MAPTASK_TYPE, taskInfo.MAPTASK_SUBTYPE } )
				end
		
				if ( !IsDefined( errMsg ) )
					// allocate a work handle
		
					work = wapiCtx.AllocWork()
		
					if ( !IsNotError( work ) )
						errMsg = [Web_ErrMsg2.CouldNotAllocwork]
						apiError = work
					end
				end
		
				if ( !IsDefined( errMsg ) )
					// start the task again
		
					status = WAPI.StartTask( \
									work, \
									r.WorkID, \
									r.SubWorkID, \
									r.TaskID, \
									WAPI.STARTTASK_FLAG_REEXECUTE | WAPI.STARTTASK_FLAG_NOAUDIT )
		
		
					if ( !IsNotError( status ) )
						errMsg = [Web_ErrMsg2.CouldNotStarttask]
						apiError = status
					end
				end
		
				if ( !IsDefined( errMsg ) )
	
					// get the work packages
					if ( IsDefined ( taskInfo ) && IsFeature( taskInfo, 'maptask_form' ) && IsDefined ( taskInfo.maptask_form ) )
	
						taskInfo.maptask_form.noUpdateFormTemplateView = TRUE
	
					end
	
					packages = $WFMain.WAPIPkg.GetWorkPackages( \
									prgCtx, \
									work, \
									taskInfo )
	
					if ( !IsNotError( packages ) )
						errMsg = [Web_ErrMsg2.CouldNotAccessWorkpackage]
						apiError = packages
					end
				end
				
				if ( !IsDefined( errMsg ) && RecArray.IsColumn( r, 'Comment' ) && IsDefined( r.Comment ) )
	
					rtnVal = ._SaveComment( prgCtx, taskInfo, packages, work, r.Comment )
					
					if ( IsError( rtnVal ) )
						errMsg = rtnVal.ErrMsg
					else
						// keep the comment id for the audit
						commentID = rtnVal.CommentID
					end
				end				
				
				if ( !IsDefined( errMsg ) )
					if ( isSubMap )
						// Load the temporary map definition
						
						node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, r.SUBMAPID, False )
						
						if ( IsNotError( node ) )
							mapRecord = $WFMAIN.WFMapPkg.LoadMap( prgCtx, { node, Undefined } )
							
							if ( IsDefined( mapRecord ) )
								submapData = mapRecord.TASKS[ 1 ]
								
								userID = submapData.SUBMAPID
								
								mapRecord = Undefined
							else
								errMsg = 'Error loading temporary map definition.'
								apiError = node
							end
						end
					elseif ( review )
						// get the user record
		
						if ( RecArray.IsColumn( r, "UserID" ) )
							userID = r.UserID
							
							userRec = UAPI.GetById( prgCtx.USession().fSession, userID )
							
							if ( IsError( userRec ) )
								errMsg = Str.Format( [Web_ErrMsg2.CouldNotGetRecordForUser], userID, userRec )
								apiError = userRec
							else
								userRec = userRec[ 1 ]
							end
						else
							errMsg = [Web_ErrMsg2.UserIDRequiredDelReview]
						end
			
						if ( IsUndefined( errMsg ) )
		
							// use the main map's 'skip weekends' setting for calculating due dates
							if ( ( taskInfo.SUBWORK_FLAGS & WAPI.MAP_FLAG_SKIPWEEKENDS ) == WAPI.MAP_FLAG_SKIPWEEKENDS )
								flags = flags | WAPI.MAP_FLAG_SKIPWEEKENDS
							end
		
							// Use the main map's 'Action E-mail Delivery' setting for e-mail delivery
							if ( ( taskInfo.SUBWORK_FLAGS & WAPI.MAP_FLAG_EMAILATTACHMENTASFILE ) == WAPI.MAP_FLAG_EMAILATTACHMENTASFILE )
							
								flags = flags | WAPI.MAP_FLAG_EMAILATTACHMENTASFILE
							
							elseif ( ( taskInfo.SUBWORK_FLAGS & WAPI.MAP_FLAG_EMAILATTACHMENTASLINK ) == WAPI.MAP_FLAG_EMAILATTACHMENTASLINK )
							
								flags = flags | WAPI.MAP_FLAG_EMAILATTACHMENTASLINK
							end
		
							// Setup the task data for the review steps
							visTaskType = $WebWork.WFTaskSubSystem.GetItem( { taskInfo.MAPTASK_TYPE, taskInfo.MAPTASK_SUBTYPE } )
							
							if ( IsDefined( visTaskType ) )
								// Create a bogus map record to send to PutMapData
								mapInfo = $WFMain.WFMapPkg.CreateMapRec()
								
								taskRec = CreateTaskRecord( prgCtx, userRec, taskInfo )
								
								// Maintain the email enablement flag.
								if ( taskInfo.SubworkTask_Flags & WAPI.MAPTASK_FLAG_EMAILENABLED )
									taskRec.flags = taskRec.flags | WAPI.MAPTASK_FLAG_EMAILENABLED
								end
		
								tmp = visTaskType.PutReviewData( prgCtx, mapInfo[ 1 ], taskRec, r )
								
								if ( tmp.OK )
									if ( !IsDefined( taskRec.Title ) )
										taskRec.Title = userRec.NAME
									end
									
									// Create an assoc from the taskRec
									taskData = Assoc.FromRecord( taskRec )
									
									// create a map record for review
									
									if ( userRec.TYPE != UAPI.USER )
										expandInfo.Flag = taskData.EXATTS.GroupFlags
										
										userRecords = taskType._GetGroupMembers( prgCtx, userRec, expandInfo )
									else
										userRecords = { userRec }
									end
									
									mapRecord = taskType._CreateReviewMapRec( prgCtx, userRecords, taskData )
					
									title = $LLIAPI.FormatPkg.ValToString( taskInfo.SubWork_Title ) + " - " + $LLIAPI.FormatPkg.ValToString( taskInfo.SubworkTask_Title )
									title =  Str.Format( [Web_ErrMsg2.ReviewStepName], title )
									mapRecord.MapInfo.Title = title[:255]
					
									mapRecord.MapInfo.Description = taskData.Description
									
								else
									errMsg = tmp.ErrMsg
								end
							else
								errMsg = [WebWork_ErrMsg.CouldNotFindTaskType]
							end
						end
					else
						// PATCH START
						isDelegateProcess = true
						// PATCH END
						
						// delegate
			
						// make sure the user is valid
		
						if ( RecArray.IsColumn( r, "UserID" ) )
							userID = r.UserID
							
							userRec = UAPI.GetById( prgCtx.USession().fSession, userID )
							
							if ( IsError( userRec ) )
								errMsg = Str.Format( [Web_ErrMsg2.CouldNotGetRecordForUser], userID, userRec[ 1 ] )
								apiError = userRec
							end
						else
							errMsg = [Web_ErrMsg2.UserIDRequiredDelReview]
						end
					end
					
					if ( IsUndefined( errMsg ) )
						dataInput.dataID = userID
						dataInput.IsSubMap = isSubMap
						dataInput.Work = work
						dataInput.MapRecord = mapRecord
						dataInput.Flags = flags
						dataInput.WorkID = r.WorkID
						dataInput.SubWorkID = r.SubWorkID
						dataInput.TaskID = r.TaskID
						dataInput.Packages = packages
						dataInput.SubMapData = submapData
						dataInput.CommentID = commentID
					end
				end
		
				if ( IsUndefined( errMsg ) )
					rtnVal = taskType.StepReviewDelegate( prgCtx, dataInput )
					if ( !rtnVal.ok )
						errMsg = rtnVal.ErrMsg
						apiError = rtnVal.ApiError
					end
				end
				
				if ( !IsDefined( errMsg ) )
	
					checkVal = $WFMain.WFUtils.GetAssignmentViewStatusForUser(
						prgCtx,
						r.WorkID,
						r.SubWorkID,
						r.TaskID,
						prgCtx.USession().fUserID )
	
					if ( checkVal.ok == TRUE )
	
						read = checkVal.viewFlag
	
					else
	
						errMsg = checkVal.errMsg
	
					end
	
				end
		
				if ( !IsDefined( errMsg ) && read == TRUE )
	
					checkVal = $WFMain.WFUtils.removeAssignmentReadStatusForUser(
						prgCtx,
						r.WorkID,
						r.SubWorkID,
						r.TaskID,
						prgCtx.USession().fUserID )
	
					if ( checkVal.ok != TRUE )
	
						errMsg = checkVal.errMsg
	
					end
	
				end
				
				
		
				wapiCtx.EndTrans( IsUndefined( errMsg ) ) // will rollback if error is defined
		
			end
			
			if IsDefined( work )
				WAPI.FreeWork( work )
			end
		
			if ( IsUndefined( errMsg ) )
				retVal.ok = True
				
				// PATCH START
				if isDelegateProcess
					// 1. Do not propagate notification errors to native delegate process
					// 2. This "taskInfo" record is a snapshot before task was delegated on new user, so "SUBWORKTASK_PERFORMERID" from taskInfo equals previous assignee user
					$KPODDM.OverrideUtils.DdmWfDelegatePostProcess(prgCtx, r, taskInfo)
				end
				// PATCH END
				
			else
				retVal.ok = False
				retVal.errMsg = errMsg
				retVal.apiError = apiError		
			end
			
			return retVal
		end
		
		Function Record CreateTaskRecord( \
			Object		prgCtx, \
			Record		user, \
			Record		taskInfo )
		
			Integer		perms
			Record		taskRec
		
			Assoc		permData = taskInfo.SubWorkTask_UserData.PERMFLAGS
			Object		taskType = $WFMain.WFTaskSubsystem.GetItemByname( 'GenericUserTask' )
			Record		mapRec = $WFMain.WFMapPkg.CreateMapRec()	// Get a generic map record
			
			
			// Add a new record to the tasks recarray.
				
			taskRec = $LLIAPI.RecArrayPkg.NewRecord( mapRec.TASKS )
				
			taskType.SetTaskDefaults( prgCtx, taskRec, user )
			
			if ( IsDefined( taskInfo.SUBWORKTASK_USERDATA ) && IsDefined( taskInfo.SUBWORKTASK_USERDATA.PERMFLAGS ) )
				// Remove the disposition permission
				
				perms = taskInfo.SUBWORKTASK_USERDATA.PERMFLAGS.PERMISSIONS
				
				if ( ( perms & $WFPDisposition ) == $WFPDisposition )
					perms = perms ^ $WFPDisposition
				end
				
				taskRec.USERFLAGS = taskInfo.SUBWORKTASK_USERDATA.PERMFLAGS
				
				taskRec.USERFLAGS.PERMISSIONS = perms
			end
			
			taskRec.FORM = taskInfo.MAPTASK_FORM
			taskRec.CUSTOMDATA = taskInfo.SUBWORKTASK_CUSTOMDATA
			
			if ( IsDefined( permData ) )
				if ( ( permData.Permissions & $WFPComments ) == $WFPComments )
					taskRec.USERFLAGS.Permissions = $WFPComments
				end
			end
			
			return( taskRec )
		end
		
	endscript
	
	public function New()
		echoinfo("KPODDM WFMAIN::WAPIPkg Patching")
		Dynamic _new = OS.NewTemp(this)
		.WrapScript(.WFMainWFPkg, 'SendForReviewOrDelegate', .SendForReviewOrDelegate)
		return _new
	end
end
