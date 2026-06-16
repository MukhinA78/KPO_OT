package SAPDMWFEXTENSION

public object SapdmWFExtCallbackScripts inherits WFMAIN::CallbackEventScripts::GeneralCallbackScripts

	override	Boolean	fEnabled = false
	public		String	fSapdmAddTaskToStorage = 'SAPDM Insert new task in storage'
	public		String	fSapdmCalculateDueDate = 'SAPDM Calculate Due Date according to work time'
	public		String	fSapdmRefreshTitle = 'SAPDM Refresh task title'
	public		String	fSapdmSaveTaskResultToStorage = 'SAPDM Save task result to storage'


	script SapdmAddTaskToStorage
	
		Function Dynamic SapdmAddTaskToStorage(Object		prgCtx, \
									  	  WAPIWORK	    work, \
										  Integer		workID, \
										  Integer		subWorkID, \
										  Integer		taskID, \
										  Integer		returnSubWorkID, \
										  Integer		returnTaskID, \
										  Dynamic		extraData = Undefined )
			
			Assoc		retVal
			Object      dbConnect = prgCtx.fDbConnect
			CAPICONNECT	LLConnect = dbConnect.fConnection
			String      sqlStr = $Kernel.SystemPreferences.GetPref('sapdmwfextension', 'AddTaskToStorageSql', undefined) 
		
			if (IsDefined(sqlStr))
			
				Object  wSession = prgCtx.WSession()
				Dynamic taskData = wSession.LoadTaskStatus( workID, subWorkID, taskID )
				retVal.OK = TRUE
			
				if ( !IsError( taskData ) )
				
					if (IsExpandGroupStep(taskData[ 1 ].MAPTASK_USERDATA) == FALSE)
						retVal = GetTaskParams(prgCtx, work, workID, subWorkID, taskID, taskData[ 1 ].MAPTASK_FORM)
						
						if (retVal.OK)
							String locale = $Sapdmutils.UserUtils.GetLocale(prgCtx)
							String stepType = $Sapdmwfextension.SapdmViewUtils.GetStepType(taskData[ 1 ].MAPTASK_FORM)
							Dynamic result = CAPI.Exec(LLConnect, Str.Format(sqlStr, workID, subWorkID, taskID, stepType, locale, \
								 					   retVal.ObjectId, \
													   retVal.StorageGroupId))
							
							if (IsError(result))
								retVal = dbConnect.CheckError(result, TRUE)
							end
						else
							retVal.OK = False
							retVal.errMsg = Str.Format('Could not get StorageGroupId data (WorkID = %1, SubWorkID = %2, TaskID = %3.', workID, subWorkID, taskID)
							EchoError( retVal.errMsg )					
						end
					end
				else
					retVal.OK = False
					retVal.errMsg = Str.Format('Could not load task data (WorkID = %1, SubWorkID = %2, TaskID = %3.', workID, subWorkID, taskID)
					EchoError( retVal.errMsg )
				end	
		
			else
				retVal.OK = False
				retVal.errMsg = 'Could not find parameters AddTaskToStorage.'
				EchoError( retVal.errMsg )
		    end 
		    
			return( retVal )
		end
		
		function boolean IsExpandGroupStep(Assoc userData)
			Object const = $WFMain.WFConst
			
			if (IsDefined(userData))
				if ( IsDefined( userData.GroupFlags ) )
					if ( ( userData.GroupFlags != const.kWFGroupStandard ) && \
						 ( userData.GroupFlags != const.kWFGroupMaintain ) )
									
						return TRUE	
					end
				end
			end
			
			return FALSE
		end
		
		Function Assoc GetTaskParams(Object		prgCtx, \
									 WAPIWORK	    work, \
									 Integer		workID, \
									 Integer		subWorkID, \
									 Integer		taskID, \
									 Assoc 		form)
									  
			Assoc retVal = Assoc.CreateAssoc()
									  
			Assoc workData = ._GetWorkData(prgCtx, work, workID, subWorkID)
			
			if (!IsError( workData.WorkPackage ))
				retVal.StorageGroupId = ReplaceValue(prgCtx, workData, $Sapdmwfextension.SapdmViewUtils.GetStorageGroupId(form))  
				retVal.ObjectId = ReplaceValue(prgCtx, workData, $Sapdmwfextension.SapdmViewUtils.GetObjectId(form))
			
				retVal.OK = True
			else
				retVal.OK = False
				retVal.errMsg = Str.Format('Could not load work data (WorkID = %1, SubWorkID = %2, TaskID = %3.', workID, subWorkID, taskID)
				EchoError( retVal.errMsg )		
			end	
			
			return retVal	
		end
		
		Function ReplaceValue(Object prgCtx, Assoc workData, String value)
			if (Length(value) > 0)
				value = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, value, workData )
			end
			
			if (Length(value) == 0)			
				value = 'null'
			end
			
			return value
		end
	
	endscript

	script SapdmCalculateDueDate
	
		Function Dynamic SapdmCalculateDueDate(Object		prgCtx, \
									  	  WAPIWORK	    work, \
										  Integer		workID, \
										  Integer		subWorkID, \
										  Integer		taskID, \
										  Integer		returnSubWorkID, \
										  Integer		returnTaskID, \
										  Dynamic		extraData = Undefined )
			
			Assoc		retVal
			Object      dbConnect = prgCtx.fDbConnect
			CAPICONNECT	LLConnect = dbConnect.fConnection
			String      sqlStr = $Kernel.SystemPreferences.GetPref('sapdmwfextension', 'CalculateDueDateSql', undefined) 
		
			if (IsDefined(sqlStr))
				
				Object  wSession = prgCtx.WSession()
				Dynamic taskData = wSession.LoadTaskStatus( workID, subWorkID, taskID )
				
				if ( !IsError( taskData ) )		
			
					retVal = GetDuration(prgCtx, work, workID, subWorkID, taskID, taskData[ 1 ].MAPTASK_FORM)
					
					if (retVal.OK)
						Dynamic result = CAPI.Exec(LLConnect, Str.Format(sqlStr, workID, subWorkID, taskID, retVal.Duration, retVal.DueDateUtc))
						
						if (IsError(result))
							retVal = dbConnect.CheckError(result, TRUE)
						else
							retVal.OK = TRUE
						end
					else
						retVal.OK = False
						retVal.errMsg = Str.Format('Could not get Duration data (WorkID = %1, SubWorkID = %2, TaskID = %3.', workID, subWorkID, taskID)
						EchoError( retVal.errMsg )						
					end
				else
					retVal.OK = False
					retVal.errMsg = Str.Format('Could not load task data (WorkID = %1, SubWorkID = %2, TaskID = %3.', workID, subWorkID, taskID)
					EchoError( retVal.errMsg )			
				end
			else
				retVal.OK = false
				retVal.errMsg = 'Could not find parameters CalculateDueDateSql.'
				EchoError( retVal.errMsg )
		    end 
		    
			return( retVal )
		end
		
		Function Assoc GetDuration(Object		prgCtx, \
								   WAPIWORK	    work, \
								   Integer		workID, \
								   Integer		subWorkID, \
								   Integer		taskID, \
								   Assoc 		form)
									  
			Assoc retVal = Assoc.CreateAssoc()
									  
			Assoc workData = ._GetWorkData(prgCtx, work, workID, subWorkID)
			
			if (!IsError( workData.WorkPackage ))
				retVal.Duration = 0
				String duration = $Sapdmwfextension.SapdmViewUtils.GetDuration(form)
			
				if (Length(duration) > 0)
					duration = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, duration, workData )
					
					if (Length(duration) > 0)			
						retVal.Duration = Str.StringToInteger(duration)
					end
				end
		
				retVal.dueDateUtc = ''	
				String dueDateUtc = $Sapdmwfextension.SapdmViewUtils.GetDueDateUtc(form)
			
				if (Length(dueDateUtc) > 0)
					retVal.dueDateUtc = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, dueDateUtc, workData )
				end		
				
				retVal.OK = True
			else
				retVal.OK = False
				retVal.errMsg = Str.Format('Could not load work data (WorkID = %1, SubWorkID = %2, TaskID = %3.', workID, subWorkID, taskID)
				EchoError( retVal.errMsg )		
			end	
			
			return retVal	
		end
	
	endscript

	public function Dynamic SapdmRefreshTitle(Object		prgCtx, \
								  WAPIWORK	    work, \
								  Integer		workID, \
								  Integer		subWorkID, \
								  Integer		taskID, \
								  Integer		returnSubWorkID, \
								  Integer		returnTaskID, \
								  Dynamic		extraData = Undefined )
	
		Assoc	retVal	
		Object  wSession = prgCtx.WSession()
	
		Dynamic taskData = wSession.LoadTaskStatus( workID, subWorkID, taskID )
			
		if ( !IsError( taskData ) )
			Assoc workData = ._GetWorkData(prgCtx, work, workID, subWorkID)
			
			if (!IsError( workData.WorkPackage ))
			
				String taskTitle = $Sapdmwfextension.SapdmViewUtils.GetTaskTitle(taskData[ 1 ].MAPTASK_FORM)
				if (Length(taskTitle) > 0)
					taskTitle = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, taskTitle, workData )
					
					WAPIWORK workUpdate = wSession.AllocWork()
					Boolean ok = wSession.CheckRetVal(WAPI.UpdateTaskAttribute(workUpdate, workID, subWorkID, taskID, WAPI.SUBWORKTASK_TITLE, taskTitle ))
					WAPI.FreeWork( workUpdate )
					
					if (ok == FALSE)
						retVal.OK = False
						retVal.errMsg = Str.Format('Could not update task title (WorkID = %1, SubWorkID = %2, TaskID = %3.', workID, subWorkID, taskID)
						EchoError( retVal.errMsg )						
					end
				end
			else
				retVal.OK = False
				retVal.errMsg = Str.Format('Could not load work data (WorkID = %1, SubWorkID = %2, TaskID = %3.', workID, subWorkID, taskID)
				EchoError( retVal.errMsg )		
			end
			
		else
			retVal.OK = False
			retVal.errMsg = Str.Format('Could not load task data (WorkID = %1, SubWorkID = %2, TaskID = %3.', workID, subWorkID, taskID)
			EchoError( retVal.errMsg )
		end	
		return undefined
	end

	script SapdmSaveTaskResultToStorage
	
		Function Dynamic SapdmSaveTaskResultToStorage(Object		prgCtx, \
									  	  WAPIWORK	    work, \
										  Integer		workID, \
										  Integer		subWorkID, \
										  Integer		taskID, \
										  Integer		returnSubWorkID, \
										  Integer		returnTaskID, \
										  Dynamic		extraData = Undefined )
			
			Assoc		retVal
			Object      dbConnect = prgCtx.fDbConnect
			CAPICONNECT	LLConnect = dbConnect.fConnection
			String      sqlStr = $Kernel.SystemPreferences.GetPref('sapdmwfextension', 'SaveTaskResultToStorageSql', undefined) 
		
			if (IsDefined(sqlStr))
				String disposition = GetDisposition(prgCtx, subWorkID, taskID)
			
				Dynamic result = CAPI.Exec(LLConnect, Str.Format(sqlStr, workID, subWorkID, taskID, disposition))
				
				if (IsError(result))
					retVal = dbConnect.CheckError(result, TRUE)
				else
					retVal.OK = TRUE
				end
			else
				retVal.OK = false
				retVal.errMsg = 'Could not find parameters CalculateDueDateSql.'
				EchoError( retVal.errMsg )
		    end 
		    
			return( retVal )
		end
		
		Function String GetDisposition(Object prgCtx, Integer subWorkID, Integer taskID)
			RecArray disposition = $WFMain.WAPIPkg.GetDispositionData(prgCtx, subWorkID, taskID)
			
			if ( IsDefined( disposition ) && Length( disposition ) )
				return $LLIAPI.FormatPkg.ValToString( disposition[ 1 ].VALUE )
			end
			
			return 'SendOn'
		end
	
	endscript

	private function Assoc _GetWorkData(Object		prgCtx,\ 
							   WAPIWORK	    work, \
	 						   Integer		workID, \
							   Integer		subWorkID)
							   
		Assoc	workData = Assoc.CreateAssoc()
		
		workData.WorkPackage = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		workData.WorkID = workID
		workData.SubWorkID = workID
		
		return workData
	end

end
