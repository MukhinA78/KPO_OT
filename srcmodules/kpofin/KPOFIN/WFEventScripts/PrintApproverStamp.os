package KPOFIN::WFEventScripts

public object PrintApproverStamp inherits KPOFIN::WFEventScripts::EventScripts
	public		String	fKPO_Approver_Stamp = 'KPO FIN: Print Approver Stamp'
	override	Boolean	fEnabled = true
	
	public script KPO_Approver_Stamp
	
		function assoc KPO_Approver_Stamp( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			dynamic dispositionData = $WFMain.WAPIPkg.GetDispositionData( prgCtx,	workID,	taskID )
			string disposition = dispositionData[1].Value
			if( disposition == 'Cancel' )
				return assoc{"ok" : true, "errMsg" : "" } 
			end
			
			recarray	workPackages = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			assoc attrVals, data
			data.Id = workID
			list attrDefs
			dynamic r
			if !isError( workPackages ) && isDefined( workPackages ) && Length( workPackages ) > 0
				for r in workPackages
					Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
					if ( IsDefined( dataType ) )
						if( dataType.OSName == 'WFAttributes' )
							
							data.content = r.USERDATA.Content
							attrDefs = data.content.RootSet.Children
							attrVals = data.content.RootSet.ValueTemplate.Values[ 1 ]
						end
					end
				end
			end
						
			Object		wapiCtx = prgCtx.WSession()
			Object		dapiCtx	= prgCtx.DSession()
			
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
									WorkID, \
									SubWorkID, \
									TaskID )
			if IsError(taskInfo)
				return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
			end
			String taskTitle = taskInfo[1].SubWorkTask_Title
			string postfix = Str.Elements(taskTitle, " ")[1]
			
			
			//calculate position
			Integer position = 0
			List checkedAttrs = {}
			for r in attrDefs
				if( r.Name == "Require_FC_approve" )
					continue
				end
				if IsDefined(Str.LocateI(r.Name, "Require")) && attrVals.( r.ID ).Values[ 1 ] == true
					checkedAttrs = {@checkedAttrs, r.Name}
				end
			end
			
			if postfix == "FC"
				position = length(checkedAttrs) + 1
			else
				checkedAttrs = List.Sort(checkedAttrs)
				String attrName
				for attrName in checkedAttrs
					position += 1
					if Str.Locate(attrName, postfix)
						break
					end
				end
			end
					
			Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
			DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if  isUndefined( mainDoc ) or isError ( mainDoc )
				return assoc{"ok" : false, "errMsg" : "Cant get mainDoc node: " + Str.String(mainDoc) } 
			end
			assoc res = assoc{"ok" : true, "errMsg" : "" } 
			
			if( disposition == "Reviewed" )
				res = $KPOFIN.Utils.printProcess( prgCtx, mainDoc, position, "green", "Reviewed " + postfix)
			elseif ( disposition == "Agreed")
				res = $KPOFIN.Utils.printProcess( prgCtx, mainDoc, position, "green", "Agreed with " + postfix )
			else
			//	res = $KPOFIN.Utils.printProcess( prgCtx, mainDoc, position, "red", "Reject by " + postfix )
			end
			
	
			
			return res
		end
	endscript
end