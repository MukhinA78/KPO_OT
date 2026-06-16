package SAPDMWFEXTENSION

public object AgentTask inherits WFMAIN::WFObjectTypes::WFTaskTypes::StandardTasks

	override	Integer	fSubType = 10
	override	String	fTaskName = [SAPDMWFEXT_LABEL.AgentStep]
	override	Integer	fType = 1015


	// Return the data neccessary to display the step in
	// a visual environment.
	
	override function Dynamic GetPainterInfo( \
		Object		prgCtx, \
		Record		task, \
		Dynamic		context = Undefined )
		
		Dynamic		retVal
		
		
		if ( IsDefined( context ) )
			retVal = context.ID
		end
		
		return( retVal )
	end

	override script ReadyTaskForInitiation
	
		// Final chance to ready the information about the task that
		// will be stored in the WAPI tables.  Store the TYPE, SUBTYPE,
		// and USERFLAGS (permissions) fields in the USERDATA column.
		
		Function Assoc ReadyTaskForInitiation( \
			Object		prgCtx, \
			Record		r, \
			RecArray	workPkg, \
			Assoc		taskIDs, \
			Assoc		workData )
		
			
			Assoc		retVal
			Assoc		userData
			Object		obj
			Record		d
			
			Object		pkgSubsystem = $WFMain.WFPackageSubsystem
			Object		wapiPkg = $WFMain.WAPIPkg
			
			
			retVal.OK = True
			
			userData.PERMFLAGS = r.USERFLAGS
		
			r.USERDATA = userData
		
			r.TITLE = wapiPkg.ReplaceVariable( prgCtx, r.TITLE, workData )
			r.INSTRUCTIONS = wapiPkg.ReplaceVariable( prgCtx, r.INSTRUCTIONS, workData )
			r.DESCRIPTION = wapiPkg.ReplaceVariable( prgCtx, r.DESCRIPTION, workData )
			r.PERFORMERID = GetPerformerID(prgCtx)
			
			for d in workPkg
				obj = pkgSubsystem.GetItem( { d.TYPE, d.SUBTYPE } )
				
				if ( IsDefined( obj ) )
					obj.ReplaceVariables( prgCtx, r, d.USERDATA, workData )
				end
			end
		
			return( retVal )
		end
		
		Function Integer GetPerformerID(Object prgCtx)
			String value = $Sapdmutils.ParamUtils.GetSetting('AgentStepUserID')
			Integer userID
			
			if (Length(value) > 0)
				userID = Str.StringToInteger(value)
			else
				String userName = $Kernel.SystemPreferences.GetPref('sapdmwfextension', 'AgentStepUser', 'Admin')
				
				if (Length(userName) > 0)
					userID = $Sapdmutils.UserUtils.GetUserIDByName(userName, prgCtx)
				end
				
				if (IsDefined(userID) == FALSE)
					userID = -1
				end
			end
			
			return userID
		end
		
		
	
	endscript

	// Set the default data that must be there in order for the task
	// type to be recognized by the workflow system.  This is also where
	// you set any data that you wish to be stored for the task if it is
	// never edited.
	
	override function Void SetTaskDefaults( \
		Object		prgCtx, \
		Record		taskRec, \
		Dynamic		context = Undefined )
		
		taskRec.TYPE = .fType
		taskRec.SUBTYPE = .fSubType
		taskRec.TITLE = Str.String( .fTaskName )
		taskRec.FLAGS = 0
		taskRec.FORM = Assoc.CreateAssoc()
		taskRec.EXATTS = Assoc.CreateAssoc()
		taskRec.USERDATA = Assoc.CreateAssoc()
		taskRec.CUSTOMDATA = Assoc.CreateAssoc()
		
		taskRec.EXATTS.SAPDMAGENT = $Sapdmwfextension.AgentDataUtils.Create()
		
	end
	
	
	
	

	// This script is used to turn a workflow task back into
	// a map definition task. The data from the WAPIMAPTASK must be
	// transfered back into the correct fields in the map definition task.
	// This is necessary to modify workflows that are in execution.
	//
	// This must undo any of the changes that were done in the
	// ReadyTaskForInitiation script, because it will be called again
	// when you go to save the changes. If you do not undo what was done
	// then you will end up with possible duplicate data for the step.
	
	override function Void SetTaskRecFromMapTask( \
		WAPIMAPTASK	task, \
		Record		r, \
		Record		taskData )
		
		Dynamic		data = task.pUserData
		
		
		r.TYPE = task.pType
		
		r.SUBTYPE = task.pSubType
		
		r.USERFLAGS = data.PERMFLAGS
		Assoc.Delete( data, 'PermFlags' )	
		
		r.SUBMAPID = task.pSubMapID
		
		r.PERFORMERID = taskData.WORK.SUBWORKTASK_PERFORMERID
		
		r.READYCB = task.pReadyCB
		
		r.DONECB = task.pDoneCB
		
		r.KILLCB = task.pKillCB
		
		r.PERFORMERCB = task.pPerformerCB
		
		r.SUBMAPIDCB = task.pSubMapIdCB
		
		r.CONDITIONCB = task.pConditionCB
		
		r.FORM = task.pForm
		
		r.PAINTER = task.pPainter
		
		r.STARTDATE = task.pStartDate
		
		r.DUEDURATION = task.pDueDuration
		
		r.DUEDATE = task.pDueDate
		
		r.DUETIME = task.pDueTime
		
		r.FLAGS = task.pFlags
		
		r.TITLE = taskData.WORK.SUBWORKTASK_TITLE
		
		r.DESCRIPTION = task.pDescription
		
		r.INSTRUCTIONS = task.pInstructions
		
		r.PRIORITY = task.pPriority
		
		r.TASKID = task.pTaskID
		
		r.USERDATA = data
		
		r.EXATTS = Assoc.CreateAssoc()
		
	end

end
