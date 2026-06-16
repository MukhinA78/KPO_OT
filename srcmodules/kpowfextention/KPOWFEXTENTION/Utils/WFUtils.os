package KPOWFEXTENTION::Utils

public object WFUtils inherits KPOWFEXTENTION::root
	
	function string getTaskComment( object prgCtx, integer WorkID, integer SubWorkID, integer TaskID )
		Object		wapiCtx = prgCtx.WSession()
		Integer		flags = WAPI.STARTTASK_FLAG_REEXECUTE | WAPI.STARTTASK_FLAG_NOAUDIT
		String		comment = ""
		dynamic taskInfo = wapiCtx.LoadTaskStatus( \
				WorkID, \
				SubWorkID, \
				taskID \
			)
		WAPIWORK	work = prgCtx.WSession().AllocWork()
		WAPI.StartTask( \
			work, \
			WorkID, \
			SubWorkID, \
			TaskID, \
			flags )
		
		RecArray packages = $WFMain.WAPIPkg.GetWorkPackages( prgCtx, work, taskInfo[1] )
		dynamic r
		for r in packages
			
			if ( r.type == 1 && r.subtype == 2 )
				comment = r.USERDATA[1]
			end
		end
		
		WAPI.FreeWork( work )
		
		return comment
	end
	
	function recarray getTaskCommentHistory( object prgCtx, integer WorkID, integer SubWorkID, integer TaskID, 
			WAPIWORK	work = undefined,
			dynamic taskInfo = undefined )
		/*
		prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "NikulA" ).pSession
		Object		wapiCtx = prgCtx.WSession()
		Integer		flags = WAPI.STARTTASK_FLAG_REEXECUTE | WAPI.STARTTASK_FLAG_NOAUDIT
		recarray	history
		if( isUndefined( taskInfo ) )
				taskInfo = wapiCtx.LoadTaskStatus( \
					WorkID, \
					SubWorkID, \
					taskID \
			)
		end
		boolean newWork = false 
		if( isUndefined( work ) )
			newWork = true
			work = prgCtx.WSession().AllocWork()
			WAPI.StartTask( \
				work, \
				WorkID, \
				SubWorkID, \
				TaskID, \
				flags )
		end
		RecArray packages = $WFMain.WAPIPkg.GetWorkPackages( prgCtx, work, taskInfo[1] )
		dynamic r
		for r in packages
			
			if ( r.type == 1 && r.subtype == 2 )
				history = r.USERDATA[2]
			end
		end
		if( newWork )
			WAPI.FreeWork( work )
		end
		*/
		string sqlStr = "select c.WF_TaskID TaskID, WF_PerformerID USERID, u.Name USERNAME, swt.SubWorkTask_Title STEPNAME, " + \
				"CASE WHEN c.WF_TaskID = 0 THEN '16start.gif' WHEN u.Type = 0 THEN '16user.gif' WHEN u.Type = 1 THEN '16group.gif' END GIF, " + \
				"'webwork' MODULENAME, WF_DateSaved DATESAVED, c.WF_Value COMMENTS, " + \
				"CASE WHEN u.Type = 0 THEN 0 WHEN u.Type = 1 THEN 1 END GROUPASSIGNMENT " + \
			"from WFComments c " + \
			"left join KUAF u on u.ID = c.WF_PerformerID " + \
			"left join WSubWorkTask swt on swt.SubWorkTask_SubWorkID = c.WF_WorkflowID and swt.SubWorkTask_TaskID = c.WF_TaskID " + \
			"where WF_WorkflowID = %1 " + \
			"order by c.WF_TaskID asc"
		sqlStr = Str.Format( sqlStr, workID )
		//sqlStr = Str.ReplaceAll( sqlStr, "'", "''")
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		return res.data
	end
	
	function Assoc getWFStatusData( Object prgCtx, integer ObjectID, integer MapObjID, integer taskID = undefined )
		
		string sqlStm = "select " + \
				//"ww.Work_CustomData, " + \
				"dt.Name WfName, " + \
				"WSubWork.SubWork_WorkID WorkID, " + \ 
				"WSubWork.SubWork_SubWorkID SubWorkID, " + \ 
				"WSubWorkTask.SubWorkTask_TaskID TaskID, " + \
				"WSubWorkTask.SubWorkTask_Title Task_Title, " + \
				"WSubWorkTask.SubWorkTask_DateReady DateInitiated, " + \
				"ww.Work_DateInitiated DateInitiatedWF, " + \
				"WSubWorkTask.SubWorkTask_PerformerID PerformerID, " + \
				"ku.Type IsGroupStep, " + \
				"case ku.Type " + \
				"	when 1 then '(G) ' + ku.Name " + \
				"	when 0 then	'(U) ' + ku.LastName + ' ' + ku.FirstName + ' (' + ku.Name + ')' " + \
				"end performer, " + \
				"WMap.Map_Title, case when WSubWork.SubWork_Status = 1 then 'Assigned' when WSubWork.SubWork_Status = -1 then 'Completed' else  str(WSubWork.SubWork_Status) end Task_status, " + \
				"ww.Work_Status WF_Status, " + \
				"case when ww.Work_Status = 2 then 'In progress' else case when ww.Work_Status = 1 then 'Suspend' else case when ww.Work_Status = -2 then 'Stoped' else case when ww.Work_Status = -1 then 'Completed' end end end end WF_Status_Name, " + \
				"null comment, " + \
				"null commentsHistory " + \
				"from WMap " + \
				"inner join WSubWork on WSubWork.SubWork_MapID = WMap.Map_MapID " + \
				"inner join WWork ww0 on ww0.Work_WorkID = WSubWork.SubWork_WorkID " + \
				"inner join WSubWorkTask WSubWorkTask on WSubWorkTask.SubWorkTask_WorkID = WSubWork.SubWork_WorkID "
				
				if( !taskID )
					sqlStm +=	"	and WSubWorkTask.SubWorkTask_DateReady is not null " + \
								"	and ( ( WSubWorkTask.SubWorkTask_DateDone is null or WSubWorkTask.SubWorkTask_Status in ( 2, 5 )/*Returned*/ ) or (ww0.Work_Status = -1 and WSubWorkTask.SubWorkTask_PerformerID is null ) ) "	
				end
				
				sqlStm += "inner join WWork ww on	ww.Work_WorkID = WSubWork.SubWork_WorkID " + \
				//"						and ww.Work_Status != -2/*Stoped*/ " + \
				"inner join KPO_InitiateWF_Data ind on ind.NodeID = %2 and  ind.OriginalMapID = %1 and ind.WorkID = ww0.Work_WorkID " + \
				"left join KUAF ku on ku.ID = WSubWorkTask.SubWorkTask_PerformerID " + \
				"left join DTree dt on dt.DataID = WMap.Map_MapObjID " + \
				"where	(1=1) " + \
				"		and  WMap.Map_MapObjID = %1 "
				if( taskID )
					
					sqlStm += " and WSubWorkTask.SubWorkTask_TaskID = " + str.string( taskID )
				end
				// + \
				//"		and ww.Work_CustomData like '%%''DocId''=%2%%'"
				sqlStm += " order by WSubWorkTask.SubWorkTask_DateDone desc "
		sqlStm = str.format( sqlStm, MapObjID, ObjectID )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
		return res
	end
	
	function Assoc getWFStatusDataByTask( Object prgCtx, integer workID, integer subWorkID, integer taskID = undefined )
		
		string sqlStm = "select " + \
			//"ww.Work_CustomData, " + \
			"dt.Name WfName, " + \
			"WSubWork.SubWork_WorkID WorkID, " + \ 
			"WSubWork.SubWork_SubWorkID SubWorkID, " + \ 
			"WSubWorkTask.SubWorkTask_TaskID TaskID, " + \
			"WSubWorkTask.SubWorkTask_Title Task_Title, " + \
			"WSubWorkTask.SubWorkTask_DateReady DateInitiated, " + \
			"ww.Work_DateInitiated DateInitiatedWF, " + \
			"WSubWorkTask.SubWorkTask_PerformerID PerformerID, " + \
			"ku.Type IsGroupStep, " + \
			"case ku.Type " + \
			"	when 1 then '(G) ' + ku.Name " + \
			"	when 0 then	'(U) ' + ku.LastName + ' ' + ku.FirstName + ' (' + ku.Name + ')' " + \
			"end performer, " + \
			"WMap.Map_Title, case when WSubWork.SubWork_Status = 1 then 'Assigned' when WSubWork.SubWork_Status = -1 then 'Completed' else  str(WSubWork.SubWork_Status) end Task_status, " + \
			"ww.Work_Status WF_Status, " + \
			"case when ww.Work_Status = 2 then 'In progress' else case when ww.Work_Status = 1 then 'Suspend' else case when ww.Work_Status = -2 then 'Stoped' else case when ww.Work_Status = -1 then 'Completed' end end end end WF_Status_Name, " + \
			"null comment, " + \
			"null commentsHistory " + \
			"from WMap " + \
			"inner join WSubWork on WSubWork.SubWork_MapID = WMap.Map_MapID " + \
			"inner join WWork ww0 on ww0.Work_WorkID = WSubWork.SubWork_WorkID " + \
			"inner join WSubWorkTask WSubWorkTask on WSubWorkTask.SubWorkTask_WorkID = WSubWork.SubWork_WorkID "
			
			if( !taskID )
				sqlStm +=	"	and WSubWorkTask.SubWorkTask_DateReady is not null " + \
							"	and ( ( WSubWorkTask.SubWorkTask_DateDone is null or WSubWorkTask.SubWorkTask_Status in ( 2, 5 )/*Returned*/ ) or (ww0.Work_Status = -1 and WSubWorkTask.SubWorkTask_PerformerID is null ) ) "	
			end
			
			sqlStm += "inner join WWork ww on	ww.Work_WorkID = WSubWork.SubWork_WorkID " + \
			//"						and ww.Work_Status != -2/*Stoped*/ " + \
			"left join KUAF ku on ku.ID = WSubWorkTask.SubWorkTask_PerformerID " + \
			"left join DTree dt on dt.DataID = WMap.Map_MapObjID " + \
			"where	(1=1) " + \
			"		and WSubWork.SubWork_WorkID = %1 and WSubWork.SubWork_SubWorkID = %2 "
		if( taskID )
			
			sqlStm += " and WSubWorkTask.SubWorkTask_TaskID = %3 "
		end
		
		sqlStm += " order by WSubWorkTask.SubWorkTask_DateDone desc "
		sqlStm = str.format( sqlStm, workID, subWorkID, taskID )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
		return res
	end
	
	function assoc getActionWFButtons( object prgCtx, record taskData )
		
		assoc		permData, buttonInfo,
					checkVal = $WFMain.WAPIPkg.LoadTaskInfo( prgCtx, taskData.WORKID, taskData.SUBWORKID, taskData.TASKID )
		Dynamic		s, taskInfo
		List		buttonList
		
		if ( !checkVal.OK )
			return assoc{ "ok" : false, "errMsg" : checkVal.errMsg }
		else
			taskInfo = checkVal.taskInfo
		end
		
		if( taskInfo.SubWorkTask_Status == -1 )
			return assoc{ "ok" : true, "data" : {} }
		end
		
		if ( IsFeature( taskInfo, "SubWorkTask_UserData" ) )
			permData = taskInfo.SubWorkTask_UserData.PERMFLAGS
		end
		
		if ( taskData.IsGroupStep )
			
			buttonInfo.Value = [WebWork_HTMLLabel.AcceptThisAssignmentButtonLabel]
			buttonInfo.Name = 'IgnoreMe'
			buttonInfo.xAction = 'Accept'
			buttonInfo.Disposition = ''
			buttonList = { @buttonList, buttonInfo }
			
			buttonInfo = Assoc.CreateAssoc()
			
			buttonInfo.Value = [WebWork_HTMLLabel.DonTAcceptButtonLabel]
			buttonInfo.Name = 'IgnoreMe'
			buttonInfo.xAction = 'NoAccept'
			buttonInfo.Disposition = ''
			
			buttonList = { @buttonList, buttonInfo }
		elseif ( IsDefined( permData ) ) &&( ( permData.PERMISSIONS & $WFPDisposition ) == $WFPDisposition )
			
			for s in permData.Dispositions
				buttonInfo = Assoc.CreateAssoc()
				
				buttonInfo.Value = s
				buttonInfo.Name = 'IgnoreMe'
				buttonInfo.xAction = 'Custom'
				buttonInfo.Disposition = s
				
				if IsFeature( permData, 'addDispositionInfo' ) 
					if 	IsDefined( permData.addDispositionInfo ) && IsDefined( permData.addDispositionInfo.(s) ) && permData.addDispositionInfo.(s)
						buttonInfo.show = false
					else
						buttonInfo.show = true
					end
				end	
				
				buttonList = { @buttonList, buttonInfo }
			end
		else
			buttonInfo.Value = [WebWork_HTMLLabel.SendOnButtonLabel]
			buttonInfo.Name = 'IgnoreMe'
			buttonInfo.xAction = 'SendOn'
			buttonInfo.Disposition = ''
			buttonList = { @buttonList, buttonInfo }
		end
		
		return assoc{ "ok" : true, "data" : buttonList }
	end
	
	function recarray getAllWFMaps( Object prgCtx )
		
		string	sqlStr =	"declare @userId int "
				sqlStr +=	"declare @userIsAdmin bit "
				sqlStr +=	"select @userId = %1; "
				sqlStr +=	"select @userIsAdmin = case isnull((select top 1 UserPrivileges & 256 from dbo.KUAF where ID = @userId and Deleted=0), 0) when 256 then 1 else 0 end; "
				sqlStr +=	"with userGroups(ParentID, ChildID) as "
				sqlStr +=	"( "
				sqlStr +=	"	select top 1 ID, cast(0 as bigint) "
				sqlStr +=	"	from dbo.KUAF "
				sqlStr +=	"	where ID = @userId and Deleted=0 "
				sqlStr +=	"	union all "
				sqlStr +=	"	select c.ID, c.ChildID "
				sqlStr +=	"	from dbo.KUAFChildren c "
				sqlStr +=	"	join userGroups a on a.ParentID = c.ChildID "
				sqlStr +=	") "
				sqlStr +=	"select tree.DataID, tree.Name, tree.ExtendedData "
				sqlStr +=	"	from ( "
				sqlStr +=	"		select tree.DataID, tree.Name, tree.ExtendedData "
				sqlStr +=	"		from dbo.DTreeCore tree "
				sqlStr +=	"		left join "
				sqlStr +=	"				( "
				sqlStr +=	"					select acl.DataID, isnull(max(acl.See),0) as LevelRights "
				sqlStr +=	"					from dbo.DTreeACL acl "
				sqlStr +=	"					join userGroups a on a.ParentID = acl.RightID "
				sqlStr +=	"					group by acl.DataID "
				sqlStr +=	"				) sec on sec.DataID = tree.DataID "
				sqlStr +=	"		left join dbo.DTreeACL aclUserAccess on aclUserAccess.DataID=tree.DataID and aclUserAccess.ACLType=1 "
				sqlStr +=	"								left join dbo.DTreeACL aclGroupAccess on aclGroupAccess.DataID=tree.DataID and aclGroupAccess.ACLType=2 "
				sqlStr +=	"								left join dbo.DTreeACL aclPublic on aclPublic.DataID=tree.DataID and aclPublic.ACLType=3 "
				sqlStr +=	"		where tree.[Deleted] = 0 and tree.[SubType]=128 and tree.Deleted=0 /*and tree.ExtendedData is not NULL*/ " 
				sqlStr +=	"		and @userId > 0 and "
				sqlStr +=	"						( "
				sqlStr +=	"						@userIsAdmin = 1 /* User is a sys admin */ "
				sqlStr +=	"						or sec.LevelRights >= 1 /* User has rights >= 'See' */ "
				sqlStr +=	"				or (aclUserAccess.RightID = @userId and aclUserAccess.Permissions > 128 and aclUserAccess.See > 0) "
				sqlStr +=	"												or (aclGroupAccess.RightID in (select ParentID from userGroups) and aclGroupAccess.Permissions > 128 and aclGroupAccess.See > 0) "
				sqlStr +=	"												or (aclPublic.RightID = -1 and aclPublic.Permissions > 128 and aclPublic.See > 0) "
				sqlStr +=	"						) "
				sqlStr +=	" ) tree order by tree.Name"
		sqlStr = str.format( sqlStr, prgCtx.fUSession.fUserID )
		recarray ret = recarray.create({"DataID", "Name"})
		assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		
		//dynamic x = Str.ValueToString("A<1,?,'wfinitiation'=A<1,?,'attachmentTypes'=true,'catattrs'=A<1,?>,'catMapStatus'=false,'classifications'=A<1,?,'classifications'=false,'classList'={}>,'itemTypes'={800100}>>")
		
		if( res.ok )
			integer i = 1
			for( i = 1; i<=length( res.data ); i+=1 )
				dynamic extendedData = str.stringToValue( res.data[ i ].ExtendedData )
				if( isDefined( extendedData ) \
					&& isFeature( extendedData, 'wfinitiation') \
					&& isDefined( extendedData.wfinitiation ) \
					&& isFeature( extendedData.wfinitiation, 'itemTypes') \
					&& isDefined( extendedData.wfinitiation.itemTypes ) \
					&& ( ( 144 in extendedData.wfinitiation.itemTypes ) > 0 \
					||   ( 800100 in extendedData.wfinitiation.itemTypes ) > 0 \
					||   ( 136 in extendedData.wfinitiation.itemTypes ) > 0 \
					||   ( 848 in extendedData.wfinitiation.itemTypes ) > 0 ) )
					
					RecArray.AddRecord( ret, { res.data[ i ].DataID, res.data[ i ].Name } )
				else
					//continue
					RecArray.AddRecord( ret, { res.data[ i ].DataID, res.data[ i ].Name } )
				end
			end
		end
		return ret
	end
	
	function assoc getStepPerformerEmailByID( Object prgCtx, integer performersGrID )
		
		RecArray gr = UAPI.getByID( prgCtx.uSession().fSession, performersGrID )
		string stepUserName, stepUserEmail
		if( isError( gr ) || length( gr ) == 0 )
			return assoc{"ok":false, "errMsg": "Error. Performers group is empty." }
		end
		if( gr[1].Type != 1 ) //is user, just skip
			return assoc{"ok":true, "data":gr[1].MailAddress, "errMsg": "" }
		else
			if( !isFeature( gr[1], 'LeaderID' ) || !isDefined( gr[1].leaderID ) ) 
				
				return assoc{"ok":false, "errMsg": "Error. No leader assigned to the performer group." }
			end
			RecArray leader = UAPI.getByID( prgCtx.uSession().fSession, gr[1].leaderID )
			if( length( leader ) == 0 )
			
				return assoc{"ok":false, "errMsg": "Error. Error getting group leader." }
			end
			stepUserName = leader[1].name
			stepUserEmail = leader[1].MailAddress
		end
		
		object uLeadPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( stepUserName )
			
		if( !uLeadPrgCtx.ok )
			return assoc{"ok":false, "errMsg": str.format( "Error. Can't get program context (%1)", uLeadPrgCtx.errMsg ) }
		end
		
		Object uapiCtx = uLeadPrgCtx.pSession.USession()
		
		integer proxyID
		//string proxyUName = stepUserName
		dynamic proxys = UAPI.ListUserProxysByID( uapiCtx.fSession, uLeadPrgCtx.pSession.fUserID )
		if( isNotError( proxys ) && Length( proxys ) > 0 )
			proxyID = proxys[1].ProxyID 
			RecArray prU = UAPI.getByID( prgCtx.uSession().fSession, proxyID )
			//proxyUName = prU[1].Name
			stepUserEmail = prU[1].MailAddress
		end
		return assoc{"ok":true, "data":stepUserEmail, "errMsg":""}
	end
	
	function assoc getWFAttributesByMapID( object prgCtx, integer mapID )
		dynamic retData, mapNode= DAPI.getNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, mapID )
		if( isError( mapNode ) )
			return assoc{"ok":false, "errMsg":error.errorToString( mapNode ) }
		end
		Record		rec, mapRec = $WFMain.WFMapPkg.LoadMap( prgCtx, { mapNode }, FALSE )
		recarray	packages = mapRec.WORK_PACKAGES
		assoc		attrPack
		for rec in packages
			
			if( ( rec.SUBTYPE in {3} ) > 0 )
				if( isFeature( rec, 'USERDATA' ) )
					attrPack = rec.USERDATA
				end
				break
			end
		end
		if( isFeature( attrPack, 'Content' ) && isDefined( attrPack.Content ) \
			&& isFeature( attrPack.Content, 'RootSet' ) && isDefined( attrPack.Content.RootSet ) && attrPack.Content.RootSet.Name == 'Attributes' \ 
			&& isFeature( attrPack.Content.RootSet, 'Children' ) && isDefined( attrPack.Content.RootSet.Children ) && Length( attrPack.Content.RootSet.Children ) > 0 \ 
		)
			retData = attrPack.Content.RootSet.Children
		else
			retData = {}
		end
		return assoc{"ok":true, "data": retData }
	end
	
	function assoc getWFStepsHeadersByMapID( object prgCtx, integer mapID )
		dynamic mapNode= DAPI.getNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, mapID )
		if( isError( mapNode ) )
			return assoc{"ok":false, "errMsg":error.errorToString( mapNode ) }
		end
		Record		rec, mapRec = $WFMain.WFMapPkg.LoadMap( prgCtx, { mapNode }, FALSE )
		recarray	tasks = mapRec.tasks, retData = RecArray.Create({"Name","StepID"})
		integer i = 0
		for rec in tasks
			
			if( ( rec.SUBTYPE in { 101, 104, 103 } ) > 0 )
				RecArray.AddRecord( retData, {str.format("(%1) %2", i, rec.title), i } )
			end
			i+=1 
		end
		return assoc{"ok":true, "data": retData }
	end
	
	function assoc getWFStepsHeadersByTaskID( object prgCtx, integer workid, integer subworkid, integer taskid )
		
		record rec 
		assoc taskInfo = $WFMain.WAPIPkg.LoadTaskInfo(  prgCtx, workID, subWorkID, taskID )
		if!( taskInfo.ok && isFeature( taskInfo.taskInfo, 'map_Painter' ) )
			return assoc{"ok":false, "errMsg":"Can't get map_Painter feature" }
		end
		recarray	tasks = taskInfo.taskInfo.map_Painter.tasks, retData = RecArray.Create({"Name","StepID"})
		integer i = 0
		for rec in tasks 
			
			if( ( rec.SUBTYPE in {101, 104} ) > 0 )
				RecArray.AddRecord( retData, {str.format("(%1) %2", i, rec.title), i } ) 
			end
			i+=1
		end
		return assoc{"ok":true, "data": retData }
	end
	
	function assoc getUserTasks( object prgCtx, list mapIDs, integer userID )
		
		string mapIdsStr = Str.Join( mapIDs, ", " )
		string sqlStr = str.format( "select 	WMap.Map_MapObjID, " + \
						"dt.Name WfMapName, " + \
						"WMap.Map_Title InitiatedWFName, " + \
						"ww.Work_ManagerID, " + \
						"case kuma.Type " + \
						"	when 1 then '(G) ' + isnull( kuma.Name, '' ) " + \
						"	when 0 then	'(U) ' + isnull( kuma.LastName, '' ) + ' ' +isnull( kuma.FirstName, '' ) + ' (' + isnull( kuma.Name, '' ) + ')' " + \
						"end ManagerName, " + \
						"ww.Work_OwnerID, " + \
						"case kuow.Type " + \
						"	when 1 then '(G) ' + isnull( kuow.Name, '' ) " + \
						"	when 0 then	'(U) ' + isnull( kuow.LastName, '' ) + ' ' +isnull( kuow.FirstName, '' ) + ' (' + isnull( kuow.Name, '' ) + ')' " + \
						"end OwnerName, " + \
						"WSubWork.SubWork_WorkID WorkID, " + \
						"WSubWork.SubWork_SubWorkID SubWorkID, " + \
						"WSubWorkTask.SubWorkTask_TaskID TaskID, " + \
						"WSubWorkTask.SubWorkTask_Title Task_Title, " + \
						"WSubWorkTask.SubWorkTask_DateReady DateInitiatedTask, " + \
						"ww.Work_DateInitiated DateInitiatedWF, " + \
						"WSubWorkTask.SubWorkTask_PerformerID PerformerID, " + \
						"case ku.Type " + \
						"	when 1 then '(G) ' + ku.Name " + \
						"	when 0 then	'(U) ' + ku.LastName + ' ' + ku.FirstName + ' (' + ku.Name + ')' " + \
						"end PerformerName, " + \
						"case when WSubWork.SubWork_Status = 1 then 'Assigned' else  str(WSubWork.SubWork_Status) end Task_status, " + \
						"case when ww.Work_Status = 2 then 'In progress' end WF_status " + \
		"from WMap " + \
		"inner join WSubWork on WSubWork.SubWork_MapID = WMap.Map_MapID " + \
		"inner join WSubWorkTask WSubWorkTask on WSubWorkTask.SubWorkTask_WorkID = WSubWork.SubWork_WorkID " + \
		"										and WSubWorkTask.SubWorkTask_DateReady is not null " + \
		"										/*and WSubWorkTask.SubWorkTask_DateDone is null*/ " + \
		"										and WSubWorkTask.SubWorkTask_Status != -1 " + \
		"inner join WWork ww on	ww.Work_WorkID = WSubWork.SubWork_WorkID  " + \
		"						and ww.Work_Status != -2/*Stoped*/ and ww.Work_Status != -3/*Archived*/ and ww.Work_Status != -1/*Completed*/ " + \
		"left join KUAF ku on ku.ID = WSubWorkTask.SubWorkTask_PerformerID " + \
		"left join KUAF kuow on kuow.ID = ww.Work_OwnerID " + \
		"left join KUAF kuma on kuma.ID = ww.Work_ManagerID " + \
		"left join DTree dt on dt.DataID = WMap.Map_MapObjID " + \
		"where	(1=1) " + \
		"		and WMap.Map_MapObjID is not null " + \
		"		and ( WMap.Map_MapObjID in ( %1 ) ) " + \
		"		and WSubWorkTask.SubWorkTask_PerformerID is not null " + \
		"		and WSubWorkTask.SubWorkTask_DateReady = ( select max( ww1.SubWorkTask_DateReady) from WSubWorkTask ww1 where ww1.SubWorkTask_SubWorkID = WSubWork.SubWork_WorkID  ) " + \
		"		and WSubWorkTask.SubWorkTask_PerformerID = %2", mapIdsStr, userID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		return res
	end
	
	public		Assoc	fWorkflowAttribs = assoc{ \
		'CreateSend_PacketName': 2, \
		'PacketName': 3, \
		'RevAppr_CommentsGroup': 19, \
		'Notification': 16, \
		'PacketKey': 2, \
		'RevAppr_Approvers': 8, \
		'RevAppr_Project': 5, \
		'Internal_Notification': 6, \
		'RevAppr_Subproject': 6, \
		'UserValidationStepResult': 22, \
		'RevAppr_Comment': 15, \
		'RevAppr_FTP_Folder': 23,\
		'RevAppr_Transfer_File_ID': 21, \
		'RevAppr_DateReceived': 4, \
		'DateReceived': 6, \
		'RevAppr_PacketRegistrationNumber': 3, \
		'AutoValidationStepResult': 21, \
		'CreateSend_Notification': 12, \
		'Internal_Receiver': 3, \
		'ReceivedBy': 8, \
		'ProjectCode': 9, \
		'SentBy': 7, \
		'FindTransferFileStepResult': 19, \
		'RevAppr_Notification': 17, \
		'TransferFileRegistrationNumber': 4, \
		'Performer': 15, \
		'RevAppr_PacketName': 2, \
		'CreateSend_Supervisor': 7, \
		'RevAppr_AffirmationDueDate': 13, \
		'Internal_Date': 4, \
		'ProjectName': 10, \
		'RevAppr_Affirmant': 10, \
		'TransferFileProcessionStepResult': 20, \
		'RevAppr_Supervisor': 9, \
		'ContractorName': 13, \
		'CollationStepResult': 23,\
		'Curator': 15, \
		'CreateSend_ReviewDueDate': 9, \
		'CreateSend_ApproveDueDate': 8, \
		'CreateSend_TitleID': 15, \
		'SubprojectName': 12, \
		'RevAppr_AdditionalDataForNotification': 16, \
		'Internal_ReviewDueDate': 7, \
		'CreateSend_AdditionalDataForNotification': 11, \
		'RevAppr_ApproveDueDate': 12, \
		'CreateSend_PacketRegistrationNumber': 3, \
		'RevAppr_ExternalOrganization': 7, \
		'RevAppr_SendingToContractorDueDate': 14,\
		'CreateSend_FTP_Folder': 16, \
		'CreateSend_CommentsGroup': 14, \
		'CreateSend_Receiver': 6, \
		'CreateSend_Project': 4, \
		'RevAppr_SubWorkId': 18, \
		'AdditionalDataForNotification': 17, \
		'PreviousStepResult': 18, \
		'CreateSend_Subproject': 5,\
		'SubprojectCode': 11, \
		'RevAppr_TitleID': 20, \
		'RevAppr_ReviewDueDate': 11, \
		'Internal_Sender': 2, \
		'CreateSend_SendingToContractorDueDate': 10, \
		'ExternalOrganization': 14, \
		'DateSent': 5, \
		'CreateSend_Transfer_File_ID': 13, \
		'ConAppr_Contract': 3, \
		'ConAppr_DateReceived': 4, \
		'ConAppr_Approvers': 8, \
		'ConAppr_Supervisor': 9, \
		'ConAppr_Affirmant': 10, \
		'ConAppr_ReviewDueDate': 11, \
		'ConAppr_ApproveDueDate': 12, \
		'ConAppr_AffirmationDueDate': 13, \
		'ConAppr_SendingToContractorDueDate': 14, \
		'ConAppr_AdditionalDataForNotification': 16, \
		'ConAppr_Notification': 17, \
		'ConAppr_SubWorkId': 18, \
		'ConAppr_CommentsGroup': 22, \
		'ConAppr_TitleID': 20, \
		'ConAppr_Transfer_File_ID': 21, \
		'ConAppr_ViewHistory': 24, \
		'ConAppr_Supplier': 29, \
		'ConAppr_PacketName': 26, \
		'ConAppr_PacketRegistrationNumber': 27, \
		'ConAppr_FTP_Folder': 28, \
		'ConAppr_Inventory_ID': 30, \
		'ConAppr_SupplierMail': 31,  \
		'ConIn_PacketName': 3, \
		'ConIn_PacketKey': 2, \
		'ConIn_TransferFileRegistrationNumber': 4, \
		'ConIn_DateSent': 5, \
		'ConIn_DateReceived': 6, \
		'ConIn_SentBy': 7, \
		'ConIn_ProjectCode': 9, \
		'ConIn_ReceivedBy': 8, \
		'ConIn_ProjectName': 10, \
		'ConIn_SubprojectCode': 11, \
		'ConIn_SubprojectName': 12, \
		'ConIn_ContractorName': 13, \
		'ConIn_ExternalOrganization': 14, \
		'ConIn_Performer': 15, 'ConIn_Notification': 16, \
		'ConIn_AdditionalDataForNotification': 17, \
		'ConIn_PreviousStepResult': 18, \
		'ConIn_FindTransferFileStepResult': 19, \
		'ConIn_TransferFileProcessionStepResult': 20, \
		'ConIn_AutoValidationStepResult': 21, \
		'ConIn_UserValidationStepResult': 22, \
		'ConIn_CollationStepResult': 23, \
		'ConIn_Curator': 15, \
		'ConIn_Email': 26, \
		'CreateSend_ContractName' : 18,  
		'CreateSend_Email' : 19 \
	}

	function Assoc DocumentCanBeReviewed(Object prgCtx, DAPINODE node)
		
		Assoc retval
		retval.ok = false
		
		Assoc constants = $PMEDocsFileCollation.Utils.GET_CONSTANTS_LIST( prgCtx )
		
		if ( constants.ok )
			
			Dynamic ContractCatID 	=  constants.value.(46).Value
			
			if !IsDefined( ContractCatID ) || ( ContractCatID <= 0 )
			
				return retVal
			end
			
			Assoc categories = $cmbase.NodeUtils.GetCategoriesForNode( prgCtx, node )
			
			if !( categories.OK )
			
				retVal.ok = FALSE
			
				return retVal
			end	
			
			Dynamic catData = categories.AttrData
			Dynamic catDefElement
							
			for catDefElement in Assoc.Keys( catData.fDefinitions )	
				
				if ( catDefElement[ 1 ] == ContractCatID  )
				
					retVal.ok = True
					break
				end
			end
			
			if ( retVal.ok )
				
				retVal.ok = False
				
				Assoc StatusAttrData = $kpodictionaries.Utils.GetAttrIDByInternalName( prgCtx, ContractCatID, 'Status' )
				if( StatusAttrData.OK )
					
					Dynamic StatusValue = catData.fData.( catDefElement ).values[1].( StatusAttrData.value ).Values[1]
					
					constants = $PMEDocsFileCollation.Utils.GET_CONSTANTS_LIST( prgCtx )
					Dynamic ProjectValue, StatusCancelled
					
					if IsDefined(constants.value.(19).Value) 
						
						ProjectValue =  constants.value.(19).Value
					end
					
					if IsDefined(constants.value.(45).Value) 
						
						StatusCancelled =  constants.value.(45).Value
					end
					
					if ( IsDefined( ProjectValue ) && IsDefined( StatusCancelled ) ) && ((ProjectValue == StatusValue) || (StatusValue == StatusCancelled))
						
						retVal.ok = True
					end
				end	
			end
		end
		
		return retval
		
	end
		
	public function String GetDocMessage( Object prgCtx, Integer PacketKey, Dynamic Comments, Dynamic lang = 'RUS', Dynamic flag = 'Usual' ) 
		
		String				stmSQL
		Dynamic				dbResult, item
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		String 				docString = ''
		
		stmSQL =	" SELECT  fl.fileName + '.' + fl.fileExtension as fileName, fl.comment " + \
					" FROM PMEDocs_FilesList fl " + \
					"	INNER JOIN PMEDocs_TitlePage tp " + \
					"	ON  fl.titlePageId = tp.ID " + \
					" WHERE fl.titlePageId = :A1 "
		
		if Comments == Undefined
		
			Comments = ''
		end
		
		if ( dbConnect.StartTrans() )
			
			dbResult = CAPI.Exec( LLConnect, stmSQL, packetKey )
			
			if !IsError( dbResult )
				
				for item in dbResult
					
					if (flag == 'Usual')
						
						docString += "'" + item.fileName + "',"
					else
						
						if ( lang == 'RUS' )
							
							docString += "<p>'" + item.fileName + "' - " +  [KPOWFEXTENTION.MessageReason] + " '" + item.comment + "'; </p>" + Str.LF
						else
						
							docString += "<p>'" + item.fileName + "' - reason '" + item.comment + "'; </p>" + Str.LF
						end	
					end	
				end
			end
			
			dbConnect.EndTrans( IsNotError( dbResult ) )
		end
		
		if  (flag == 'Usual') && (Length( docString ) > 0)
		
			docString = docString[ 1:( Length( docString ) - 1) ]
		end
		
		if  (flag == 'Sverka') && (Length( docString ) > 0)
		
			docString = docString[ 1:( Length( docString ) - 7) ] + "</p>"
		end
		
		if ( flag == 'Usual' )
			if ( lang == 'RUS' )
				
				docString = Str.Format([KPOWFEXTENTION.MessageYourDocumentsAreRejected], docString, Str.ValueToString( Comments ))
			else
			
				docString = Str.Format("<p>Your outgoing document(-s) %1 is(are) rejected.</p><p>Reason: </p><p>'%2'</p>", docString, Str.ValueToString( Comments ))
			end
		else
			if ( lang == 'RUS' )
				
				docString = Str.Format([KPOWFEXTENTION.MessageYourDocumentsAreRejectedSverka], docString)
			else
			
				docString = Str.Format("<p>Your outgoing document(-s) is(are) rejected: </p> %1", docString)
			end
		end	
		
		return docString
		
	end
	
	public function Assoc External_SetAttrValueByName( Object prgCtx, Integer workID, String attrName, Dynamic attrValue )
		
		Dynamic			eachArray
		Integer			indx = .GetAttrID( attrName )
		Boolean			ok = TRUE
		WAPIWORK		work
		Object			wSession = prgCtx.WSession()
		Object			pkgType
		Assoc			data, retVal
		
		retVal.OK		=	TRUE
		retVal.errMsg	=	''
		
		work = WAPI.AllocWork( wSession.fSession )
		WAPI.AccessWork( work, workID )
		
		RecArray		array = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		
		data.Id = workID
		
		if !isError( array ) && isDefined( array ) && Length( array ) > 0
			
			for eachArray in array
				
				if IsFeature( eachArray, 'USERDATA' ) && IsFeature( eachArray.USERDATA, 'StepData' )
				
					if IsFeature( eachArray.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ], indx )
						
						eachArray.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( indx ).Values = { attrValue }
					end
					
					data.content = eachArray.USERDATA.Content
				end
			end
		end
		
		ok = wSession.StartTrans()
		
		if ( ok )
					
			pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
			
			if ( IsDefined( pkgType ) )
				
				retVal = pkgType._UpdateAttributes( prgCtx, data )
			end
			
			if ( !wSession.EndTrans( retval.ok ) )
				ok = FALSE
			end
		
		end
		
		retVal.OK = ok
		
		return retVal
	
	end
	
	public function Integer GetAttrID( String attrName )
		
		Integer attrID = 0
		
		if IsUnDefined( .fWorkflowAttribs )
			
			.SetWorkflowAttribs()
		end
		
		if IsDefined( .fWorkflowAttribs ) && IsFeature( .fWorkflowAttribs, attrName )
			
			attrID = .fWorkflowAttribs.(attrName)
		
		end
		
		return attrID
		
	end
	
	public function Assoc GetAttrValueByID( Object prgCtx, WAPIWORK work, Integer attrID )
		
		Assoc retVal = Assoc.CreateAssoc()
		
		retVal.OK = FALSE
		retVal.ErrMsg = ''
		
		Assoc tmpRes = .GetDataPackageByName( prgCtx, work, 'WFAttributes' )
		
		if tmpRes.OK
			
			Dynamic attrData = tmpRes.Data
			
			if IsFeature( attrData, 'USERDATA' ) && \
				IsFeature( attrData.USERDATA, 'Content' ) && \
				IsFeature( attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ], attrID )
				
				List tmpVal = attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( attrID ).Values
				
				if length( tmpVal ) > 0
				
					retVal.Data	=	attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( attrID ).Values[ 1 ]
					retVal.OK	=	TRUE
				
				else
				
					retVal.ErrMsg =	'Error getting attribute value: the value is not set'
				end
				
			else
			
				retVal.ErrMsg =	'Error getting attribute value: attribute is not found'
			end
			
		else
			
			retVal.OK = tmpRes.OK	
			retVal.ErrMsg = tmpRes.ErrMsg
		end
		
		return retVal
	end

	public function Assoc GetAttrValuesByName( Object prgCtx, WAPIWORK work, list attrNames )
		
		String		attrName
		Integer		attrID		
		Assoc		attrValues, retVal = Assoc.CreateAssoc()
		
		retVal.OK		=	TRUE
		retVal.ErrMsg	=	''
		
		if ( Length( attrNames ) > 0 )
		
			Assoc tmpRes = .GetDataPackageByName( prgCtx, work, 'WFAttributes' )
		
			if tmpRes.OK
			
				Dynamic attrData = tmpRes.Data
			
				if IsFeature( attrData, 'USERDATA' ) && IsFeature( attrData.USERDATA, 'Content' ) 
					
					for attrName in attrNames
						
						attrID = .GetAttrID( attrName )
						
						if IsFeature( attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ], attrID )
							
							List tmpVal = attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( attrID ).Values
							
							if length( tmpVal ) == 1
								
								attrValues.( attrName ) = attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( attrID ).Values[ 1 ]
							
							elseif length( tmpVal ) > 1
							
								attrValues.( attrName ) = attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( attrID ).Values
								
							else
							
								attrValues.( attrName ) = Undefined
							end
							
						else
							retVal.OK = FALSE
							retVal.ErrMsg =	'Error getting attribute value: attribute is not found'
						end
					end
					
					retVal.Data = attrValues
				else
					
					retVal.OK = FALSE
					retVal.ErrMsg =	'Error getting attribute value: attribute data not found'
				end
			else
			
				retVal.OK = tmpRes.OK	
				retVal.ErrMsg = tmpRes.ErrMsg
			end
		else
		
			retVal.OK = FALSE
			retVal.ErrMsg =	'Error getting attribute value: empty list of attributes names'
		end
		
		return retVal
		
	end

	script GetAttrValuesByName_InSession
			
		function Assoc GetAttrValuesByName_InSession( Object prgCtx, WAPIWORK work, Integer workID, Integer subWorkID, list attrNames )
		
			String		attrName
			
			Integer		attrID
			
			Dynamic		workData, pkgData
			
			Assoc		tmpRes, attrValues, retVal = Assoc.CreateAssoc()
			
			retVal.OK		=	TRUE
			retVal.ErrMsg	=	''
			
			if ( Length( attrNames ) > 0 )
			
				workData = LoadWorkData( prgCtx, work )
							
				if ( !IsError( workData ) )
			
					for pkgData in workData
						
						Dynamic attrData = pkgData
						
						if IsFeature( attrData, 'USERDATA' ) && IsFeature( attrData.USERDATA, 'Content' ) 
							
							for attrName in attrNames
								
								attrID = .GetAttrID( attrName )
								
								if IsFeature( attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ], attrID )
									
									List tmpVal = attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( attrID ).Values
									
									if length( tmpVal ) == 1
										
										attrValues.( attrName ) = attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( attrID ).Values[ 1 ]
										
									elseif length( tmpVal ) > 1
										
										attrValues.( attrName ) = attrData.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( attrID ).Values
										
									else
										
										attrValues.( attrName ) = Undefined
									end
									
								else
									retVal.OK = FALSE
									retVal.ErrMsg =	'Error getting attribute value: attribute is not found'
								end
							end
							
							retVal.Data = attrValues
						end
					end
				else
					
					retVal.OK = tmpRes.OK	
					retVal.ErrMsg = tmpRes.ErrMsg
				end
			else
			
				retVal.OK = FALSE
				retVal.ErrMsg =	'Error getting attribute value: empty list of attributes names'
			end
			
			return retVal
		end
		
		function RecArray LoadWorkData( \
			Object		prgCtx, \
			WAPIWORK	work )
			
			Dynamic		data
			Object		pkgType
			Record		r
			
			Dynamic		retVal = LoadWorkPkgRec( prgCtx, work )
			Object		session = prgCtx.WSession()
		
			if ( session.CheckRetVal( retVal ) )
				for r in retVal
					pkgType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
					
					if ( IsDefined( pkgType ) )
						data = pkgType.LoadWorkData( prgCtx, work, r.USERDATA )
						
						if ( !IsError( data ) )
							r.USERDATA = data
						else
							retVal = data
						end
					end
				end
			end
			
			return( retVal )
		end
		
		function RecArray LoadWorkPkgRec( \
			Object		prgCtx, \
			WAPIWORK	work )
			
			RecArray	workData
			Record		r
			
			Object		session = prgCtx.WSession()
			RecArray	retVal
		
		
			workData = WAPI.ListWorkData( work )
			
			if ( session.CheckRetVal( workData ) )
				retVal = $WFMain.WFMapPkg.CreateWorkPkgRec()
				
				for r in workData
					RecArray.AddRecord( retVal, { r.DATA_TYPE, r.DATA_SUBTYPE, r.DATA_USERDATA, r.DATA_DESCRIPTION } )
				end
				
				RecArray.Sort( retVal, { 'TYPE', 'SUBTYPE' } )
		 	else
		 		retVal = workData
			end
			
			return( retVal )
		end
	endscript

	
	public function Assoc GetDataPackageByName( Object prgCtx, WAPIWORK work, String packageName )
		
		Assoc retVal = Assoc.CreateAssoc()
		
		retVal.OK = False
	
		Object		pkgObj = $WFMain.WFPackageSubsystem.GetItemByName( packageName )
		
		Dynamic		workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		Dynamic		eachPkg
		
		for eachPkg in workData
			if ( eachPkg.Type == pkgObj.fType ) && ( eachPkg.SubType == pkgObj.fSubType )
			
				retVal.OK = True
				retVal.Data = eachPkg
			end
		end
		
		return retVal
	end

	
	public function Assoc GetNotifyParametersData( \
							Object		prgCtx, \
							WAPIWORK	work, \
							Integer		workID, \
							Integer		subWorkID, \
							Integer		taskID, \
							Integer		notifyID, \
							Assoc		notifyData )
		
		Assoc		retVal = Assoc.CreateAssoc()
		Assoc		NotifyParametersData = Assoc.CreateAssoc()
		
		retVal.OK = TRUE
		retVal.ErrMsg = ''
		
		switch ( notifyID )
			
			case 1
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.ITERNUM		= 	Undefined
					NotifyParametersData.RECIPIENT_ID 	=	notifyData.Performer
					
			end
				
			case 2
				
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.ITERNUM		= 	Undefined
					NotifyParametersData.RECIPIENT_ID 	=	notifyData.Performer
				
			end
			
			case 22
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Performer
					NotifyParametersData.contract	 	=	notifyData.Contract
				
			end
				
			case 3
					String FIO = '', CONTRACTOR_EMAIL = ''
					Integer extOrgID = 0
					
					if  IsFeature( notifyData, 'ExternalOrganization' )
						
						extOrgID = notifyData.ExternalOrganization
						
						if IsDefined( extOrgID )
							
							Assoc ContactData = $kpodictionaries.GlobalFuncs.getContactPersonOfExternalOrgByRecordID( prgCtx, extOrgID, 'Attr_fio', 'Attr_Email', 'Attr_Position' )
								
							if ( ContactData.OK )
								
								FIO 				= ContactData.Attr_fio
								CONTRACTOR_EMAIL 	= ContactData.Attr_Email
							end
						end
					end	
					
					NotifyParametersData.FIO				=	FIO
					NotifyParametersData.CONTRACTOR_EMAIL	=	CONTRACTOR_EMAIL
					NotifyParametersData.RECIPIENT_ID 		=	notifyData.DOUGroup
					NotifyParametersData.COMMENTS			=	notifyData.AdditionalDataForNotification
			end
				
			case 4
	
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.ITERNUM		= 	Undefined
					NotifyParametersData.RECIPIENT_ID 	=	notifyData.Performer
				
			end
				
			case 5
				
					String FIO = '', CONTRACTOR_EMAIL = ''
					Integer extOrgID = 0
					
					if  IsFeature( notifyData, 'RevAppr_ExternalOrganization' )
						
						extOrgID = notifyData.RevAppr_ExternalOrganization
						
					elseif IsFeature( notifyData, 'CreateSend_Receiver' )
					
						extOrgID = notifyData.CreateSend_Receiver
					
					end
					
					if IsDefined( extOrgID ) && ( extOrgID > 0 )
						
						Assoc ContactData = $kpodictionaries.GlobalFuncs.getContactPersonOfExternalOrgByRecordID( prgCtx, extOrgID, 'Attr_fio', 'Attr_Email', 'Attr_Position' )
						
						if ( ContactData.OK )
								
							FIO 				= ContactData.Attr_fio
							CONTRACTOR_EMAIL 	= ContactData.Attr_Email
						end
					end
						
					
					NotifyParametersData.FIO				=	FIO
					NotifyParametersData.CONTRACTOR_EMAIL	=	CONTRACTOR_EMAIL
					NotifyParametersData.RECIPIENT_ID		= 	notifyData.DOUGroup
					
			end
				
			case 6
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					//NotifyParametersData.ITERNUM		= 	Undefined
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.DOUGroup //notifyData.Initiator
					
			end
				
			case 7
					
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Performer
					
			end
				
			case 8
				
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Performer
					
			end
				
			case 10
				
					NotifyParametersData.RECIPIENT_ID 	=	notifyData.Performer
					
			end
			
			case 13
				
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.DOUGroup
					NotifyParametersData.PACKAGE_NAME 	=	notifyData.PackageName
					
			end
			
			case 11
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.ITERNUM		= 	notifyData.Iternum
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Performer
					NotifyParametersData.DUE_DATE		=	notifyData.DueDate
					NotifyParametersData.ATTACHMENTS	=	notifyData.Attachments
			end
			
			case 14
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.ITERNUM		= 	notifyData.Iternum
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Performer
					NotifyParametersData.DUE_DATE		=	notifyData.DueDate
					NotifyParametersData.ATTACHMENTS	=	notifyData.Attachments
					
			end
			
			case 15
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.ITERNUM		= 	notifyData.Iternum
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Performer
					NotifyParametersData.DUE_DATE		=	notifyData.DueDate
					NotifyParametersData.ATTACHMENTS	=	notifyData.Attachments
					
			end
			
			case 16
					
					NotifyParametersData.PACKAGE_NAME	=	notifyData.PackageName
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.DOUGroup
					
			end
			
			case 17
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.DOUGroup  //notifyData.Initiator
					
			end
			
			case 18
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Initiator
					
			end
			
			case 19
					
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Initiator
					
			end
			
			case 20
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Performer
					
			end
			
			case 21
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Performer
					NotifyParametersData.CONTRACT	 	=	notifyData.Contract
					
			end
			
			case 609 
					
					NotifyParametersData.WORK_ID		=	workID
					NotifyParametersData.SUBWORK_ID		=	subWorkID
					NotifyParametersData.TASK_ID		=	taskID
					NotifyParametersData.RECIPIENT_IDS 	=	notifyData.Performer
					NotifyParametersData.CONTRACT	 	=	notifyData.Contract
					
			end
			
			case 610
					
					NotifyParametersData.FIO				=	notifyData.Receiver
					NotifyParametersData.CONTRACTOR_EMAIL	=	notifyData.ReceiverEmail
					NotifyParametersData.RECIPIENT_ID 		=	notifyData.DOUGroup
					NotifyParametersData.COMMENTS			=	notifyData.AdditionalDataForNotification
					NotifyParametersData.Documents			=	notifyData.Documents
					
			end
				
			default
					
					retVal.OK = FALSE
					retVal.ErrMsg = 'Notification identifier has an illegal value'
					
			end
		end
			
		retVal.Data = NotifyParametersData
		retVal.NotifyID = notifyID
		
		return retVal
		
	end

	script GetPackageRecordByKey
		
		function Assoc GetPackageInfoByKey( Object prgCtx, String packageKey )
		
			Assoc retVal = Assoc.CreateAssoc()
			
			return retVal
		end
	endscript
	
	public function Assoc SetAttrValuesByID( Object prgCtx, WAPIWORK work, Integer workID, Assoc attrData )
		
		Dynamic			eachArray
		RecArray		array = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		Integer			indx
		Boolean			ok = TRUE
		Object			wSession = prgCtx.WSession()
		Object			pkgType
		Assoc			data, retVal
		
		retVal.OK		=	TRUE
		retVal.errMsg	=	''
		
		data.Id = workID
		
		if !isError( array ) && isDefined( array ) && Length( array ) > 0
			
			for eachArray in array
				
				if IsFeature( eachArray, 'USERDATA' ) && IsFeature( eachArray.USERDATA, 'StepData' )
					
					for indx in Assoc.Keys( attrData )
						
						if IsFeature( eachArray.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ], indx )
							
							eachArray.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( indx ).Values = { attrData.( indx ) }
						end
					end
					
					data.content = eachArray.USERDATA.Content
				end
			end
		end
		
		ok = wSession.StartTrans()
		
		if ( ok )
			
			pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
			
			if ( IsDefined( pkgType ) )
				
				retVal = pkgType._UpdateAttributes( prgCtx, data )
			end
			
			if ( !wSession.EndTrans( retval.ok ) )
				ok = FALSE
			end
		   
		end
		
		retVal.OK = ok
		
		return retVal
	end
	
	public function Assoc SetAttrValuesByID_InSession( Object prgCtx, WAPIWORK work, Integer workID, Integer subWorkID, Integer taskID, Assoc attrData )
		
		Dynamic			eachArray, status, status2, packages, TaskData
		Integer			indx
		Boolean			ok = TRUE
		Object			wSession = prgCtx.WSession()
		Object			pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
		Assoc			retVal
		
		retVal.OK		=	TRUE
		retVal.errMsg	=	''
		
		WAPIWORK	work2 = wSession.AllocWork()
		status = WAPI.AccessWork( work2, workID, subWorkID )
			
		if ( !IsError( status ) )
			packages = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work2 )
			echo(packages)
		else
			return status
		end
		
		status2 = wSession.LoadTaskStatus( workID, subWorkID, taskID )
		
		if ( !IsError( status2 ) )
			taskData = status2[ 1 ]
			echo(taskData)
		else
			return status2
		end	
			
		if !isError( packages ) && isDefined( packages ) && Length( packages ) > 0
	
			for eachArray in packages
				
				if ( eachArray.Type == pkgType.fType ) && ( eachArray.SubType == pkgType.fSubType )
					
					for indx in Assoc.Keys( attrData )
						
						if IsFeature( eachArray.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ], indx )
							
							eachArray.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( indx ).Values = { attrData.( indx ) }
						end
					end
					
					retVal = $WFMain.WapiPkg.SaveWork(prgCtx, taskData, packages, work )
				end
			end
		end
		
		retVal.OK = ok
		return retVal
	
	end
	
	public function Assoc SetTaskDueDateValue( Object prgCtx, WAPIWORK work, Integer workID, Integer subWorkID, Integer taskID, String attrName )
		
		Dynamic			status, status2
		Object			wSession = prgCtx.WSession()
		WAPIWORK		work2 = wSession.AllocWork()
		Assoc			tmpVal, retVal = Assoc.CreateAssoc()
		
		retVal.OK		=	TRUE
		retVal.errMsg	=	''
		
		tmpVal = .GetAttrValueByID( prgCtx, work, .GetAttrID( attrName ) )
		
		if !( tmpVal.OK )
			return tmpVal
		end
		
		if !IsDefined( tmpVal.Data )
			return retVal
		end
		
		status2 = WAPI.AccessWork( work2, workID, subWorkID )
		
		if ( !IsError( status2 ) )
			$WFMain.WAPIPkg.LoadWorkData( prgCtx, work2 )
		else
			return status2
		end
		
		status = wSession.LoadTaskStatus( workID, subWorkID, taskID )
		
		if ( IsError( status ) )
			return status
		end	
		
		Object			dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT		LLConnect	=	dbConnect.fConnection
		
		String stmSQL = ' UPDATE WSubWorkTask SET SubWorkTask_DateDue_Min = :A1, SubWorkTask_DateDue_Max = :A2 ' + \
						' WHERE SubWorkTask_WorkID = :A3 AND SubWorkTask_SubWorkID = :A4 AND SubWorkTask_TaskID = :A5 '
		
		CAPI.Exec( LLConnect, stmSQL, tmpVal.Data, tmpVal.Data, workID, subWorkID, taskID )
		
		return retVal
	end
	
	public function assoc RenameWF( Object prgCtx, Record	mapInfo)
		
		Object	dapiCtx	= prgCtx.DSession()
		Assoc		attrData = Assoc{"ok":true, "value":Undefined}
		DAPINODE node		
		
		if isDefined(mapinfo.MAPINFO.CUSTOMDATA.wfinitiation.DocID)
			node = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, mapinfo.MAPINFO.CUSTOMDATA.wfinitiation.DocID )
			attrData.value = node.pName
		end
		return attrData
	end
	
	public function GetWFAttrValue( Assoc attrData, String attrName )
		
		Assoc		child
		List		values
		Integer		attrID
		List		retValues = undefined
		
		if ( IsDefined( attrData ) && IsDefined( attrData.Content ) && IsDefined( attrData.Content.RootSet ) )
			for child in attrData.Content.RootSet.Children
				if ( child.DisplayName == attrName )
					attrID = child.ID				
					if ( IsDefined( attrData.Content.RootSet.ValueTemplate ) )
						if ( IsDefined( attrData.Content.RootSet.ValueTemplate.Values ) )
							
							values = attrData.Content.RootSet.ValueTemplate.Values[ 1 ].( attrID ).Values
							
							if ( IsDefined( values ) && Length( values ) )
								retValues = values
							end
						end
					end
					break
				end
			end
		end
		return retValues
	end
	
	public function SetWFAttrValue( Assoc attrData, String attrName, List values )
		
		Assoc		child
		Integer		attrID
		List		retValues = undefined
		
		if ( IsDefined( attrData ) && IsDefined( attrData.Content ) && IsDefined( attrData.Content.RootSet ) )
			for child in attrData.Content.RootSet.Children
				if ( child.DisplayName == attrName )
					attrID = child.ID
					if ( IsDefined( attrData.Content.RootSet.ValueTemplate ) )
						if ( IsDefined( attrData.Content.RootSet.ValueTemplate.Values ) )
							 attrData.Content.RootSet.ValueTemplate.Values[ 1 ].( attrID ).Values = values
						end
					end
					if ( IsDefined( attrData.StepData.AttrData ) )
						if ( IsDefined( attrData.StepData.AttrData ) )
							attrData.StepData.AttrData.Values[ 1 ].( attrID ).Values = values
						end
					end
					break
				end
			end
		end
		return retValues
	end
	
	public function Dynamic RenameAttachment( \
		Object prgCtx, \
		WAPIWORK work, \
		Integer workID, \
		Integer subWorkID, \
		Integer taskID, \
		Integer returnSubWorkID, \
		Integer returnTaskID, \
		Dynamic extraData = Undefined )
		
		DAPISESSION dSession = prgCtx.DapiSess()
		Assoc retVal
		Record Attachments
		Record Attributes
		Integer i = 0
		Dynamic Rec
		RecArray ListOfNode
		Dynamic sheet
		retVal.OK = true
		
		RecArray wfData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		
		//parse work package
		for Rec in wfData
			if Rec.Subtype == 1
				Attachments = Rec
			end
			if Rec.Subtype == 3
				Attributes = Rec
				break
			end
		end
		//get list of documents in attachment
		Integer AttachID = Attachments.USERDATA
		DAPINODE AttachNode = DAPI.GetNodeByID(dSession, AttachID)
		ListOfNode = DAPI.ListContents(dSession, AttachNode.pVolumeId, AttachNode.pId,"WebNodes" )
		Dynamic llNode = $LLIApi.LLNodeSubsystem.GetItem(AttachNode.pSubType)
		Dynamic DocumentNumber = $KPOWFEXTENTION.Utils.GetWFAttrValue( Attributes.userdata, "Document Number" )
		Dynamic revision = $KPOWFEXTENTION.Utils.GetWFAttrValue( Attributes.userdata, "Revision" )
		Dynamic classcode = $KPOWFEXTENTION.Utils.GetWFAttrValue( Attributes.userdata, "Class Code" )
		
		if (classcode[1] == 'NTF')
			for sheet in ListOfNode
				DAPINODE SheetNode = DAPI.GetNodeByID(dSession, sheet.DataID)
				if (i==0)
					llnode.NodeRename(SheetNode, DocumentNumber[1])
					i=i+1
				else
					llnode.NodeRename(SheetNode, DocumentNumber[1]+" ("+Str.ValueToString(i)+")")
					i=i+1
				end
			end
		else
			for sheet in ListOfNode
				DAPINODE SheetNode = DAPI.GetNodeByID(dSession, sheet.DataID)
				if (i==0)
					llnode.NodeRename(SheetNode, DocumentNumber[1]+"_"+revision[1])
					i=i+1
				else
					llnode.NodeRename(SheetNode, DocumentNumber[1]+"_"+revision[1]+" ("+Str.ValueToString(i)+")")
					i=i+1
				end
			end
		end
		
		return (retval.OK)
	end
	
	public function Assoc InitiateWFfromItem(\
			object		prgCtx,\
			integer		MapID, \
			dapinode	itemNode, \
			Assoc 		options = Undefined	)
		
		dynamic		mapDapi
		object		dapiCtx	= prgCtx.DSession()
		assoc		res
		
		mapDapi = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, MapID )
		
		if( isError( mapDapi ) )
			return assoc{"ok":false, "errMsg" : Error.ErrorToString( mapDapi ) }
		end
		Object tmpData = $WFMain.WFMapPkg.SetMapTempStorage( \
				prgCtx, \
				mapDapi, \
				0, \
				Undefined, \
				Undefined, \
				true )
		Record		  mapInfo = tmpData.mapInfo
		
		string WFName =  itemNode.pNAME
		if isDefined(options) && isFeature(options, "wfName")
			WFName = options.wfName
		end
		
		
		//Add docID to CustomData
		if !(IsDefined(mapInfo) \
			&& isFeature(mapInfo, 'MAPINFO') \
			&& isDefined(mapInfo.MAPINFO) \
			&& isFeature(mapInfo.MAPINFO, 'CUSTOMDATA') \
			&& isDefined(mapInfo.MAPINFO.CUSTOMDATA))
			
			return assoc{ "ok" : false, "errMsg" : "Initiation error.Something went wrong. Error retrieving data to launch the business process.." }
		end
		
		if IsDefined(itemNode)
			Assoc wfinitiation = Assoc.CreateAssoc()
			wfinitiation.DocId = itemNode.pID
			wfinitiation.DocVersion = itemNode.pVERSIONNUM
			mapInfo.MAPINFO.CUSTOMDATA.wfinitiation = wfinitiation
		end
		
		while Str.ByteLength(WFName) > 248
			WFName = WFName[1:length(WFName) - 1]
		end
		
		mapInfo.mapInfo.TITLE = WFName
		
		//Add Link on compound to attach WF
		
		Object	attchObj = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
		Object	attrObj = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
		
		Record p
		
		for p in mapInfo.WORK_PACKAGES
			if ( { p.Type, p.SubType } == { attchObj.fType, attchObj.fSubType } )
				// attachments
				if( isUndefined( p.USERDATA ) )
					return assoc{ "ok" : false, "errMsg" : "Initiation error. May be we haven't sufficient permissions." }
					break
				end
				
				Dynamic attachFolder = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, p.USERDATA, TRUE )
				
				if IsError(attachFolder)
					return assoc{ "ok" : false, "errMsg" : Error.ErrorToString( attachFolder ) }
				end
				
				res = $WFInitiateFromItem.Utils.CreateAlias( prgCtx, itemNode.pID, attachFolder )
				if( !res.ok )
					return res
				end 
				
			elseif ( { p.Type, p.SubType } == { attrObj.fType, attrObj.fSubType } )
				//attributes
				if isDefined(options) && isFeature(options, "wfAttributes")
					String attrName
					for attrName in Assoc.Keys(options.wfAttributes)
						Assoc currentAttribute
						for currentAttribute in p.USERDATA.Content.RootSet.Children
							if currentAttribute.Name == attrName
								p.USERDATA.Content.RootSet.ValueTemplate.Values[1].(currentAttribute.ID).values = options.wfAttributes.(attrName)
							end
						end
					end
				end
			end
		end
		
		res = $WebWork.WFPkg.StartWorkflow( prgCtx, mapInfo, MapID)
		if IsError(res) || !res.ok
			return assoc{"ok":res.ok, "errMsg" : res.ErrMsg }
		end
		
		return assoc{ "ok" : true, "data" : res.WorkID, "errMsg" : undefined }
	end
	
	public function Assoc InitiateWF(\
			object		prgCtx,\
			integer		MapID, \
			string		WFName, \
			string		userName = undefined
			)
		
		assoc		res
		
		if( isDefined( userName ) )
			
			res = $KPOFIN.Utils.getUserSession(prgCtx, userName )
			
			if !res.ok
				return res
			end
			
			prgCtx = res.data
		end
		
		dynamic		mapDapi
		object		dapiCtx	= prgCtx.DSession()
		
		
		mapDapi = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, MapID )
		
		if( isError( mapDapi ) )
			return assoc{"ok":false, "errMsg" : Error.ErrorToString( mapDapi ) }
		end
		Object tmpData = $WFMain.WFMapPkg.SetMapTempStorage( \
				prgCtx, \
				mapDapi, \
				0, \
				Undefined, \
				Undefined, \
				true )
		Record		  mapInfo = tmpData.mapInfo
		
		while Str.ByteLength(WFName) > 248
			WFName = WFName[1:length(WFName) - 1]
		end
		
		mapInfo.mapInfo.TITLE = WFName
		
		res = $WebWork.WFPkg.StartWorkflow( prgCtx, mapInfo, MapID)
		if IsError(res) || !res.ok
			return assoc{"ok":res.ok, "errMsg" : res.ErrMsg }
		end
		
		return assoc{ "ok" : true, "data" : res.WorkID, "errMsg" : undefined }
	end
	
	public function  CopyPermissionFromParent( Object prgCtx, DAPINODE aliasNode, Dynamic parentNode )
		
		Object		llnodeParent = $LLIApi.LLNodeSubsystem.GetItem( parentNode.pSubtype )	
		Object		llnodeAlias = $LLIApi.LLNodeSubsystem.GetItem( aliasNode.pSubtype )	
		Dynamic		right
		Dynamic		rightList
		
		if isDefined(llnodeParent) && isDefined(llnodeAlias)
			rightList = llnodeParent.NodeRightsGet(parentNode)
				if isDefined(rightList.Rights) && Length(rightList.Rights)>0
					for right in rightList.Rights
						if (right.PermType == 0)
							llnodeAlias.NodeRightAdd( aliasNode, right.RightID, right.Permissions)
						end
					end
				end
		end
	end
	
	public function Dynamic SetWorkflowAttribs()
		
		Integer		shift = 1
		
		.fWorkflowAttribs = Assoc.CreateAssoc()
		
		//----------------------------------------------------------------------------
		//  Initial Processing Workflow
		//----------------------------------------------------------------------------
		
		.fWorkflowAttribs.PacketKey 							= (shift + 1)
		.fWorkflowAttribs.PacketName							= (shift + 2)
		.fWorkflowAttribs.TransferFileRegistrationNumber		= (shift + 3)
		.fWorkflowAttribs.DateSent								= (shift + 4)
		.fWorkflowAttribs.DateReceived							= (shift + 5)
		.fWorkflowAttribs.SentBy								= (shift + 6)
		.fWorkflowAttribs.ReceivedBy							= (shift + 7)
		.fWorkflowAttribs.ProjectCode							= (shift + 8)
		.fWorkflowAttribs.ProjectName							= (shift + 9)
		.fWorkflowAttribs.SubprojectCode						= (shift + 10)
		.fWorkflowAttribs.SubprojectName						= (shift + 11)
		.fWorkflowAttribs.ContractorName						= (shift + 12)
		.fWorkflowAttribs.ExternalOrganization					= (shift + 13)
		.fWorkflowAttribs.Performer								= (shift + 14)
		.fWorkflowAttribs.Notification							= (shift + 15)
		.fWorkflowAttribs.AdditionalDataForNotification			= (shift + 16)
		.fWorkflowAttribs.PreviousStepResult					= (shift + 17)
		.fWorkflowAttribs.FindTransferFileStepResult			= (shift + 18)
		.fWorkflowAttribs.TransferFileProcessionStepResult		= (shift + 19)
		.fWorkflowAttribs.AutoValidationStepResult				= (shift + 20)
		.fWorkflowAttribs.UserValidationStepResult				= (shift + 21)
		.fWorkflowAttribs.CollationStepResult					= (shift + 22)
		.fWorkflowAttribs.Curator								= (shift + 14)
		
		//----------------------------------------------------------------------------
		//  Review & Approve Workflow
		//----------------------------------------------------------------------------
		
		shift = 1
		
		.fWorkflowAttribs.RevAppr_PacketName					= (shift + 1)
		.fWorkflowAttribs.RevAppr_PacketRegistrationNumber		= (shift + 2)
		.fWorkflowAttribs.RevAppr_DateReceived					= (shift + 3)
		.fWorkflowAttribs.RevAppr_Project						= (shift + 4)
		.fWorkflowAttribs.RevAppr_Subproject					= (shift + 5)
		.fWorkflowAttribs.RevAppr_ExternalOrganization			= (shift + 6)
		.fWorkflowAttribs.RevAppr_Approvers						= (shift + 7)
		.fWorkflowAttribs.RevAppr_Supervisor					= (shift + 8)
		.fWorkflowAttribs.RevAppr_Affirmant						= (shift + 9)
		.fWorkflowAttribs.RevAppr_ReviewDueDate					= (shift + 10)
		.fWorkflowAttribs.RevAppr_ApproveDueDate				= (shift + 11)
		.fWorkflowAttribs.RevAppr_AffirmationDueDate			= (shift + 12)
		.fWorkflowAttribs.RevAppr_SendingToContractorDueDate	= (shift + 13)
		.fWorkflowAttribs.RevAppr_Comment						= (shift + 14)
		.fWorkflowAttribs.RevAppr_AdditionalDataForNotification	= (shift + 15)
		.fWorkflowAttribs.RevAppr_Notification					= (shift + 16)
		.fWorkflowAttribs.RevAppr_SubWorkId						= (shift + 17)
		.fWorkflowAttribs.RevAppr_CommentsGroup					= (shift + 18)
		.fWorkflowAttribs.RevAppr_TitleID						= (shift + 19)
		.fWorkflowAttribs.RevAppr_Transfer_File_ID				= (shift + 20)
		.fWorkflowAttribs.RevAppr_FTP_Folder					= (shift + 22)
		
		//----------------------------------------------------------------------------
		//  Create & Send Workflow
		//----------------------------------------------------------------------------
		
		shift = 1
		
		.fWorkflowAttribs.CreateSend_PacketName					= (shift + 1)
		.fWorkflowAttribs.CreateSend_PacketRegistrationNumber	= (shift + 2)
		.fWorkflowAttribs.CreateSend_Project					= (shift + 3)
		.fWorkflowAttribs.CreateSend_Subproject					= (shift + 4)
		.fWorkflowAttribs.CreateSend_Receiver					= (shift + 5)
		.fWorkflowAttribs.CreateSend_Supervisor					= (shift + 6)
		.fWorkflowAttribs.CreateSend_ApproveDueDate				= (shift + 7)
		.fWorkflowAttribs.CreateSend_ReviewDueDate				= (shift + 8)
		.fWorkflowAttribs.CreateSend_SendingToContractorDueDate	= (shift + 9)
		.fWorkflowAttribs.CreateSend_AdditionalDataForNotification = (shift + 10)
		.fWorkflowAttribs.CreateSend_Notification				= (shift + 11)
		.fWorkflowAttribs.CreateSend_Transfer_File_ID			= (shift + 12)
		.fWorkflowAttribs.CreateSend_CommentsGroup				= (shift + 13)
		.fWorkflowAttribs.CreateSend_TitleID					= (shift + 14)
		.fWorkflowAttribs.CreateSend_FTP_Folder					= (shift + 15)
		
		//----------------------------------------------------------------------------
		//  Internal Processing Workflow
		//----------------------------------------------------------------------------
		
		shift = 1
		
		.fWorkflowAttribs.Internal_Sender						= (shift + 1) 
		.fWorkflowAttribs.Internal_Receiver						= (shift + 2)
		.fWorkflowAttribs.Internal_Date							= (shift + 3)
		//.fWorkflowAttribs.Internal_AdditionalDataForNotification= (shift + 4)
		.fWorkflowAttribs.Internal_Notification					= (shift + 5)
		.fWorkflowAttribs.Internal_ReviewDueDate				= (shift + 6)
		
		//----------------------------------------------------------------------------
		// Contract Review & Approve Workflow
		//----------------------------------------------------------------------------
		
		shift = 1
		
		.fWorkflowAttribs.ConAppr_Contract						= (shift + 1)
		.fWorkflowAttribs.ConAppr_DateReceived					= (shift + 2)
		.fWorkflowAttribs.ConAppr_Approvers						= (shift + 3)
		.fWorkflowAttribs.ConAppr_Supervisor					= (shift + 4)
		.fWorkflowAttribs.ConAppr_Affirmant						= (shift + 5)
		.fWorkflowAttribs.ConAppr_ReviewDueDate					= (shift + 6)
		.fWorkflowAttribs.ConAppr_ApproveDueDate				= (shift + 7)
		.fWorkflowAttribs.ConAppr_AffirmationDueDate			= (shift + 8)
		.fWorkflowAttribs.ConAppr_SendingToContractorDueDate	= (shift + 9)
		.fWorkflowAttribs.ConAppr_Comment						= (shift + 10)
		.fWorkflowAttribs.ConAppr_AdditionalDataForNotification	= (shift + 11)
		.fWorkflowAttribs.ConAppr_Notification					= (shift + 12)
		.fWorkflowAttribs.ConAppr_SubWorkId						= (shift + 13)
		.fWorkflowAttribs.ConAppr_CommentsGroup					= (shift + 14)
		.fWorkflowAttribs.ConAppr_TitleID						= (shift + 15)
		.fWorkflowAttribs.ConAppr_Transfer_File_ID				= (shift + 16)
		// 24
		.fWorkflowAttribs.ConAppr_Supplier						= (shift + 18)
		.fWorkflowAttribs.ConAppr_PacketName					= (shift + 19)
		.fWorkflowAttribs.ConAppr_PacketRegistrationNumber		= (shift + 20)
		.fWorkflowAttribs.ConAppr_FTP_Folder					= (shift + 21)
		
		//----------------------------------------------------------------------------
		//  Initial Processing Workflow
		//----------------------------------------------------------------------------
		
		.fWorkflowAttribs.ConIn_PacketKey 							= (shift + 1)
		.fWorkflowAttribs.ConIn_PacketName							= (shift + 2)
		.fWorkflowAttribs.ConIn_TransferFileRegistrationNumber		= (shift + 3)
		.fWorkflowAttribs.ConIn_DateSent							= (shift + 4)
		.fWorkflowAttribs.ConIn_DateReceived						= (shift + 5)
		.fWorkflowAttribs.ConIn_SentBy								= (shift + 6)
		.fWorkflowAttribs.ConIn_ReceivedBy							= (shift + 7)
		.fWorkflowAttribs.ConIn_ProjectCode							= (shift + 8)
		.fWorkflowAttribs.ConIn_ProjectName							= (shift + 9)
		.fWorkflowAttribs.ConIn_SubprojectCode						= (shift + 10)
		.fWorkflowAttribs.ConIn_SubprojectName						= (shift + 11)
		.fWorkflowAttribs.ConIn_ContractorName						= (shift + 12)
		.fWorkflowAttribs.ConIn_ExternalOrganization				= (shift + 13)
		.fWorkflowAttribs.ConIn_Performer							= (shift + 14)
		.fWorkflowAttribs.ConIn_Notification						= (shift + 15)
		.fWorkflowAttribs.ConIn_AdditionalDataForNotification		= (shift + 16)
		.fWorkflowAttribs.ConIn_PreviousStepResult					= (shift + 17)
		.fWorkflowAttribs.ConIn_FindTransferFileStepResult			= (shift + 18)
		.fWorkflowAttribs.ConIn_TransferFileProcessionStepResult	= (shift + 19)
		.fWorkflowAttribs.ConIn_AutoValidationStepResult			= (shift + 20)
		.fWorkflowAttribs.ConIn_UserValidationStepResult			= (shift + 21)
		.fWorkflowAttribs.ConIn_CollationStepResult					= (shift + 22)
		.fWorkflowAttribs.ConIn_Curator								= (shift + 14)
		return undefined
	end
	
	override script Startup
	
		//
		// ============ Livelink V8.0 Startup Code is below =========
		//
		
		//
		// Initialize globals object
		//
		
		Object	globals = $Pmedocswfextention = .Globals.Initialize()
		
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		//.SetInitialProcessingAttribs()
		
		
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'WFExtention', 'WF Extention', 'm.naumenko', '', '2014/11/18' ) )
		
	endscript
end
