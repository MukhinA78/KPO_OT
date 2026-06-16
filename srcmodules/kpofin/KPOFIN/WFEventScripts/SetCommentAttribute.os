package KPOFIN::WFEventScripts

public object SetCommentAttribute inherits KPOFIN::WFEventScripts::EventScripts
	public		String	fKPO_SetCommentAttribute = 'KPO FIN: Set comment attribute after WF finish'
	override	Boolean	fEnabled = true
	
	public script KPO_SetCommentAttribute
		
		function assoc KPO_SetCommentAttribute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			prgCtx = $sscommon.Utils.getAdminPrgCtx()
			Object		wapiCtx = prgCtx.WSession()
			Object		dapiCtx	= prgCtx.DSession()
			
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
									WorkID, \
									SubWorkID, \
									TaskID )
			if IsError(taskInfo)
				return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
			end
			
			integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
			dapinode mainDoc = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, mainDocID )
			if  isUndefined( mainDoc ) or isError ( mainDoc )
				return assoc{"ok" : true, "errMsg" : "Cant get mainDoc node: " + Str.String(mainDoc) }
			end
			
			object	llNode = $LLIAPI.LLNodeSubsystem.GetItem( mainDoc.pSubType )
			assoc	nodeData = llnode.NodeCategoriesGet( mainDoc )
			dynamic	attrData = nodeData.AttrData
			
			dynamic settings = $KPOFIN.Utils.getSettings( prgCtx )
			integer catID = settings.FinanceInvoicesCategoryID,
					attrID = settings.CommentAttributeID
			
			recarray commentsData = $kpowfextention.WFUtils.getTaskCommentHistory( prgCtx, workID, subWorkID, taskID, work, taskInfo )
			string comments = ""
			dynamic com
			for com in commentsData
				if( com.COMMENTS )
					comments += str.format("%1 : %2 : %3 : %4 %5", com.STEPNAME, com.USERNAME, Date.DateToString( com.DATESAVED, '%Y-%m-%dT%H:%M:%S' ), com.COMMENTS, Str.EOL() )
				end
			end
			if( comments )
				$SSCOMMON.Utils.SetAttrValue(
					attrData,
					catID,
					attrID,
					comments )
				
				llNode.NodeCategoriesUpdate( mainDoc, attrData )
			end
			return assoc{"ok" : true, "errMsg" : "" }
		end
	endscript
end