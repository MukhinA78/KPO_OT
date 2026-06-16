package KPOWFEXTENTION::WFCustomSteps

public Object CustomViewStepStandardTasks inherits WFMAIN::WFObjectTypes::WFTaskTypes::StandardTasks

	Boolean	fEnabled = true
	override	String	fTaskName = "KPO Custom view"
	override	Integer	fSubType = 50001
	override	Integer	fType = 50001
	
	override function void __Init()
		
		if (.fEnabled && IsDefined(.fType) && IsDefined(.fSubType))
			
			//	Register.
			$WFMain.WFTaskSubsystem.RegisterItem(this, {.fType, .fSubType})
			$WFMain.WFTaskSubsystem.RegisterItem(this, 'WFTT_' + .OSName)
			if (.fObjectFactory)
				$LLIAPI.ObjectFactorySubsystem.RegisterItem(this, {$FactoryTypeWFTaskType, {.fType, .fSubType}})
			end
		end
	end
	
	override function Dynamic GetPainterInfo(Object prgCtx, Record step, Dynamic context = Undefined)
		
		Dynamic retVal
		if (IsDefined(context))
			retVal = context.ID
		end
		return(retVal)
	end
	
	override function Void SetTaskDefaults(\
		Object prgCtx, \
		Record taskRec, \
		Dynamic context = Undefined)
		
		//Set values for the default information required by Livelink to
		//recognize the custom display step type. The fType and fSubType
		//values store unique integers that identify the step type.
		
		taskRec.TYPE = .fType
		taskRec.SUBTYPE = .fSubType
		taskRec.EXATTS = Assoc.CreateAssoc(Assoc.NotSetValue())
		taskRec.CUSTOMDATA = Assoc.CreateAssoc(Assoc.NotSetValue())
		taskRec.FLAGS = 0
		
		//Specify the name of the step and the performer ID associated
		//with the step. These values are displayed as default values on
		//the Custom Display Step Definition page when a custom display
		//step is edited for the first time.
		
		if (!IsDefined(context))
			taskRec.TITLE = Str.String(.fTaskName)
			taskRec.PERFORMERID = Undefined
		else
			taskRec.TITLE = context.NAME
			taskRec.PERFORMERID = context.ID
		end
		
		taskRec.EXATTS.GroupFlags = $WFMain.WFConst.kWFGroupStandard
		
		//If the creator of the workflow map chose a script from the
		//Script to run field on the Custom Display Step Definition page
		//for this step, set the script to run when the step is ready, by
		//default.
		
		taskRec.EXATTS.RunScript = 'ReadyCB'
	end
	
	override function Void SetTaskRecFromMapTask(\
		WAPIMAPTASK step, \
		Record r, \
		Record taskData)
		
		List cbInfo
		
		Dynamic data = step.pUserData
		Object const = $WFMain.WFConst
		Integer groupFlag = const.kWFGroupStandard
		
		//Convert the values stored in the WAPIMAPTASK to the
		//corresponding fields in the map definition step.
		
		r.TYPE = data.TYPE
		r.SUBTYPE = data.SUBTYPE
		r.USERFLAGS = data.PERMFLAGS
		r.SUBMAPID = step.pSubMapID
		r.PERFORMERID = taskData.WORK.SUBWORKTASK_PERFORMERID
		r.READYCB = step.pReadyCB
		
		//Remove the Done callback script.
		
		r.DONECB = step.pDoneCB
		r.DONECB = $WFMain.WFMapPkg.RemoveCBInfoType(r.DONECB, \
		const.kCBSetTaskDoneData)
		r.KILLCB = step.pKillCB
		
		//Remove the Performer callback script.
		
		r.PERFORMERCB = step.pPerformerCB
		r.PERFORMERCB = $WFMain.WFMapPkg.RemoveCBInfoType(\
		r.PERFORMERCB, const.kCBSetGrpStepPerformer)
		
		//If present, remove the callback script that assigns the
		//custom display step to the initiator of the workflow.
		
		r.PERFORMERCB = $WFMain.WFMapPkg.RemoveCBInfoType(\
		r.PERFORMERCB, const.kCBGetInitiator)
		r.CONDITIONCB = step.pConditionCB
		
		r.FORM = step.pForm
		r.PAINTER = step.pPainter
		r.STARTDATE = step.pStartDate
		r.DUEDURATION = step.pDueDuration
		r.DUEDATE = step.pDueDate
		r.DUETIME = step.pDueTime
		r.FLAGS = step.pFlags
		r.TITLE = taskData.WORK.SUBWORKTASK_TITLE
		r.DESCRIPTION = step.pDescription
		r.INSTRUCTIONS = step.pInstructions
		r.PRIORITY = step.pPriority
		
		//Walk through the Submap callback scripts and search for a
		//callback script that expands group members. If this type of
		//callback script is found, determine whether the callback script
		//expands the group and its subgroups or whether the callback
		//script expands only the first level of group members.
		
		r.SUBMAPIDCB = step.pSubMapIdCB
		for cbInfo in r.SUBMAPIDCB
			if (cbInfo[ 1 ] == const.kCBExpandGroup)
				groupFlag = cbInfo[ 2 ].Flag
				break
			end
		end
		
		//Remove the callback script that expands group members and store
		//the expand group flag value in the appropriate field of the
		//r. EXATTS Assoc.
		
		r.SUBMAPIDCB = $WFMain.WFMapPkg.RemoveCBInfoType(\
		r.SUBMAPIDCB, const.kCBExpandGroup)
		r.EXATTS = Assoc.CreateAssoc(Assoc.NotSetValue())
		r.EXATTS.GroupFlags = groupFlag
		
		//Remove the callback scripts that were added to the Step Becomes
		//Ready or Step Is Done workflow events.
		
		for cbInfo in r.DONECB
			if (cbInfo[ 1 ] == 500)
				r.EXATTS.CustTaskScript = cbInfo[ 2 ]
				r.DONECB = $WFMain.WFMapPkg.RemoveCBInfoType(r.DONECB, \
				500)
				break
			end	
		end
		
		for cbInfo in r.READYCB
			if (cbInfo[ 1 ] == 500)
				r.EXATTS.CustTaskScript = cbInfo[ 2 ]
				r.READYCB = $WFMain.WFMapPkg.RemoveCBInfoType(\
				r.READYCB, 500)
				break
			end
		end
	end
	
	script CreateReviewMapRec
		
		function Record CreateReviewMapRec(Object prgCtx, Record user, Integer groupFlags, Assoc taskData, RecArray packages)
			
			Boolean 	expandFlag
			Dynamic 	userRecords
			List 		fields
			Integer 	i
			Record 		r
			Record 		newTask
			String 		fieldName
			
			Integer 	taskID = 1
			Point 		pos = Point(100, 50)
			
			//Create a generic map record that contains all of the workflow
			//map information.
			
			Record 		mapRec = $WFMain.WFMapPkg.CreateMapRec()
			
			//Add a Start step and a User step to the workflow map
			//definition.
			
			AddNewTask(\
				prgCtx, \
				mapRec, \
				$WFMain.WFTaskSubsystem.GetItemByName('WFStartTask'), \
				Undefined, \
				Point(20, 50))
			
			//Determine whether this step is assigned to a group. If it is,
			//determine whether the step should be assigned to each member of
			//the group or to the group as a whole. If the step is assigned
			//to the group as a whole, the first group member to accept the
			//step is responsible for completing it.
			
			if ((user.TYPE != UAPI.USER) && (IsSet(groupFlags)) && (IsDefined(groupFlags)) && (groupFlags != $WFMain.WFConst.kWFGroupStandard))
			
				expandFlag = (groupFlags == $WFMain.WFConst.kWFGroupExpandFull)
				userRecords = $LLIAPI.UsersPkg.ExpandGroup(prgCtx, user, expandFlag)
				if (userRecords.OK)
					userRecords = userRecords.Members
				else
					userRecords = {user}
				end
			else
				userRecords = {user}
			end
			
			if (Length(userRecords) > 1)
				newTask = user
			else
				newTask = userRecords[ 1 ]
			end
			
			//Assign a custom display step to each workflow participant to
			//which the information must be sent for review.
			
			newTask = AddNewTask(\
				prgCtx, \
				mapRec, \
				$WFMain.WFTaskSubsystem.GetItemByname(\
				'CustomDisplay'), \
				newTask, \
				pos)
			
			//Set the Group Options value to Member Accept (standard).
			
			taskData.EXATTS.GroupFlags = $WFMain.WFConst.kWFGroupStandard
			
			//Copy the data fields from the original step to the new sub-
			//workflow step. The allows the Sub-workflow step to be able to
			//modify the data in the same way that the original step could
			//modify the data.
			
			fields = {'PAINTER', 'USERDATA'}
			
			for fieldName in Assoc.Keys(taskData)
				if (RecArray.IsColumn(newTask, fieldName) && !(Str.Upper(\
				fieldName) in fields))
					newTask.(fieldName) = taskData.(fieldName)
				end
			end
			
			newTask.PERFORMERID = userRecords[ 1 ].ID
			
			for i = 2 to Length(userRecords)
				
				newTask = $LLIAPI.RecArrayPkg.CopyRec(mapRec.TASKS[ 2 ])
				
				//Generate a new position for the next step.
				
				pos += Point(0, 75)
				
				newTask.PAINTER = {pos, newTask.PAINTER[ 2 ]}
				
				newTask.PERFORMERID = userRecords[ i ].ID
				
				RecArray.AddRecord(mapRec.TASKS, \
				RecArray.GetRecord(newTask))
			end
			
			//Add a link between the two tasks.
			
			for r in mapRec.TASKS
				if (taskID > 1)
					$WFMain.WFMapPkg.AddLinkRecord(\
						mapRec.TASKS, \
						mapRec.LINKS, \
						mapRec.TASKS[ 1 ], \
						mapRec.TASKS[ taskID ], \
						0)
				end
				taskID += 1
			end
			
			//Add the work package from the main workflow to the sub-
			//workflow.
			
			for r in packages
				RecArray.AddRecord(mapRec.WORK_PACKAGES, \
				RecArray.GetRecord(r))
			end
			return(mapRec)
		end
		
		function Record AddNewTask(\
			Object  prgCtx, \
			Record  mapRec , \
			Object 	taskType, \
			Dynamic context, \
			Point iconPos)
			
			Dynamic val
			Record taskRec
			
			//Add a new Record to the tasks RecArray.
			taskRec = $LLIAPI.RecArrayPkg.NewRecord(mapRec.TASKS)
			taskType.SetTaskDefaults(prgCtx, taskRec, context)
			val = taskType.GetPainterInfo(prgCtx, taskRec, context)
			taskRec.PAINTER = {iconPos, val}
			return(taskRec)
		end
	endscript
	
	override function Assoc ReadyTaskForInitiation(\
		Object			prgCtx,\
		Record			r,\
		RecArray		workPkg,\
		Assoc			taskIDs,\
		Assoc			workData)
		
		Assoc   retVal, userData
		Object  obj
		Record  d
		
		Object  pkgSubsystem = $WFMain.WFPackageSubsystem
		Object  wapiPkg = $WFMain.WAPIPkg
		
		retVal.OK = TRUE
		
		userData.PERMFLAGS = r.USERFLAGS
		
		r.USERDATA = userData
		
		r.TITLE = wapiPkg.ReplaceVariable(prgCtx, r.TITLE, workData)
		r.INSTRUCTIONS = wapiPkg.ReplaceVariable(prgCtx, r.INSTRUCTIONS, workData)
		r.DESCRIPTION = wapiPkg.ReplaceVariable(prgCtx, r.DESCRIPTION, workData)
		
		for d in workPkg
			
			obj = pkgSubsystem.GetItem({d.TYPE, d.SUBTYPE})
			
			if (IsDefined(obj))
				
				obj.ReplaceVariables(prgCtx, r, d.USERDATA, workData)
			end
		end
		
		return retVal
	end
end