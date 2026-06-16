package KPOFIN::WebNodeCmd::Edit

public Object Assignment inherits WEBEDIT::WebNodeCmds::WebEditOpenDocument
	
	override	String	fName = "Assignment"
	override	String	fShortName = "Assignment"
	override	Boolean	fEnabled = true
	override    Boolean fIncludeNextUrl = true
	
	override function Boolean _SubclassIsEnabled(\
		Object		prgCtx,\
		Dynamic		node,\
		Dynamic		parent		= Undefined )
		
		if ( node.SubType != 144 || node.ParentSubType != 136 )
			return false
		end
		
		.fName = "Assignment"
		.fShortName = "Assignment"
		
		dynamic FCApproveSettings = $KPOFIN.Utils.getFCApprovalSettings( prgCtx )
		
		String query = "select 	distinct iwf.NodeID [InitNodeID], WMap.Map_MapObjID, " + \
		"				dt.Name WfMapName, " + \
		"				WMap.Map_Title InitiatedWFName, " + \
		"				ww.Work_ManagerID, " + \
		"				case kuma.Type " + \
		"					when 1 then '(G) ' + isnull( kuma.Name, '' ) " + \
		"					when 0 then	'(U) ' + isnull( kuma.LastName, '' ) + ' ' +isnull( kuma.FirstName, '' ) + ' (' + isnull( kuma.Name, '' ) + ')' " + \
		"				end ManagerName, " + \
		"				ww.Work_OwnerID, " + \
		"				case kuow.Type " + \
		"					when 1 then '(G) ' + isnull( kuow.Name, '' ) " + \
		"					when 0 then	'(U) ' + isnull( kuow.LastName, '' ) + ' ' +isnull( kuow.FirstName, '' ) + ' (' + isnull( kuow.Name, '' ) + ')' " + \
		"				end OwnerName, " + \
		"				WSubWork.SubWork_WorkID WorkID, " + \
		"				WSubWork.SubWork_SubWorkID SubWorkID, " + \
		"				WSubWorkTask.SubWorkTask_TaskID TaskID, " + \
		"				WSubWorkTask.SubWorkTask_Title Task_Title, " + \
		"				WSubWorkTask.SubWorkTask_DateReady DateInitiatedTask, " + \
		"				ww.Work_DateInitiated DateInitiatedWF, " + \
		"				WSubWorkTask.SubWorkTask_PerformerID PerformerID, " + \
		"				case ku.Type " + \
		"					when 1 then '(G) ' + ku.Name " + \
		"					when 0 then	'(U) ' + ku.LastName + ' ' + ku.FirstName + ' (' + ku.Name + ')' " + \
		"				end PerformerName, " + \
		"				case when WSubWork.SubWork_Status = 1 then 'Assigned' else  str(WSubWork.SubWork_Status) end Task_status, " + \
		"				case when ww.Work_Status = 2 then 'In progress' end WF_status " + \
		"from WMap " + \
		"inner join WSubWork on WSubWork.SubWork_MapID = WMap.Map_MapID " + \
		"inner join WSubWorkTask WSubWorkTask on WSubWorkTask.SubWorkTask_WorkID = WSubWork.SubWork_WorkID " + \
		"										and WSubWorkTask.SubWorkTask_DateReady is not null " + \
		"										and WSubWorkTask.SubWorkTask_DateDone is null " + \
		"inner join WWork ww on	ww.Work_WorkID = WSubWork.SubWork_WorkID " + \ 
		"						and ww.Work_Status != -2/*Stoped*/ " + \
		"left join KUAF ku on ku.ID = WSubWorkTask.SubWorkTask_PerformerID " + \
		"left join KUAF kuow on kuow.ID = ww.Work_OwnerID " + \
		"left join KUAF kuma on kuma.ID = ww.Work_ManagerID " + \
		"left join DTree dt on dt.DataID = WMap.Map_MapObjID " + \
		"inner join KPO_InitiateWF_Data iwf on iwf.NodeID = %1 and iwf.WorkID=WSubWork.SubWork_WorkID " + \
		
		"inner join KUAFChildren pf on  ( (pf.ChildID = %2/* u prgCtx */ and ku.ID = pf.ChildID ) or (pf.ID = %2 and ku.ID = pf.ID/* u prgCtx */ ) ) " + \ 
		
		"where	(1=1) " + \
		"		and WMap.Map_MapObjID is not null " + \
		"		and WMap.Map_MapObjID = %3 " + \
		"		and WSubWorkTask.SubWorkTask_PerformerID is not null"
		
		query = str.format( query, node.DataID, prgCtx.fUserID, FCApproveSettings.FCApproveMapID )
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false)
		if !res.ok
			return false
		end
		if Length(res.data) == 0
			return false
		end
		
		
		.fQueryString = str.format( "func=work.EditTaskHeader&workid=%1&subworkid=%2&taskid=%3", \
			//node.DataID, \
			res.data[1].WorkID, \
			res.data[1].SubWorkID, \
			res.data[1].TaskID \
		)
		
				
		return .fEnabled
	end
end