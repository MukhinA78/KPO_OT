package KPOPOSTPREAWARD::WFEventScripts

public object SetUserPerformerWFAttribute inherits KPOPOSTPREAWARD::WFEventScripts::EventScript
	
	public		String	fKPO_SetUserPerformerWFAttribute = 'KPO : MIVQ Set user performer.'
	override	Boolean	fEnabled = true
	
	public Script KPO_SetUserPerformerWFAttribute
		function assoc KPO_SetUserPerformerWFAttributeExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession()
			
			dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
			if( !isDefined( cs ) )
				return assoc{ "ok" : false, "errMsg" : "Module KPOPostPreAward is't configured." }
			end
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
								
			if IsError( currentTaskInfo )
				return assoc{ "ok" : false, "errMsg" : Str.String( currentTaskInfo ) }
			end
			
			assoc attrVals, data
			data.Id = workID
			list attrDefs
			dynamic attrPack = undefined
			recarray	workPackages = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			if !isError( workPackages ) && isDefined( workPackages ) && Length( workPackages ) > 0
				dynamic pack
				for pack in workPackages
					//Object dataType = $WFMain.WFPackageSubsystem.GetItem( { pack.TYPE, pack.SUBTYPE } )
					if( pack.Type == 1 and pack.SubType == 3 ) //attributes
						data.content = pack.USERDATA.Content
						attrDefs = data.content.RootSet.Children
						attrVals = data.content.RootSet.ValueTemplate.Values[ 1 ]
						attrPack = pack
						break
					end
				end
			end
			
			dapinode mainDoc
			integer	mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			object	dapiCtx	= prgCtx.DSession()
			mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if isUndefined( mainDoc ) or isError ( mainDoc )
				
				return assoc{ "ok" : false, "errMsg" : "Cant get mainDoc node: " + Str.String( mainDoc ) }
			end
			assoc mainNodeCatData = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, mainDoc, TRUE )
			if !mainNodeCatData.ok
				return assoc{ "ok" : false, "errMsg" : "Cant get categories for node " + mainDoc.pName + ": " + Str.String( mainNodeCatData.errMsg ) }
			end
			
			dynamic attrData = mainNodeCatData.AttrData
			
			if( isDefined( attrPack) && length( attrDefs ) > 0 )
				dynamic r
				
				for r in attrDefs
					
					string routingAttributeName = Str.Trim( cs.UserStepPerformerAttributeName )
					routingAttributeName = Str.ReplaceAll( routingAttributeName, ' ', '_' )
					
					if( r.Name == routingAttributeName )
						
						attrVals.( r.ID ).Values = { prgCtx.fUSession.fUserId }
						
						$SSCOMMON.Utils.SetAttrValue( attrData, cs.FeedBackCategoryID, cs.PerformedUserAttributeID, prgCtx.fUserID)
						
						object llNode = $LLIAPI.LLNodeSubSystem.getItem( mainDoc.pSubType )
						assoc res = llNode.NodeCategoriesUpdate( mainDoc, attrData )
						
						if !res.ok
							return assoc{ "ok" : false, "errMsg" : "Cant update categories for node " + mainDoc.pName + ": " + Str.String( res.errMsg ) }
						end
					end
				end
				
				//check Agreement type prefixes ( finish )
				dynamic attrPkg = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
				
				if ( IsDefined( attrPkg ) )
					assoc retVal = attrPkg._UpdateAttributes( prgCtx, data )
					if( !retVal.ok )
						return retVal
					end
				end
			end
			// Update rights
			SetPermissions( prgCtx, mainDoc, cs )
			return assoc{"ok":true,"errMsg":""}
		end
		
		function dynamic SetPermissions( object prgCtx, dapinode node, dynamic cs )
		
			object	admPrgCtx = $sscommon.Utils.GetAdminPrgCtx()
			object	dapiCtx = admPrgCtx.DSession()
			object	llnode
			
			node = DAPI.GetNodeById( dapiCtx.fSession, DAPI.BY_DATAID, node.pID )
			llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			
			list		changeList, rightIDs = {cs.UserRoleID }
			assoc		addEntry
			integer		rightID
			for rightID in rightIDs
				addEntry = Assoc.CreateAssoc()
				
				addEntry.Type = $LLIApi.UpdateRightRemove	//	Add ACL.
				addEntry.PermType = DAPI.PERMTYPE_ACL
				addEntry.RightID = rightID
				addEntry.Permissions = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCheckout | $PCreateNode
				
				changeList = { @changeList, addEntry }
			end
			
			llnode.NodeRightsUpdate( node, changeList )
			
			integer depGrID = $KPOPostPreAward.Utils.getPerformerDepartment( prgCtx, cs ),
					uGrID = $KPOPostPreAward.Utils.getUserGroup( prgCtx, depGrID )
			rightIDs = { uGrID }
					for rightID in rightIDs
				addEntry = Assoc.CreateAssoc()
				
				addEntry.Type = $LLIApi.UpdateRightAdd	//	Add ACL.
				addEntry.PermType = DAPI.PERMTYPE_ACL
				addEntry.RightID = rightID
				addEntry.Permissions = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCheckout | $PCreateNode
				
				changeList = { @changeList, addEntry }
			end
			
			llnode.NodeRightsUpdate( node, changeList )
			return true
		end
	endscript
end