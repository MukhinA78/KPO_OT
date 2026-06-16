package KPOWFEXTENTION::WFCustomSteps

public Object CustomViewStepWFPWFTask inherits WEBWFP::WFTask::UserGroup
	
	override	Integer	fSubType = 50001
	override	Integer	fType = 50001
	
	override Script GetMapData
		
		function Assoc GetMapData(\
			Object		prgCtx,\
			Integer		mapID,\
			Integer		taskID,\
			Record		mapRec,\
			Record		request)
			
			Assoc a, condInfo, evalData, expr, paneData, performerInfo, retVal, status, tabPaneInfo
			Dynamic tmp
			Integer whichTab
			List dataTypeInfo, exprTypes
			Object obj
			Record p
			String label, name, gif
			
			Boolean isAdvanced = FALSE, knownUser = FALSE
			Integer cacheID = 0
			Integer i = 1, truncLen = $WFMain.WFConst.kWFTruncLen
			Object cbSubsystem = $WebLL.ExpBuilderSubsystem.GetItem({ 1, 2 })
			Object wfConst = $WFMain.WFConst
			Record taskInfo = mapRec.TASKS[ taskID ]
			String objName = .OSName
			String title = taskInfo.TITLE
			Boolean displaySmartView = FALSE
			
			if (Length(title) > truncLen)
				
				title = Str.Format([WebWork_HTMLLabel.TruncateTitle_], title[ : truncLen ])
			end
			
			whichTab = (RecArray.IsColumn(request, 'PaneIndex')) ? Str.StringToInteger(request.PaneIndex) : 1
			
			retVal.HTMLFile = "commonedittask.html"
				retVal.ModuleName = 'webwfp'
			
			retVal.Data = Assoc.CreateAssoc()
			retVal.Data.MapID = mapID
			retVal.Data.TaskID = taskID
			retVal.Data.NextURL = request.NextURL
			
			// Use the new HTML infrastructure but only request the header information
			
			Assoc guiInfo = $WebWork.WFPkg.GetGUIComponents(\
				UNDEFINED,\
				UNDEFINED,\
				"PAINT",\
				$WebWork.WFPkg.GetMapName(prgCtx, mapID, mapRec),\
				"",\
				"",\
				UNDEFINED,\
				TRUE)
			
			retVal.Data.HeaderArgs = guiInfo.headerArg
			retVal.Data.HeaderArgs.Gif = $Kernel.ModuleSubsystem.GetItem('webwork').SupportPrefix() + .fTaskGif
			retVal.Data.HeaderArgs.NameLabel = retVal.Data.HeaderArgs.Name + ':'
			retVal.Data.HeaderArgs.Name = title
			
			retVal.Data.HeaderLabel = [WebWFP_HTMLLabel.StartStepDefinition]
			
			// Set up the tab info for the first tab
			
			tmp = Assoc.CreateAssoc()
			tmp.Label = [WebWork_HTMLLabel.General]
			tmp.URL = $WebWork.WFPkg.SetPaneIndexArg($WebDSP.HTMLPkg.ArgsToURL(request), i)
			tmp.HelpKey = objName
			tmp.Active = FALSE
			
			tabPaneInfo.TabList = { tmp }
			
			a = Assoc.CreateAssoc()
			a.TaskInfo = taskInfo
			a.MapID = mapID
			a.TaskID = taskID - 1
			a.NextURL = request.NextURL
			
			gif = 'guy.gif'
			
			if (IsDefined(taskInfo.PERFORMERID))
				
				if (taskInfo.PERFORMERID == -1)
					
					if (IsDefined(taskInfo.ExAtts.LL_Role))
						
						knownUser = TRUE
						name = Str.Format('<%1>', taskInfo.ExAtts.LL_Role)
					end
				else
					
					tmp = UAPI.GetByID(prgCtx.USession().fSession, taskInfo.PERFORMERID)
					
					if (!IsError(tmp))
						
						knownUser = TRUE
						name = tmp[ 1 ].NAME
						
						if (tmp[ 1 ].TYPE != UAPI.USER)
							
							gif = '2-guys.gif'
						end
					end
				end
			end

			if (IsFeature(taskInfo.EXATTS.PerformerData, 'Type') && IsDefined(taskInfo.EXATTS.PerformerData.Type))
				
				if (taskInfo.EXATTS.PerformerData.Type == wfConst.kAdvEval)
					
					name = [WebWFP_HTMLLabel.Expressions]
					isAdvanced = TRUE
				elseif (taskInfo.EXATTS.PerformerData.Type == wfConst.kAdvSameUser)
					
					name = [WebWFP_HTMLLabel.AssigneeFromPriorStep]
					isAdvanced = TRUE
				elseif (taskInfo.EXATTS.PerformerData.Type == wfConst.kAdvMulti)
					
					name = [WebWFP_HTMLLabel.MultipleUsersGroups]
					isAdvanced = TRUE
				elseif (taskInfo.EXATTS.PerformerData.Type == wfConst.kAdvUserChooses)
					
					name = [WebWFP_HTMLLabel.AssigneeFromData]
					isAdvanced = TRUE
				end
			end
			
			if (gif == '2-guys.gif')
				
				a.Gif = '16group.gif'
				a.TypeLabel = [WebWFP_Label.GroupStep]
				label = [WebWFP_HTMLLabel.GroupStepDefinition]
			else
				
				a.Gif = '16user.gif'
				a.TypeLabel = [WebWFP_Label.UserStep]
				label = [WebWFP_HTMLLabel.UserStepDefinition]
			end
			
			performerInfo.Name = name
			performerInfo.Gif = gif
			performerInfo.KnownUser = knownUser
			performerInfo.ID = taskInfo.PERFORMERID
			
			a.PerformerInfo = performerInfo
			
			tmp = Assoc.CreateAssoc()
			//tmp.ModuleName = 'webwfp'
			//tmp.HTMLFile = 't_user.html'
			tmp.ModuleName = 'kpowfextention'
			tmp.HTMLFile = 'wfcustomsteps\customview\t_general.html'
			tmp.Data = a
			
			retVal.Data.HeaderLabel = label
			
			tmp.type = 1
			tmp.subtype = 0
			tmp.pkgName = [WebWork_HTMLLabel.General]
			
			tabPaneInfo.PaneList = { tmp }
			
			if (!IsFeature(taskInfo, 'Active') || !taskInfo.Active)
				
				// Add the assignee tab
				
				i += 1
				
				tmp = Assoc.CreateAssoc()
				tmp.Label = [WebWFP_HTMLLabel.Assignees]
				tmp.URL = $WebWork.WFPkg.SetPaneIndexArg($WebDSP.HTMLPkg.ArgsToURL(request), i)
				tmp.HelpKey = objName + "." + 'Assignees' // do not XLATE
				tmp.Active = FALSE
				
				tabPaneInfo.TabList = { @tabPaneInfo.TabList, tmp }
				
				a = Assoc.CreateAssoc()
				a.TaskInfo = taskInfo
				a.PerformerInfo = performerInfo
				a.MapID = mapID
				a.TaskID = taskID
				
				if (whichTab == i)
					
					if (isAdvanced)
						
						performerInfo.Name = ''
					end
					
					if (IsFeature(request, 'cacheID') && (request.cacheID != 0))
						
						cacheID = Str.StringToInteger(request.cacheID)
						status = $LLIApi.CacheUtil.Load(prgCtx, cacheID)
						
						if (status.OK)
							
							taskInfo = status.ObjectValue
							a.TaskInfo = taskInfo
						end
					end
					
					a.StepInfo = GetPerformerSteps(prgCtx, mapRec, taskID)
					a.cacheID = cacheID
					
					// Get any data from work package data types
					
					for p in mapRec.WORK_PACKAGES
						
						obj = $WebWFP.WFPackageSubsystem.GetItem({ p.TYPE, p.SUBTYPE })
						
						if (IsDefined(obj) && IsDefined(p.USERDATA))
							
							tmp = obj.GetChoosePerformerInfo(prgCtx, p.USERDATA)
							
							if (IsDefined(tmp))
								
								dataTypeInfo = { @dataTypeInfo, tmp }
							end
						end
					end
					
					a.DataTypeInfo = dataTypeInfo
					
					// Setup the data for the evaluate section
					
					if (IsDefined(taskInfo.EXATTS.PerformerData) && \
							(taskInfo.EXATTS.PerformerData.Type == $WFMain.WFConst.kAdvEval))
						
						evalData = taskInfo.EXATTS.PerformerData.Data
					end
					
					if (!IsDefined(evalData.Expressions) || !Length(evalData.Expressions))
						
						expr.ExpressionText = [WebWFP_Label.UndefinedExpression]
						expr.PerformerInfo = Assoc.CreateAssoc()
						
						evalData.Expressions = { expr }
					else
						
						condInfo = $WFMain.WFMapPkg.GetAllConditionalInfo(prgCtx, mapRec)
						
						exprTypes = cbSubsystem._GetExprTypes(condInfo)
						
						for expr in evalData.Expressions
							
							if (IsDefined(expr.ExpressionData))
								
								expr.ExpressionText = cbSubsystem.GenerateExprText(
														prgCtx,
														exprTypes,
														expr.ExpressionData).ExpressionText
							else
								
								expr.ExpressionText = [WebWFP_Label.UndefinedExpression]
							end
						end
					end
					
					evalData.DefaultPerformerInfo = Assoc.CreateAssoc()
					
					if (IsDefined(evalData.DefaultID))
						
						name = ''
						
						if (evalData.DefaultID == -1)
							
							name = evalData.DefaultName
						elseif (evalData.DefaultID == 0)
							
							name = [WebWFP_Label.Initiator]
						else
						
							tmp = UAPI.GetByID(prgCtx.USession().fSession, evalData.DefaultID)
							
							if (!IsError(tmp))
								
								name = tmp[ 1 ].NAME
							else
								
								evalData.DefaultID = Undefined
							end
						end
						
						evalData.DefaultPerformerInfo.ID = evalData.DefaultID
						evalData.DefaultPerformerInfo.Name = name
					end

					a.EvalData = evalData
				end
				
				tmp = Assoc.CreateAssoc()
				tmp.ModuleName = 'webwfp'
				tmp.HTMLFile = 't_assign.html'
				tmp.Data = a
				
				tabPaneInfo.PaneList = { @tabPaneInfo.PaneList, tmp }
			end
			
			// Add the permissions tab
			
			i += 1
			
			tmp = Assoc.CreateAssoc()
			tmp.Label = [WebWFP_Label.Permissions]
			tmp.URL = $WebWork.WFPkg.SetPaneIndexArg($WebDSP.HTMLPkg.ArgsToURL(request), i)
			tmp.HelpKey = objName + "." + 'Permissions' // do not XLATE
			tmp.Active = FALSE
			
			tabPaneInfo.TabList = { @tabPaneInfo.TabList, tmp }
			
			a = Assoc.CreateAssoc()
			a.Permissions = taskInfo.USERFLAGS
			a.TaskInfo = taskInfo
			a.HideGroupOption = FALSE
			
			tmp = Assoc.CreateAssoc()
			tmp.ModuleName = 'webwfp'
			tmp.HTMLFile = 't_perms.html'
			tmp.Data = a
			
			tabPaneInfo.PaneList = { @tabPaneInfo.PaneList, tmp }
			
			//If SmartView selected set variable to true
			
			if (IsFeature(taskInfo, "USERFLAGS") && IsFeature(taskInfo.USERFLAGS, "SmartView"))
				
				displaySmartView = TRUE
			end
			
			//If SmartView Attachment View selected set variable to true
			
			if (IsFeature(taskInfo, "USERFLAGS") && IsFeature(taskInfo.USERFLAGS, "SmartViewAttachmentsView"))
				
				displaySmartView = TRUE
			end
			
			// Add the SmartView tab only when the smartview is selected
			
			if (displaySmartView == TRUE)
				
				i += 1
				
				tmp = Assoc.CreateAssoc()
				tmp.Label = [WEBWFP_LABEL.SmartViewTab]
				tmp.URL = $WebWork.WFPkg.SetPaneIndexArg($WebDSP.HTMLPkg.ArgsToURL(request), i)
				tmp.HelpKey = objName + "." + 'SmartView' // do not XLATE
				tmp.Active = FALSE
				
				tabPaneInfo.TabList = { @tabPaneInfo.TabList, tmp }
				
				a = Assoc.CreateAssoc()
				a.attributes = .GetAllSmartViewFieldsForSelect(prgCtx, mapRec, objName)
				a.forms = .GetSmartViewForms(prgCtx, mapRec, taskID)
				a.taskInfo = taskInfo
				a.HideGroupOption = TRUE
				
				tmp = Assoc.CreateAssoc()
				tmp.ModuleName = 'webwfp'
				tmp.HTMLFile = 't_smartview.html'
				tmp.Data = a
				
				tabPaneInfo.PaneList = { @tabPaneInfo.PaneList, tmp }
			end
			
			// Setup any data type information
			
			i += 1
			
			for p in mapRec.WORK_PACKAGES
				
				obj = $WebWFP.WFPackageSubsystem.GetItem({ p.TYPE, p.SUBTYPE })
				
				if (IsDefined(obj) && IsDefined(p.USERDATA))
					
					a = obj.GetTabInfo(prgCtx, request, p.USERDATA, i)
					a.Active = FALSE
					
					if IsDefined(a.HelpKey)
						
						a.HelpKey = objName + "." + a.HelpKey
					else
						
						a.HelpKey = objName
					end
					
					paneData = obj.GetMapData(prgCtx, taskInfo, p.USERDATA)
					
					if (IsDefined(paneData))
						
						paneData.type = p.TYPE
						paneData.subtype = p.SUBTYPE
						paneData.pkgName = a.Label
						//for packages which are fIsSmartViewFormAble = true, when smartView is active, the tab isn't displayed
						
						if ((displaySmartView == FALSE) || !(obj.GetDataTypeObj().fIsSmartViewFormAble))
							
							tabPaneInfo.TabList = { @tabPaneInfo.TabList, a }
							tabPaneInfo.PaneList = { @tabPaneInfo.PaneList, paneData }
							//only those which are displayed increase the paneIndex
							i += 1
						else
							
							//But for the package list of the single view the Attribute and the froms pkg is necessary
							
							if IsUndefined(tabPaneInfo.InvisiblePaneList)
								
								tabPaneInfo.InvisiblePaneList = { paneData }
							else
								
								tabPaneInfo.InvisiblePaneList = { @tabPaneInfo.InvisiblePaneList, paneData }
							end
						end
					end
				end
			end
			
			i = Length(tabPaneInfo.TabList) + 1
			
			//
			// Display any event trigger scripts if applicable
			//
			
			Assoc       eventInfo
			
			List        fields = { 'PERFORMERCB', 'READYCB', 'BEFORESENDCB', 'DONECB' }
			List        events = { [WebWFP_HTMLLabel.AssignStepPerformer],\
									 [WebWFP_HTMLLabel.StepBecomesReady],\
									 [WebWFP_HTMLLabel.BeforeSendStep],\
									 [WebWFP_HTMLLabel.StepIsDone] }
			
			eventInfo.Events = events
			eventInfo.FieldNames = fields
			
			eventInfo = $WFMain.WFMapPkg.GetValidEvents(prgCtx, eventInfo)
			
			if (eventInfo.NumberOfEvents > 0)
				
				tmp = Assoc.CreateAssoc()
				tmp.Label = [WebWFP_HTMLLabel.EventScripts]
				tmp.URL = $WebWork.WFPkg.SetPaneIndexArg($WebDSP.HTMLPkg.ArgsToURL(request), i)
				tmp.HelpKey = objName + "." + 'EventScripts' // do not XLATE
				tmp.Active = FALSE
				
				tabPaneInfo.TabList = { @tabPaneInfo.TabList, tmp }
				
				a = Assoc.CreateAssoc()
				
				a.EventInfo = eventInfo
				a.DataRec = taskInfo
				
				if (whichTab == i)
					
					a.MultiData = $WebWFP.WFPkg.GetEventData(prgCtx, taskInfo, fields, request)
				end
				
				tmp = Assoc.CreateAssoc()
				tmp.ModuleName = 'webwfp'
				tmp.HTMLFile = 't_events.html'
				tmp.Data = a
				
				tabPaneInfo.PaneList = { @tabPaneInfo.PaneList, tmp }
			end
			
			// Store the pane information in the data Assoc
			
			if (!IsDefined(whichTab) || (whichTab < 2) || (whichTab > Length(tabPaneInfo.TabList)))
				
				whichTab = 1
			end
			
			tabPaneInfo.TabList[ whichTab ].Active = TRUE
			
			retVal.Data.TabInfo = tabPaneInfo
			retVal.Data.Tab = whichTab
			
			retVal.Data.LocationGIF = $Kernel.ModuleSubsystem.GetItem('kpowfextention').SupportPrefix() + .fSmallGif
			retVal.Data.LocationAltImage = [WebWFP_AltTag.StepUser]
			
			return(retVal)
		end
		
		function List GetPerformerSteps(\
			Object		prgCtx,\
			Record		mapRec,\
			Integer		taskID)
			
			Assoc knownTasks
			Boolean canSetPerformer
			Dynamic tmp
			List retVal
			Object obj
			Record task
			String key
			
			Integer i = 0
			Object taskSubSystem = $WebWork.WFTaskSubsystem
			RecArray array = RecArray.Create({ 'Title', 'Value' })
			
			for task in mapRec.TASKS
				
				i += 1
				
				if (i != taskID)
					
					key = Str.Format('%1_%2', task.TYPE, task.SUBTYPE)
					
					// If the task type is not known, add it to the assoc of known task types
					
					if (!IsDefined(knownTasks.(key)))
						
						knownTasks.(key) = Assoc.CreateAssoc()
						canSetPerformer = FALSE
						obj = taskSubSystem.GetItem({ task.TYPE, task.SUBTYPE })
						
						if (IsDefined(obj))
							
							canSetPerformer = obj.fSelectPerformer
						end
						knownTasks.(key).HasPerformer = canSetPerformer
					end
					
					if (knownTasks.(key).HasPerformer)
						
						tmp = Assoc.CreateAssoc()
						tmp.TaskID = task.TASKID
						tmp.TaskName = task.TITLE
						
						retVal = { @retVal, tmp }
					end
				end
			end
			
			// Now sort the tasks by name
			
			for tmp in retVal
				
				RecArray.AddRecord(array, { tmp.TaskName, tmp })
			end
			
			RecArray.Sort(array, 'Title')
			
			retVal = {}
			
			for tmp in array
				
				retVal = { @retVal, tmp.Value }
			end
			
			// TL MODIFICATIONS START  
			//string test = "test"
			// TL MODIFICATIONS ENDS
			
			return(retVal)
		end
	endscript
		
	override function Assoc PutMapData(\
		Object		prgCtx,\
		Record		mapRec,\
		Record		taskInfo,\
		Record		r)
		
		Assoc paneData, retVal, dispsLocalized
		Integer defaultDispo, duration, flags, i, len
		List dispositions, emptyDispos, systemLanguages, newPkgList = {}
		Object obj
		Real time
		Record p
		String userName, strSystemLanguage
		
		Integer count = 0
		Integer permPane = 3
		Integer generalPane = 1
		Integer smartViewTab = 4
		Boolean displaySmartView = FALSE
		
		// in the case of modify the Assignees tab is missing, so that the others have an index - 1
		
		if (IsFeature(taskInfo, 'Active') && taskInfo.Active)
			
			permPane -= 1
			smartViewTab -= 1
		end
		
		//
		// All we need to do here is massage the fields of
		// r into taskInfo... Sometimes we need to convert
		// a string to a date, but pretty simple really.
		//
		retVal.OK = TRUE
		
		if (r.PaneIndex < permPane)
			
			//
			// Save the step name
			//
			
			if (RecArray.IsColumn(r, 'Title'))
				
				taskInfo.Title = $LLIAPI.FormatPkg.ValToString(r.title)
			end
			
			//
			// Save the start date
			//
			
			if (RecArray.IsColumn(r, 'StartDate'))
				
				taskInfo.StartDate = ._CrackDate(r.StartDate)
			end
			
			// Save the priority
			//
			//
			
			if (RecArray.IsColumn(r, 'Priority'))
				
				taskInfo.Priority = Str.StringToInteger(r.Priority)
			end
			
			//
			// Save the instructions
			//
			
			if (RecArray.IsColumn(r, 'Instructions'))
				
				taskInfo.Instructions = $LLIAPI.FormatPkg.ValToString(r.Instructions)
			end
			
			//
			// Save the TaskUrlAddress
			//
			
			if (RecArray.IsColumn(r, 'TaskUrlAddress'))
				taskInfo.ExAtts.TaskUrlAddress = r.TaskUrlAddress
			end
			
			//
			// recalc due dates and background send on flags are only on the General Pane
			//
			
			if (r.PaneIndex == generalPane)
				
				//
				// Save the recalc due dates flag
				//
				
				if (RecArray.IsColumn(r, 'Recalc'))
					
					taskInfo.Flags |= WAPI.MAPTASK_FLAG_RECALCULATE
				else
					
					if ((taskInfo.Flags & WAPI.MAPTASK_FLAG_RECALCULATE) == WAPI.MAPTASK_FLAG_RECALCULATE)
						
						taskInfo.Flags ^= WAPI.MAPTASK_FLAG_RECALCULATE
					end
				end
				
				//
				// Save the background send on flag
				//
				
				if (RecArray.IsColumn(r, 'Bkgnsendon'))
					
					taskInfo.Flags |= WAPI.MAPTASK_FLAG_BKGNSENDON
				else
					
					if ((taskInfo.Flags & WAPI.MAPTASK_FLAG_BKGNSENDON) == WAPI.MAPTASK_FLAG_BKGNSENDON)
						
						taskInfo.Flags ^= WAPI.MAPTASK_FLAG_BKGNSENDON
					end
				end
				
				//
				// Save the email enablement setting
				//
				
				if (RecArray.IsColumn(r, 'EnableEmail'))
					
					taskInfo.EXATTS.EnableEmail = TRUE
					taskInfo.Flags |= WAPI.MAPTASK_FLAG_EMAILENABLED
				else
					
					taskInfo.EXATTS.EnableEmail = FALSE
					
					if ((taskInfo.Flags & WAPI.MAPTASK_FLAG_EMAILENABLED) == WAPI.MAPTASK_FLAG_EMAILENABLED)
						
						taskInfo.Flags ^= WAPI.MAPTASK_FLAG_EMAILENABLED
					end
				end
				
				//
				// Save the single-view setting
				//
				
				if (RecArray.IsColumn(r, 'DisplayView') && r.DisplayView && r.DisplayView == 'SingleView')
					
					if (! (IsFeature(taskInfo, "USERFLAGS") && Isdefined(taskInfo.USERFLAGS)))
						
						taskInfo.USERFLAGS = Assoc.CreateAssoc()
					end
					
					if (RecArray.IsColumn(r, 'pkgSelected_list'))
						
						// use r.pkgSelected_list first then r.pkgSelected
						newPkgList = r.pkgSelected_list
					elseif (RecArray.IsColumn(r, 'pkgSelected'))

						newPkgList = { r.pkgSelected }
					end
					
					if (Length(newPkgList) == Length(taskInfo.USERFLAGS.PackageList))
						
						for i = 1 to Length(newPkgList)
							
							if (newPkgList[ i ] != taskInfo.USERFLAGS.PackageList[ i ])
								
								Assoc.Delete(taskInfo.USERFLAGS, "PackageListInherit")
								break;
							end
						end
					else
						
						// Remove the map-level inheritance flag
						Assoc.Delete(taskInfo.USERFLAGS, "PackageListInherit")
					end
					
					taskInfo.USERFLAGS.PackageList = newPkgList
				else

					if (IsFeature(taskInfo, "USERFLAGS") && Isdefined(taskInfo.USERFLAGS))
						
						Assoc.Delete(taskInfo.USERFLAGS, "PackageList")
						// Remove the map-level inheritance flag as well
						Assoc.Delete(taskInfo.USERFLAGS, "PackageListInherit")
					end
				end
				
				//
				// Save the smart view setting
				//
				
				if (RecArray.IsColumn(r, 'DisplayView') && r.DisplayView && r.DisplayView == "SmartView")
					
					if (! (IsFeature(taskInfo, "USERFLAGS") && Isdefined(taskInfo.USERFLAGS)))
						
						taskInfo.USERFLAGS = Assoc.CreateAssoc()
					end
					
					taskInfo.USERFLAGS.SmartView = TRUE
					
					// reset the attribute settings: LPAD-53750
					
					if (IsFeature(taskInfo.Form, "NONEDITABLE_ATTRIBS"))
						
						taskInfo.Form.NONEDITABLE_ATTRIBS = {}
					end
					
					if (IsFeature(taskInfo.Form, "REQUIRED_ATTRIBS"))
						
						taskInfo.Form.REQUIRED_ATTRIBS = {}
					end
					
					if (IsFeature(taskInfo.Form, "VISIBLE_ATTRIBS"))
						
						taskInfo.Form.VISIBLE_ATTRIBS = {}
					end
				else
					
					if (IsFeature(taskInfo, "USERFLAGS") && Isdefined(taskInfo.USERFLAGS) && IsFeature(taskInfo.USERFLAGS, "SmartView") && Isdefined(taskInfo.USERFLAGS))
						
						Assoc.Delete(taskInfo.USERFLAGS, "SmartView")
					end
				end
				
				//
				// Save the smart view attachments view setting
				//
				
				if (RecArray.IsColumn(r, 'DisplayView') && r.DisplayView == "SmartViewAttachmentsView")
					
					if (! (IsFeature(taskInfo, "USERFLAGS") && Isdefined(taskInfo.USERFLAGS)))
						
						taskInfo.USERFLAGS = Assoc.CreateAssoc()
					end
					
					taskInfo.USERFLAGS.SmartViewAttachmentsView = TRUE
					
					// reset the attribute settings: LPAD-53750
					
					if (IsFeature(taskInfo.Form, "NONEDITABLE_ATTRIBS"))
						
						taskInfo.Form.NONEDITABLE_ATTRIBS = {}
					end
					
					if (IsFeature(taskInfo.Form, "REQUIRED_ATTRIBS"))
						
						taskInfo.Form.REQUIRED_ATTRIBS = {}
					end
					
					if (IsFeature(taskInfo.Form, "VISIBLE_ATTRIBS"))
						
						taskInfo.Form.VISIBLE_ATTRIBS = {}
					end
				else
					
					if (IsFeature(taskInfo, "USERFLAGS") && 
							Isdefined(taskInfo.USERFLAGS) && 
							IsFeature(taskInfo.USERFLAGS, "SmartViewAttachmentsView"))
						
						Assoc.Delete(taskInfo.USERFLAGS, "SmartViewAttachmentsView")
						
					end
				end
			end
			
			//
			// Save the duration
			//
			
			if (RecArray.IsColumn(r, 'Duration'))
				
				if IsDefined(r.Duration) && Length(r.Duration)
					
					Boolean inDays = (r.DurationUnits == "Days")
					
					time = $LLIAPI.FormatPkg.StringToVal(r.Duration, RealType)
					
					if (Type(time) != RealType)
						
						retVal.OK = FALSE
						if inDays
							
							retVal.ErrMsg = [WebWork_ErrMsg.DurationMustBeANumberOfDays]
						else
							
							retVal.ErrMsg = [WebWork_ErrMsg.DurationMustBeANumberOfHours]
						end
					elseif (time < 0)
						
						retVal.OK = FALSE
						retVal.ErrMsg = [WebWFP_ErrMsg.DurationsMustBeNonNegative]
					else
						
						time = $LLIAPI.FormatPkg.ConvertToSeconds(inDays, time)
						
						if (time <= 999993600)
							
							duration = time
							taskInfo.DueDuration = duration
						else
							
							retVal.OK = FALSE
							retVal.ErrMsg = [WebWFP_ErrMsg.DurationTooLarge]
						end
					end
				else
					
					taskInfo.DueDuration = Undefined
				end
			end
			
			if (retVal.OK)
				
				// Allow the performer to be cleared if that has been requested
				
				userName = Str.Trim(r.Performer_Name)
				
				if (userName == '')
					
					r.Performer_ID = Undefined
				end
				
				retVal = $WebWFP.WFPkg.GetPerformer(prgCtx, mapRec, taskInfo, r)
			end
			
			// set paneindex to be the default if we are converting a user step to 
			// an initiator step.
			
			if (Str.StringToValue(r.Performer_ID) == 0 && r.PaneIndex != 1)
				
				r.NextURL = $WebWork.WFPkg.SetURLArg(r.NextURL, 'paneindex', 0)
			end
		elseif (r.PaneIndex == permPane)
			
			//
			// Save the disposition types
			//Get all installed and enabled languages
			dispsLocalized = Assoc.CreateAssoc()
			systemLanguages = $Kernel.Locale.GetLocalesList()
			
			for i = 1 to 5
				
				if (RecArray.IsColumn(r, Str.Format("disposition_%1", i))) && \
						Length(r.(Str.Format("disposition_%1", i)))
					
					len = Length(dispositions)
					dispositions = List.SetAdd(dispositions, r.(Str.Format("disposition_%1", i)))
					//No dispositions with the same name are allowed
					//the SetAdd only adds a value when its not already in the list, so the length changes only when the name is unique
					
					if Length(dispositions) > len
						
						//loop through all installed and enabled languages and create this format for the localized values
						//'DispositionsLocalized'=A<1,?,'Disp01'=A<1,?,'_de'='zu 1','_en'='to 1'>,'Disp02'=A<1,?,'_de'='zu 2','_en'='to 2'>>
						
						if (IsNotError(systemLanguages))
							
							dispsLocalized.(r.(Str.Format("disposition_%1", i))) = Assoc.CreateAssoc()
							
							for strSystemLanguage in systemLanguages
								
								if (RecArray.IsColumn(r, Str.Format("disposition_%1_%2", i, strSystemLanguage))) && \
										Length(r.(Str.Format("disposition_%1_%2", i, strSystemLanguage)))
									
									dispsLocalized.(r.(Str.Format("disposition_%1", i))).(strSystemLanguage) = r.(Str.Format("disposition_%1_%2", i, strSystemLanguage))
								end
							end
						end
					else
						
						//set Error	
						retVal.OK = FALSE
						retVal.ErrMsg = [WebWork_ErrMsg.DispositionNotUnique]
					end
				else
					
					emptyDispos = { @emptyDispos, i }
				end
			end
			
			if RecArray.IsColumn(r, "disposition_selected")
				
				defaultDispo = $LLIAPI.FormatPkg.StringToVal(r.disposition_selected, integerType)
				
				// Figure out the correct default number if some of the rows were left blank
				
				for i in emptyDispos
					
					if (i < defaultDispo)
						
						count += 1
					end
				end
				
				defaultDispo -= count
				
				if (Length(dispositions) < defaultDispo)
					
					retVal.OK = FALSE
					retVal.ErrMsg = [WebWork_ErrMsg.DefaultDispositionMustHaveAName]
				end
			else
				
				defaultDispo = 1
			end
			
			if RecArray.IsColumn(r, "RequireDisposition")
				
				flags |= $WFPDisposition
			end
			
			//
			// Save the permissions settings
			//
			if RecArray.IsColumn(r, "SeeAllComments")
				
				flags |= $WFPComments
			end
			
			if RecArray.IsColumn(r, "SendForReview")
				
				flags |= $WFPReview
			end
			
			if RecArray.IsColumn(r, "Delegate")
				
				flags |= $WFPDelegate
			end
			
			if RecArray.IsColumn(r, "Signature")
				
				flags |= $WFPSignature
			end
			
			if (!Isdefined(taskInfo.USERFLAGS))
				
				taskInfo.USERFLAGS = Assoc.CreateAssoc()
			end
			
			taskInfo.USERFLAGS.Permissions = flags
			taskInfo.USERFLAGS.Dispositions = dispositions
			taskInfo.USERFLAGS.DispositionsLocalized = dispsLocalized
			taskInfo.USERFLAGS.DispositionDefault = defaultDispo
			
			if (IsFeature(r, 'DispoChoice'))
				
				taskInfo.EXATTS.DispoChoice = r.DispoChoice
			else
				
				taskInfo.EXATTS.DispoChoice = Undefined
			end
			
			// TL MODIFICATIONS START
			if (IsFeature(r, 'CustomButtonText') && (IsFeature(r, 'CustomButtonAction') || IsFeature(r, 'CustomButtonFunc')))
				
				Integer index
				List CustomButtons = {}
				for index = 1 to Length(r.CustomButtonText_List)
					
					Assoc customButton
					customButton.Action = r.CustomButtonAction_List[index]
					customButton.Text = r.CustomButtonText_List[index]
					customButton.Func = r.CustomButtonFunc_List[index]
					CustomButtons = { @CustomButtons, customButton }
				end
				
				taskInfo.USERFLAGS.CustomButtons = CustomButtons
			end
			// TL MODIFICATIONS ENDS
		else
			
			//
			// Save the packages stuff	or the SmartViewtab Stuff
			//
			
			if (IsFeature(taskInfo, "USERFLAGS") && (IsFeature(taskInfo.USERFLAGS, "SmartView") || IsFeature(taskInfo.USERFLAGS, "SmartViewAttachmentsView")) && (r.PaneIndex == smartViewTab))
				
				//In this case the smartview tab is visible and the one posted back
				
				if RecArray.IsColumn(r, "AttributeForm")
					
					if (IsUndefined(taskInfo.Form))
						
						taskInfo.Form = Assoc.CreateAssoc()
					end
					
					taskInfo.Form.AttributeForm = $WebLL.JSONUtils.ParseJSON(r.AttributeForm)
				end
			else
				
				//Dependent of the visibility of the smartview tab the i has to be set
				
				if (IsFeature(taskInfo, "USERFLAGS") && (IsFeature(taskInfo.USERFLAGS, "SmartView") || IsFeature(taskInfo.USERFLAGS, "SmartViewAttachmentsView")))
					
					//in this case the smartviewtab is visible 
					i = smartViewTab + 1
					displaySmartView = TRUE
				else
					
					//in this case the smartviewtab is not there 
					i = smartViewTab
					displaySmartView = FALSE
				end

				for p in mapRec.WORK_PACKAGES
					
					obj = $WebWFP.WFPackageSubsystem.GetItem({ p.TYPE, p.SUBTYPE })
					
					if (IsDefined(obj) && IsDefined(p.USERDATA))
						
						//for packages which are fIsSmartViewFormAble = true, when smartView is active, the tab is hidden
						//in this case the tab index values are shifted
						
						if ((displaySmartView == FALSE) || !(obj.GetDataTypeObj().fIsSmartViewFormAble))
							
							paneData = obj.GetMapData(prgCtx, taskInfo, p.USERDATA)
							
							if (IsDefined(paneData))
								
								if (i == r.PaneIndex)
									
									retVal = obj.PutMapData(prgCtx, taskInfo, p.USERDATA, r)
									break
								else
									
									i += 1
								end
							end
						end
					end
				end
				
				if (retVal.OK)
					
					// Save any callback data
					$WEBWFP.WFPkg.StoreCallbackData(taskInfo, r)
				end
			end
		end
		
		return retVal
	end
end
