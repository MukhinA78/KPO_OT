package WAREHOUSEDOCS::WFEventScripts

public object GrantPermitOnCompound inherits WAREHOUSEDOCS::WFEventScripts::EventScripts
	public		String	fKPO_GrantPermissions = 'KPO : WAREHOUSE : MRR : Grant Permissions (Obsolete)'
	override	Boolean	fEnabled = true
	
	public Script KPO_GrantPermissions
		function assoc KPO_GrantPermissions( \ 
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
			Record Attributes
			Dynamic Rec, status, child
			Integer mainDocID
			String query
			
			// get compound
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \ 
								WorkID, \
								SubWorkID, \
								TaskID )
								
			if IsError(currentTaskInfo)
				return assoc{"ok":false, "errMsg":Str.String(currentTaskInfo)}
			end
			if IsDefined(currentTaskInfo[1].Work_CustomData.wfinitiation.DocID)
				mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			end
			
			DAPINODE mainNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			
			if  isUndefined( mainNode ) or isError ( mainNode )
				return assoc{ "ok" : false, "errMsg" : "Can't get mainDoc node: " + Str.String( mainNode ) }
			end
			
			// get groups for the distribution of rights
			RecArray wfData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			for Rec in wfData
				if Rec.Subtype == 3
					Attributes = Rec
					break
				end
			end
			
			Dynamic groups = $kpowfextention.WFUtils.GetWFAttrValue( Attributes.userdata, "SMCS" )
			
			query = "select d.DataID from DTree d where d.ParentID = "+Str.ValueToString(mainNode.pID)
			Dynamic dbresults = $SSCOMMON.Utils.execSQL( prgCtx, this, query )
			//add permissions
			
			Object	llNode = $LLIApi.LLNodeSubsystem.GetItem( mainNode.pSubtype )
			
			if isDefined(groups)
				for Rec in groups
					status = llnode.NodeRightAdd( mainNode, Rec, DAPI.FULL_PERM_MASK )
					for child in dbresults.data
						DAPINODE ChildNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, child.DataID)
						status = llnode.NodeRightAdd( ChildNode, Rec, DAPI.FULL_PERM_MASK )
					end
				end	
			end
			
			//distribution of rights to the Warehouse Superintendent
			
			groups = $kpowfextention.WFUtils.GetWFAttrValue( Attributes.userdata, "Warehouse Superintendent" )
			if isDefined(groups)
				for Rec in groups
					status = llnode.NodeRightAdd( mainNode, Rec, DAPI.FULL_PERM_MASK)
					//DAPI.FULL_PERM_MASK  )
					for child in dbresults.data
						DAPINODE ChildNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, child.DataID)
						status = llnode.NodeRightAdd( ChildNode, Rec, DAPI.FULL_PERM_MASK )
					end
				end
			end
			
			//distribution of rights to the Finance Department
			
			groups = $kpowfextention.WFUtils.GetWFAttrValue( Attributes.userdata, "FinanceMRR" )
			if isDefined(groups)
				for Rec in groups
					status = llnode.NodeRightAdd( mainNode, Rec, $PSee + $PSeeContents + $PRemoveNode+ $PModify+$PEditAtts+$PCreateNode)
					//DAPI.FULL_PERM_MASK  )
					for child in dbresults.data
						DAPINODE ChildNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, child.DataID)
						status = llnode.NodeRightAdd( ChildNode, Rec, $PSee + $PSeeContents + $PRemoveNode+ $PModify+$PEditAtts+$PCreateNode )
					end
				end
			end
			//distribution of rights to the Finance Department
			
			groups = $kpowfextention.WFUtils.GetWFAttrValue( Attributes.userdata, "MCS" )
			if isDefined(groups)
				for Rec in groups
					status = llnode.NodeRightAdd( mainNode, Rec, $PSee + $PSeeContents + $PRemoveNode+ $PModify+$PEditAtts+$PCreateNode)
					//DAPI.FULL_PERM_MASK  )
					for child in dbresults.data
						DAPINODE ChildNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, child.DataID)
						status = llnode.NodeRightAdd( ChildNode, Rec, $PSee + $PSeeContents + $PRemoveNode+ $PModify+$PEditAtts+$PCreateNode )
					end
				end
			end
			echo( status )
			return assoc{"ok":true}
		end
	endscript
end
