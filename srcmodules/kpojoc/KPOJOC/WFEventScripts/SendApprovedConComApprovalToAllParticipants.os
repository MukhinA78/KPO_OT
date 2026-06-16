package KPOJOC::WFEventScripts

public object SendApprovedConComApprovalToAllParticipants inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_SendApprovedConComApprovalToAllParticipants = 'KPO: Send approved ConCom Approval to all participants of WF'
	override	Boolean	fEnabled = true
	
	public Script KPO_SendApprovedConComApprovalToAllParticipants
		function assoc KPO_SendApprovedConComApprovalToAllParticipants( \ 
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession()
			Object	dapiCtx	= prgCtx.DSession()
			dynamic step, taskInfo
			assoc	stepsData = $kpowfextention.WFUtils.getWFStepsHeadersByTaskID( prgCtx, workid, subworkid, taskid )
			integer iterTaskID 
			list	eMailsList
			
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \ 
									WorkID, \
									SubWorkID, \
									TaskID )
			if IsError(currentTaskInfo)
				return assoc{"ok":false, "errMsg":Str.String(currentTaskInfo)}
			end
			Integer mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			DAPINODE mainNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if  isUndefined( mainNode ) or isError ( mainNode )
				return assoc{"ok":false, "errMsg":"Can't get mainDoc node: " + Str.String( mainNode ) }
			end 
			string sqlStr = str.format( "select [DataID] from [DTree] where [ParentID] = ( select top 1 [DataID] from [DTree] where [ParentID]=%1 and [SubType]=0 and [Name]=N'%2')", mainNode.pParentID, "Attachment" )
			assoc attachedData = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !attachedData.ok )
				return assoc{"ok":false, "errMsg":"Can't get Attachment folder" }
			end
			RecArray.AddRecord( attachedData.data, { mainDocID } )
			for step in stepsData.data
				iterTaskID = step.StepID
				
				taskInfo = wapiCtx.LoadTaskStatus( \
					WorkID, \
					SubWorkID, \
					iterTaskID \
				)
				if IsError(taskInfo)
					continue
				end
				
				assoc conComSettings = $KPOJOC.ResolutionsUtils.GetConComSettings( prgCtx )
				dynamic requiredKMGK = $kpowfextention.WFUtils.GetAttrValueByID( prgCtx, work, conComSettings.requiredKMGK_ID )
				string crStepName = taskInfo[ 1 ].SubWorkTask_Title
				if(crStepName == "NOPs KMG-K" && !requiredKMGK.data )
					continue
				end
				
				assoc emailData = $kpowfextention.WFUtils.getStepPerformerEmailByID( prgCtx, taskInfo[1].SubWorkTask_PerformerID )
				if( emailData.ok )
					eMailsList = list.setAdd( eMailsList, emailData.data )
				end
			end
			string title = currentTaskInfo[1].SubWork_Title
			
			//cc
			Dynamic packData = $KPOJOC.WFUtils.GetWorkPackages(prgCtx, WorkID, SubWorkID, TaskID)
			List cc = {}
			if packData.ok
				cc = $KPOJOC.WFUtils.GetCC(packData.data)
			end
			
			string	messageBody =	"Dear all,<br><br>" + \
								"Please find attached a copy of the fully approved ConCom Approval on %1. <br><br>" + \
								"Kind regards,<br>" + \
								"Corporate Governance Controller"
			$KPOJOC.ResolutionsUtils.sendToAllParticipantsWF( prgCtx, mainDocID, stepsData, eMailsList, title, cc, "Signed ConCom approval: %1", messageBody )
			
			return assoc{"ok":true}
		end
		
		function String _PutDataInFile(	\
		 	Dynamic		data, \
		 	string		tempPath, \
		 	Boolean		isBin )
		
			File		f
			String		fileSpec, fileName	
			
			if ( isBin )
				fileName = "bin"
			else
				fileName = "msg"
			end
			
			fileSpec = Str.Format(	"%1%2-%3-%4.%5", \
								 	tempPath, \
									System.ThreadID(),\
									Date.Tick(), \	
									Date.DateInteger( Date.Now() ), \
									fileName )
			
			if ( isBin )
				f = File.Open( fileSpec, File.WriteBinMode )
			else
				f = File.Open( fileSpec, File.WriteMode )
			end
		
			if ( IsNotError( f ) )
				if ( isBin )
					File.WriteBytes( f, data )
				else
					File.Write( f, data )
				end
				File.Close( f )
			end
			return fileSpec
		end
		
		function assoc getNodeBytes( dapinode node )
			DAPIVERSION dVers = DAPI.GetVersion(node, 0)
			object llNode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
			dynamic res = llNode.CheckFetchVersion(node, dVers)
			node = res.Node
			dVers = res.Version
			DAPISTREAM dStream = DAPI.OpenReadVerStream(dVers)
			integer size = dVers.pFileDataSize
			Bytes nodeData = DAPI.VerStreamRead(dStream, size)
			DAPI.VerStreamClose( dVers, dStream )
			return assoc{"ok":true,"data":assoc{"size":size, "bytes":nodeData}}
		end
	endscript
end
