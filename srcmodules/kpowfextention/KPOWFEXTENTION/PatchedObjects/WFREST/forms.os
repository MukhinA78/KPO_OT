package KPOWFEXTENTION::PatchedObjects::WFREST

public Object forms inherits WFREST::WFRestImpl::forms

	/**
	 * Returns the process task and form information of a process task for the REST service.
	 * This includes the general data, actions, custom action, data package and form information.
	 */
	override function Assoc GetProcessTasksUpdateInfos(
		Object		prgCtx,
		Record		request,
		Assoc		envelope )
		
		Assoc		retVal
		String		errMsg
		Assoc		checkVal
		Dynamic		taskInfo
		WAPIWORK	work
		Assoc		assignedDocTypeMapping
		Assoc		reviewWFData
		Integer		docID
		Boolean		read
	
		Boolean		ok				= TRUE
		Integer		processId		= envelope.process_id
		Integer		subprocessId	= envelope.subprocess_id
		Integer		taskId			= envelope.task_id
		String		reviewWFKey		= $XECMPFCC.ReviewUtils.REVIEW_PARAMS_KEY
	
		if ( !IsDefined( subprocessId ) )
	
			subprocessId = processId
	
		end
	
		// load task information, including permissions check
	
		if ( ok )
	
			checkVal = $WFMain.WAPIPkg.LoadTaskInfo( prgCtx, processId, subprocessId, taskId )
			if ( !checkVal.OK )
	
				ok = False
				errMsg = checkVal.errMsg
	
	
			else
	
				taskInfo = checkVal.taskInfo
					
				//filtering html formatted instructins using antisamy  to filter security vulnerabilities 
				taskInfo.MapTask_Instructions = $WebWork.WFPkg.EscapeScriptTag(taskInfo.MapTask_Instructions)
			end
	
	
		end
	
		// verify task status
	
		if ( ok )
			
			checkVal = $WFMain.WAPIPkg.ValidateTaskStatus( taskInfo )
	
			if ( !checkVal.OK )
				
				ok = False
				errMsg = checkVal.errMsg
				//This value sets the HTTP Error Code which will only be used for the SmartUI 
				retVal.statusCode = 409
				//For SmartUI we'll set a general error message (Security)  
				retVal.errMsgSmartUI = [WEBWORK_ERRMSG.TaskStatusErrorForSmartUI]
			end
		end
	
	
	
		// prepare work and start the task
	
		if ( ok )
			
			checkVal = $WFMain.WAPIPkg.StartTask( prgCtx, processId, subprocessId, taskId )
			if ( !checkVal.OK )
				
				ok = False
				errMsg = checkVal.errMsg
			else
	
	
	
				// keep in mind that the WAPI work
				// object has to be closed at the end! 
				work = checkVal.wapiWork
			end			
	
	
		end
	
		if ( ok )
	
			checkVal = ._CreateDataSection( prgCtx, work, request, taskInfo )
	
			if ( checkVal.ok )
	
				retVal.data =  checkVal.data
			else
	
				ok = FALSE
				errMsg = checkVal.errMsg
			end
	
	
	
		end
	
		if ( ok )
	
			checkVal = ._CreateForms( prgCtx, work, request, taskInfo )
	
			if ( checkVal.ok )
	
				retVal.infos = checkVal.infos
			else
	
				ok = FALSE
				errMsg = checkVal.errMsg
	
	
			end
				
		end
			
		// add task info (Type and subtype)
	
		if ( ok )
				
			checkVal = ._CreateTaskSection( prgCtx, work, request, taskInfo )
			if ( checkVal.ok )
	
	
				retVal.data.task  =  checkVal.data
			else
	
				ok = FALSE
				errMsg = checkVal.errMsg
			end
							
		end
		if ( ok )
	
	
	
	
			if ( IsFeature( taskInfo, "SubWorkTask_UserData" ) )
		
				Integer		pSignature		 = $WFPSignature
				Assoc		permData		 = taskInfo.SubWorkTask_UserData.PERMFLAGS
	
	
				//Set the authentication value 
	
				if ( IsDefined( permData ) )
		
					retVal.data.authentication = ( ( permData.PERMISSIONS & pSignature ) == pSignature )
		                        // TL MODIFICATIONS START  
					if (IsDefined(permData.CustomButtons) && Length(permData.CustomButtons) > 0)						
							
						retVal.data.custom_buttons = permData.CustomButtons
							
					end					
					// TL MODIFICATIONS ENDS
				end
		
			end
		end
	
		// As part of epic LPAD-127073 :
		// Added data required for document type in Attachment-centric view
	
		if ( ok && 
				IsFeature( taskInfo, 'SubWork_UserData' ) && 
				IsDefined( taskInfo.SubWork_UserData ) && 
				IsFeature( taskInfo.SubWork_UserData, reviewWFKey ) && 
				IsDefined( taskInfo.SubWork_UserData.( reviewWFKey ) ) )
	
			reviewWFData = taskInfo.SubWork_UserData.( reviewWFKey )
	
			if ( IsUndefined( reviewWFData.reviewType ) || 
					reviewWFData.reviewType == $XECMPFCC.ReviewUtils.ROLETYPE_UPLOAD_REVIEW )
				
				retVal.data.showDocumentTypeDropDown = TRUE
		
				if ( IsDefined( reviewWFData.wsId ) )
		
					retVal.data.workspaceId = reviewWFData.wsId
		
				end
		
				if ( IsDefined( reviewWFData.documentValidationRule ) )
		
					retVal.data.defaultDocType = reviewWFData.documentValidationRule.CDATAID
		
				end
		
				if ( IsDefined( reviewWFData.AssignedDocTypeMapping ) )
		
					for docID in Assoc.Keys( reviewWFData.AssignedDocTypeMapping )
		
						assignedDocTypeMapping.( docID ) = reviewWFData.AssignedDocTypeMapping.( docID ).CDATAID
		
					end
		
					retVal.data.assignedDocTypeMapping = assignedDocTypeMapping
		
				end
			end
	
		end
			
		//Get enableTopAlignedLabel Smart UI Setting
		if ( ok )
	
			checkVal = $LLConfig.ConfigPkg.Get( prgCtx, { 'Settings_Server_SmartView_TopAlignedLabel' }, FALSE, TRUE )
	
			if ( ( checkVal.ok == TRUE ) && 
					( IsDefined( checkVal.values ) ) )
	
				retVal.data.enableTopAlignedLabel = checkVal.values.Settings_Server_SmartView_TopAlignedLabel
	
			else
	
				ok = FALSE
				errMsg = checkVal.errMsg
	
			end
	
		end
	
		if ( ok )
	
			checkVal = $WFMain.WFUtils.GetAssignmentViewStatusForUser(
				prgCtx,
				envelope.process_id,
				envelope.subprocess_id,
				envelope.task_id,
				prgCtx.USession().fUserID )
	
			if ( checkVal.ok == TRUE )
	
				read = checkVal.viewFlag
	
			else
	
				ok = checkVal.ok
				errMsg = checkVal.errMsg
	
			end
	
		end
			
		if ( ok && read != TRUE )
	
			checkVal = $WFMain.WFUtils.setAssignmentReadStatusForUser(
				prgCtx,
				envelope.process_id,
				envelope.subprocess_id,
				envelope.task_id,
				prgCtx.USession().fUserID )
	
			if ( checkVal.ok != TRUE )
	
				ok = checkVal.ok
				errMsg = checkVal.errMsg
	
			end
	
		end
	
		// free the work object
	
		if ( IsDefined( work ) )
	
			WAPI.FreeWork( work )
	
		end
			
		retVal.ok = ok
		retVal.errMsg = errMsg
	
		return retVal
	end

end
