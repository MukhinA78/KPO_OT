package KPOPOSTPREAWARD::WFEventScripts

public object SetInitialWFUserManagerPerformerAttribute inherits KPOPOSTPREAWARD::WFEventScripts::EventScript
	public		String	fKPO_SetInitialWFUserManagerPerformerAttribute = 'KPO : MIVQ Copy WF UM attribute from node.'
	override	Boolean	fEnabled = true
	
	public Script KPO_SetInitialWFUserManagerPerformerAttribute
		function assoc KPO_SetInitialWFUserManagerPerformerAttributeExecute( \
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
			
			integer	mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			object	dapiCtx	= prgCtx.DSession()
			dapinode mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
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
				string attributeName = Str.Trim( cs.UserManagerStepPerformerAttributeName )
				attributeName = Str.ReplaceAll( attributeName, ' ', '_' )
				for r in attrDefs
					
					if( r.Name == attributeName )
						
						assoc mainNodeAttrValues = $SSCOMMON.Utils.GetAttrValues( attrData, cs.FeedBackCategoryID )
						
						dynamic umPerformerValue = mainNodeAttrValues.( cs.PerformedManagerUserAttributeID )[ 1 ]
						
						//check delegate
						string sqlStr = "select [DeputyID] from [KPO_PPA_UMDelegates] where [FBNodeID]=%1 and GETDATE() >= [DelegateFrom] and GETDATE() < [DelegateTo]"
						sqlStr = str.format( sqlStr, mainDocID )
						assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
						if( res.ok && length( res.data ) > 0 )
							
							attrVals.( r.ID ).Values = { res.data[ 1 ].DeputyID }
							
							// + Add to Managers group
							integer depGrID = $KPOPostPreAward.Utils.getPerformerDepartment( prgCtx, cs ),
									gM = $KPOPostPreAward.Utils.getManagerGroup( prgCtx, depGrID )
							UAPISESSION	uSession = $SSCommon.utils.getAdminPrgCtx().USession().fSession
							UAPI.AddToByIDs( uSession, gM, res.data[ 1 ].DeputyID )
						else
							attrVals.( r.ID ).Values = { umPerformerValue }
						end
					end
				end
				
				dynamic attrPkg = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
				
				if ( IsDefined( attrPkg ) )
					assoc retVal = attrPkg._UpdateAttributes( prgCtx, data )
					if( !retVal.ok )
						return retVal
					end
				end
			end
			
			return assoc{"ok":true,"errMsg":""}
		end
		
	endscript
end