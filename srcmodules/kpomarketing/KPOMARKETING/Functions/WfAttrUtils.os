package KPOMARKETING::Functions

public Object WfAttrUtils inherits KPOMARKETING::KPOMarketingRoot
public string CategoryPrefix = "CAT"
	
	public string FormPrefix = "FORM"
	
	public string WFPrefix = "WF"
	
	public string CommentsPrefix = "Comments"
	
	public string TaskTitleAttrName = "TaskTitle"
	
	public string DueDateAttrName = "DueDate"
	
	public string TaskLinkSmartUIName = "TaskLinkSmartUI"
	
	public string TaskLinkName = "TaskLink"
	
	public String NodeLinkName = "Node_Link"
	
	function Assoc _GetForms( \
		Object prgCtx, \
		RecArray workData, \
		Dynamic workId, \
		Object objPkg )
		
		Boolean findPkg = FALSE
		Dynamic pkg
				
		if (IsDefined( workData ) && Length(workData) > 0)
			for pkg in workData
				if ({pkg.TYPE, pkg.SUBTYPE} == {objPkg.fType, objPkg.fSubType})
					findPkg = TRUE
					break
				end
			end
		end
		
		if (!findPkg)
			.LOG(Str.Format([KPOMARKETING.CantFindAttributesPackage], workId))
			return .ERR(Str.Format([KPOMARKETING.CantFindAttributesPackage], workId))
		end
		
		List forms = {}
		if Length(pkg.UserData.Forms) > 0
			Integer i
			for i = 1  to Length(pkg.UserData.Forms)
				forms = List.SetAdd( forms, pkg.UserData.Forms[i] )
			end
		end
		
		return .OK(forms)
	end
	
	function Assoc _GetFormAttributes( \
		Object prgCtx, \
		RecArray workData, \
		Dynamic workId, \
		Object dapiCtx)
				
		List forms, result = {}
		Dynamic	form, schema, attrSchema
		Assoc res
		Object objPkg = $WFMain.WFPackageSubsystem.GetItemByName( 'Form' )
		if IsError( objPkg )
			.LOG( objPkg.errMsg )
			return .ERR( objPkg.errMsg )
		end
		
		res = ._GetForms(prgCtx, workData, workId, objPkg)
		if IsError(res)			
			return .ERR(res.errMsg)
		else
			forms = res.value
		end
		
		for form in forms
			res = objPkg.GetTemplateFieldInfo( prgCtx, form.TemplateID )
			if ( res.OK )
				schema = res.Schema
			else
				return .ERR(Str.Format([KPOMARKETING.CantLoadFormTemplate], form.TemplateID, form.Name))
			end
			
			if !isDefined(schema) || !isDefined(schema.Children) || Length( schema.Children ) == 0
				return .ERR(Str.Format([KPOMARKETING.CantLoadFormTemplate], form.TemplateID, form.Name))
			end
			
			for attrSchema in schema.Children
				if isDefined(attrSchema) && isDefined(attrSchema.Children)
					Assoc setValues = form.Data.DataAssoc.Values[1].(attrSchema.ID).Values[1]
					Dynamic setAttrId, childSchema
						for setAttrId in Assoc.Keys(setValues)
							childSchema = ._FindItemSchema(attrSchema, setAttrId)
							string name = str.Format("%1.%2.%3", .FormPrefix, form.Name, \
								str.Format('%1.%2', attrSchema.DisplayName, childSchema.DisplayName))
							List addedList = $KPOMARKETING.AttrUtils.AddAttrValues(name, \
												$KPOMARKETING.AttrUtils.AttrTypeIsDate(childSchema.Type), setValues.(setAttrId).Values )
							if ( IsDefined( addedList ) && Length( addedList ) > 0 )
								result = {@result, @addedList}
							end
						end
				else
					string name = str.Format("%1.%2.%3", .FormPrefix, form.Name, attrSchema.DisplayName)
					List addedList = $KPOMARKETING.AttrUtils.AddAttrValues(name, \
									 $KPOMARKETING.AttrUtils.AttrTypeIsDate(attrSchema.Type), 
									 form.Data.DataAssoc.Values[1].(attrSchema.ID).Values)
					if ( IsDefined( addedList ) && Length( addedList ) > 0 )
						result = {@result, @addedList}
					end
				end
			end
		end
		
 		return .OK( result )
	end
	
	function Assoc _GetWFComments(\
		Object 		prgCtx, \
		Integer		workID )

		List    	result = {}
		Assoc		commentsInfo
		Object		obj	
		Dynamic		comment
		String		commentString = ""
		List		commentList = {}
		Dynamic		user
		Integer 	userID
		String		Performer
		Object		uSession = prgCtx.USession()
		
		obj = $WFMain.WFPackageSubsystem.GetItemByName( 'WFComments' )
		if( IsDefined( obj ) )
			commentsInfo = obj.LoadComments(prgCtx, workID )
		end
		
		for comment in commentsInfo.Comments
			
			if ( Length( Str.Trim( comment.WF_Value ) ) > 0 )
				
				Performer = ""
				userID = comment.WF_PerformerID
				
				if ( userID == 0 )
					
					userID = undefined
				end
				
				if ( IsDefined ( userID ) )
					
					user = UAPI.GetByID( uSession.fSession, userID )
					if ( !IsError( user ) )
						
						Performer = $LLIAPI.UsersPkg.UserDisplayNameGet( prgCtx, user[ 1 ] )
					end
				end
				
				commentString = commentString + " <br> " + Date.DateToString(
													comment.WF_DateSaved,
													"%d-%m-%Y %H:%M" ) + " " + Performer + " <br> " + Str.Trim( comment.WF_Value ) + " <br> "
			end
		end
		
		commentList = List.SetAdd( commentList, commentString )
		
		String	name = Str.Format( "%1", .CommentsPrefix )
		List	addedList = $KPOMARKETING.AttrUtils.AddAttrValues(
								name,
								FALSE ,
								commentList )
		
		if ( IsDefined( addedList ) && Length( addedList ) > 0 )
			
			result = { @result, @addedList }
		end
		
		return .OK( result )
	end
	
	function Dynamic _FindItemSchema(Dynamic schema, Integer attrId)
		
		Dynamic schemaItem, findResult
		
		if ( IsDefined( schema ) && IsDefined( schema.Children ) && Length( schema.Children ) > 0 )
			for schemaItem in schema.Children
				if  (schemaItem.ID == attrId)
					findResult = schemaItem
					break
				end
			end
		end
		
		return findResult
		
	end
	
	public function Assoc GetListAllAttributes( \
		Dynamic	WorkID,	\
		Dynamic	SubWorkID, \
		Dynamic TaskID)
				
		Assoc res
		List resultDictionary = {}
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		if( !IsDefined(prgCtx))
			return .ERR(Str.Format([KPOMARKETING.CantGetWorkAttributes], 'prgCtx is not defined'))
		end
		
		Object dapiCtx = prgCtx.DSession()
		if !IsDefined(dapiCtx)
			return .ERR(Str.Format([KPOMARKETING.CantGetWorkAttributes], 'dapiCtx is not defined'))
		end
		Object wapiCtx = prgCtx.WSession()
		if !IsDefined(wapiCtx)
			return .ERR(Str.Format([KPOMARKETING.CantGetWorkAttributes], 'wapiCtx is not defined'))
		end
		
		Dynamic	taskInfo = wapiCtx.LoadTaskStatus( WorkID, SubWorkID, TaskID )
		if (IsError(taskInfo) || Length(taskInfo[1]) == 0)
			.LOG(Str.Format([KPOMARKETING.CantLoadTaskInfo], TaskID))
		else
			//get attributes from task
			res = ._GetTaskAttributes(taskInfo)
			List baseTaskAttributes = {}		
			if (res.ok)
				baseTaskAttributes = res.value
			end	
			resultDictionary = {@resultDictionary, @baseTaskAttributes}
			
			if ( IsDefined(taskInfo[1].Work_CustomData) && IsDefined(taskInfo[1].Work_CustomData.wfinitiation))
				//get initiationItem
				Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
				DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
				
				if isUndefined( mainDoc ) or isError ( mainDoc )
					.LOG(Str.Format([KPOMARKETING.CantGetNode], mainDocID))
				else
					Object dataNode = $LLIAPI.LLNodeSubsystem.GetItem(mainDoc.pSubType)			
					string baseUrl = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined )
					
					if ( isDefined( baseUrl ) )
						
						Assoc   nodeLinkItem
						String  nodeLinkValue = "<a href=""" + baseUrl + Str.Format("/OTCS/livelink.exe/app/nodes/%1",mainDoc.pID ) + """>" + mainDoc.pNAME + "</a>"
						nodeLinkItem.Key = .NodeLinkName
						nodeLinkItem.Value = nodeLinkValue
						nodeLinkItem.IsDate = FALSE
						List nodeLinkAttribute = {}
						nodeLinkAttribute = List.SetAdd( nodeLinkAttribute, nodeLinkItem )
						resultDictionary = {@resultDictionary, @nodeLinkAttribute}
					end
					
					Assoc categories = dataNode.NodeCategoriesGet( mainDoc )
					
					if isUndefined( categories ) or isError ( categories )
						.LOG(Str.Format([KPOMARKETING.CantGetNodeCategory], mainDocID))
					else					
						//get attributes from all categories
						List catAttributes = {}
						res = $KPOMARKETING.AttrUtils.GetCategoryAttributes(categories, .CategoryPrefix)
						if (res.ok)
							catAttributes = res.value
						end
						
						if ( IsDefined( catAttributes ) && Length( catAttributes ) > 0 )
							resultDictionary = {@resultDictionary, @catAttributes}
						end
					end
				end
			end
		end	
		
		Object wSession = prgCtx.WSession()
		if !IsDefined(wSession)
			.LOG(Str.Format([KPOMARKETING.CantGetWorkAttributes], 'wSession is not defined'))
			return .OK( resultDictionary )
		end
		WAPIWORK work = wSession.AllocWork()
		if !IsDefined(work)
			.LOG(Str.Format([KPOMARKETING.CantLoadWAPIWORK], workID))
			return .OK( resultDictionary )
	 	end	 
		WAPI.AccessWork(work, workID, workID)
		
		RecArray workData = $WFMain.WAPIPkg.LoadWorkData(prgCtx, work)
		if !(IsNotError(workData) && isDefined(workData) && (Length(workData) > 0))
			WAPI.FreeWork(work)
			.LOG(Str.Format([KPOMARKETING.CantLoadWorkDataByWorkID], workID))
			return .OK( resultDictionary )
		end
		
		WAPI.FreeWork(work)
		//get attributes from all forms
		res = ._GetFormAttributes(prgCtx, workData, WorkID, dapiCtx)
		List fAttributes = {}
		if (res.ok)
			fAttributes = res.value
		end	
		resultDictionary = {@resultDictionary, @fAttributes}
		
		//get attributes from workflow
		res = ._GetWfAttributes(prgCtx, workData, WorkID)
		List wfAttributes = {}
		if (res.ok)
			wfAttributes = res.value
		end	
		resultDictionary = {@resultDictionary, @wfAttributes}
		
		List fComments = {}
		res = ._GetWFComments( prgCtx, WorkID )
		if (res.ok)
			fComments = res.value
		end	
		resultDictionary = {@resultDictionary, @fComments}
		
		return .OK( resultDictionary )
	end
	
	function Assoc _GetTaskAttributes(Dynamic taskInfo)
		
		List result = {}
		
		if isDefined(taskInfo[1].SubWorkTask_Title)
			Assoc taskItem
			taskItem.Key = str.Format("%1.%2", .WFPrefix, .TaskTitleAttrName)
			taskItem.Value = taskInfo[1].SubWorkTask_Title
			taskItem.IsDate = false
			result = List.SetAdd( result, taskItem )
			
		end
		
		List dates
		if isDefined(taskInfo[1].SubWorkTask_DateDue_Min)
			dates = {@dates, taskInfo[1].SubWorkTask_DateDue_Min}
		end
		if isDefined(taskInfo[1].SubWorkTask_DateDue_Max)
			dates = {@dates, taskInfo[1].SubWorkTask_DateDue_Max}
		end
		if isDefined(taskInfo[1].SubWorkTask_DateMilestone)
			dates = {@dates, taskInfo[1].SubWorkTask_DateMilestone}
		end
		
		Assoc dueDateItem
		dueDateItem.Key = str.Format("%1.%2", .WFPrefix, .DueDateAttrName)
		dueDateItem.IsDate = true
		
		if Length(dates) == 0
			dueDateItem.Value = UNDEFINED
		else
			Date max, current
			for current in dates
				if !IsDefined(max) || max < current
					max = current
				end
			end
			dueDateItem.Value = max
		end
		result = { @result, dueDateItem }
		
		string baseUrl = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined )
		
		if (isDefined(baseUrl) && isDefined(taskInfo[1].SubWorkTask_WorkID) \
			&& isDefined(taskInfo[1].SubWorkTask_SubWorkID) && isDefined(taskInfo[1].SubWorkTask_TaskID) )
			
			Dynamic workId = taskInfo[1].SubWorkTask_WorkID
			Dynamic subWorkID = taskInfo[1].SubWorkTask_SubWorkID
			Dynamic taskId = taskInfo[1].SubWorkTask_TaskID
			Dynamic taskTitle = taskInfo[1].SubWorkTask_Title
			string taskLinkSmartUIValue = "<a href=""" + baseUrl + Str.Format("/OTCS/livelink.exe/app/processes/%1/%2/%3", workID, subWorkID, taskID) + """>" + taskTitle + "</a>"		
			string taskLinkValue = "<a href=""" + baseUrl + Str.Format("/OTCS/livelink.exe?func=work.EditTaskHeader&workid=%1&subworkid=%2&taskid=%3", workID, subWorkID, TaskID) + "&nexturl=%2Fotcs%2Fcs%2Eexe%3Ffunc%3DPersonal%2EAssignments" + """>" + taskTitle + "</a>"
			
			Assoc taskLinkSmartItem
			taskLinkSmartItem.Key = .TaskLinkSmartUIName
			taskLinkSmartItem.Value = taskLinkSmartUIValue
			taskLinkSmartItem.IsDate = false
			result = List.SetAdd( result, taskLinkSmartItem )
			
			Assoc taskLinkItem
			taskLinkItem.Key = .TaskLinkName
			taskLinkItem.Value = taskLinkValue
			taskLinkItem.IsDate = false
			result = List.SetAdd( result, taskLinkSmartItem )
			
		end
		
		return .OK( result )
	end
	
	function Assoc _GetWfAttributes( \
		Object prgCtx, \
		RecArray workData, \
		Dynamic workID)
				
		List result = {}
		if !isError( workData ) && isDefined( workData ) && Length( workData ) > 0
			dynamic r
			for r in workData
				Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
								
				if ( IsDefined( dataType ) && dataType.OSName == 'WFAttributes')
					dynamic child, uData = r.USERDATA
					for child in uData.Content.RootSet.Children
						string name = str.Format("%1.%2", .WFPrefix, child.DisplayName)
						List addedList = $KPOMARKETING.AttrUtils.AddAttrValues(name, $KPOMARKETING.AttrUtils.AttrTypeIsDate(child.Type), \
							r.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( child.ID ).Values)
						if ( IsDefined( addedList ) && Length( addedList ) > 0 )
							result = {@result, @addedList}
						end
					end
				end
		     end
		end
		
		return .OK(result)
	end
	
	public function Assoc GetAssocAllAttributes (\
		Dynamic	WorkID,	\
		Dynamic	SubWorkID, \
		Dynamic TaskID)
		
		List attrDictionary
		Assoc result, attrItem, res = .GetListAllAttributes(WorkId, SubWorkID, TaskID)
		
		if (res.ok)
			attrDictionary = res.value
			for attrItem in attrDictionary
				Assoc current = Assoc.CreateFromPairs(attrItem.Key, attrItem.Value)
				Assoc.Merge(result, current)
			end
		end	
		
		return .OK(result)
	end
	
	function void _Test()
		string baseUrl = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined )
		string dhfg
	end
	
	function Assoc GetWorkAttrValues(\
		Object prgCtx, \
		Integer workID, \
		WAPIWORK work = UNDEFINED)
		
		Object wSession = prgCtx.WSession()
		
		Boolean freeWork = FALSE
		
		if IsUndefined(work)
			freeWork = TRUE
			
			work = wSession.AllocWork()
			WAPI.AccessWork(work, workID, workID)
		end
		
		RecArray workData = $WFMain.WAPIPkg.LoadWorkData(prgCtx, work)
		if !(IsNotError(workData) && isDefined(workData) && (Length(workData) > 0))
			return .ERR(Str.Format([KPOMARKETING.CantLoadWorkDataByWorkID], workID))
		end
		
		if (freeWork)
			WAPI.FreeWork(work)
		end
		
		Boolean findPkg = FALSE
		
		Dynamic pkg
		for pkg in workData
			if ({pkg.TYPE, pkg.SUBTYPE} == {1, 3})
				findPkg = TRUE
				break
			end
		end
		
		if (!findPkg)
			return .ERR(Str.Format([KPOMARKETING.CantFindAttributesPackage], workID))
		end
		
		Assoc attrPkg = pkg.USERDATA.Content.RootSet
		Assoc attrData = attrPkg.ValueTemplate.Values[1]
		
		Assoc attrDefs = UNDEFINED
		
		Assoc res = .GetWorkAttrDefs(prgCtx, workID, attrPkg)
		if (!res.ok)
			return res
		end
		attrDefs = res.value.defsName
		
		List attrNames = Assoc.Keys(attrDefs)
		
		Assoc attrVals
		String attrName
		for attrName in attrNames
			if IsFeature(attrDefs, attrName)
				Integer attrID = attrDefs.(attrName)
				if IsFeature(attrData, attrID)
					attrVals.(attrName) = attrData.(attrID).Values
				end
			end
		end
		
		return .OK(attrVals)
	end
	
	function Assoc GetWorkAttrDefs(\
		Object prgCtx, \
		Integer workID, \
		Assoc attrPkg)
		
		Assoc defsName
		Assoc defsID
		Assoc defsAttr
		
		Assoc attr
		for attr in attrPkg.Children
			if (IsFeature(attr, "DisplayName") && IsDefined(attr.DisplayName))
				defsName.(attr.DisplayName) = attr.ID
				defsID.(attr.ID) = attr.DisplayName
				defsAttr.(attr.DisplayName) = attr
			end
		end
		
		return .OK(Assoc{"defsName": defsName, "defsID": defsID, "defsAttr": defsAttr})
	end
	
end