package KPOFIN::RestAPIs2

public Object uploadAssyncReport inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "uploadAssyncReport"
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		Object	logger = $kpofin.Logger
		
		logger.logInfo("REST/uploadAssyncReport:Start")
		
		assoc uRes = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !uRes.ok
			
			logger.logError("REST/uploadAssyncReport:finish, Status:ERROR, ErrorMessage: Can't get User by  %userAcc%", assoc{"userAcc":self.fEnvelope.userAcc})
			return
		end
		
		Object userPrgCtx = uRes.data
		
		String userName = userPrgCtx.fUSession.fUserName
		dynamic	ts = $KPOFIN.Utils.getFCOrigDocTrackSettings(prgCtx)
		Assoc fileInfo = Assoc.CreateAssoc()
				
		fileInfo.file_filename = self.fEnvelope.file_fileName
		fileInfo.file_content_type = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
		fileInfo.file = self.fEnvelope.file
		
		Dynamic parentNode = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, ts.asyncReportFolderID )
		String reportFileName = Date.DateToString(Date.Now(), "%Y-%m-%d") + "-" + userName + "-OrigDocTrackerReport.xlsx"
		Dynamic newNode = DAPI.GetNode(reportFileName, parentNode, false)
		
		assoc res
		if (isUndefined( newNode) || isError( newNode ))
			
			res = $KPOFIN.Utils.CreateNode(prgCtx, parentNode, reportFileName, fileInfo)
			newNode = res.value
		else
			
			Assoc versionInfo  = Assoc.CreateAssoc()
			versionInfo.filename = reportFileName
			versionInfo.mimeType = fileInfo.file_content_type
			versionInfo.VersionFile =  fileInfo.file
			versionInfo.platform = DAPI.PLATFORM_WINDOWS
				
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(144)
				
			res = llnode.NodeAddVersion(newNode, versionInfo)
		end
				
		File.Delete(fileInfo.file)
			
		if(!res.ok)
			
			logger.logError("REST/uploadAssyncReport:finish, Status:ERROR, ErrorMessage: %message%", assoc{"message":"Can't get new node."})
			return
		end
		
		Dynamic userResult = UAPI.GetUserByID( prgCtx.uSession().fSession , userPrgCtx.fUSession.fUserId)
		
		.setPermissions(prgCtx, newNode, {userPrgCtx.fUSession.fUserId})
		
		String userEmail = userResult[1].MailAddress
		String reportLink = ts.ECMSystemUrl + str.format("?func=ll&objId=%1&objAction=download", newNode.pID)
		res = $KPONOTIFICATIONS.Utils.sendMessage( \
				prgCtx, \
				{userEmail}, \	// List	to
				{}, \			// List	cc
				"notifyAgent@kpo.kz", \//from
				"Dear user. <br>You have recently started generating a report. <br>" + \
				str.format("The report is ready. To view or download, follow the <a href='%1'>link</a>:<br>", reportLink) +\
				"<br>All the best, and thank you!", \
				"New Original Tracker Report has been generated")
		if (res.ok)
			
			logger.logInfo("REST/uploadAssyncReport:finish, Status:SUCCESS")
		else
			
			logger.logError("REST/uploadAssyncReport:finish, Status:ERROR, ErrorMessage: %message%", assoc{"message":res.errMsg})
		end
	end

	function dynamic setPermissions(object prgCtx, dapinode node, List rightIDs, Integer permissions = 0, boolean forceAdmin = false)
		
		object	dapiCtx 
		if forceAdmin
			dapiCtx	= $sscommon.Utils.GetAdminPrgCtx().DSession()
			node = DAPI.GetNodeById(dapiCtx.fSession, DAPI.BY_DATAID, node.pID)
		else
			dapiCtx	= prgCtx.DSession()
		end		
		
		object llnode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
		
		list		changeList = {}
		assoc		addEntry
		integer		rightID
		for rightID in rightIDs
			addEntry = Assoc.CreateAssoc()
			addEntry.Type = $LLIApi.UpdateRightAdd	//	Add ACL.
			addEntry.PermType = DAPI.PERMTYPE_ACL
			addEntry.RightID = rightID
			if permissions == 0
				addEntry.Permissions = $PSee | $PSeeContents
			else
				addEntry.Permissions = permissions
			end
			
			changeList = {@changeList, addEntry}
		end
		
		llnode.NodeRightsUpdate(node, changeList)
		return true
	end
end
