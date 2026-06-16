package KPOFIN::WFEventScripts

public object SetRouteAttributesFromAttach inherits KPOFIN::WFEventScripts::EventScripts
	public		String	fKPO_SetRouteAttributesFromAttach = 'KPO FIN: Set route attributes values for FC Approval from Attach'
	override	Boolean	fEnabled = true
	
	public script KPO_SetRouteAttributesFromAttach
	
		function assoc KPO_SetRouteAttributesFromAttach( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			recarray	workPackages = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			Object		attrPkg
			
			dynamic dispositionData = $WFMain.WAPIPkg.GetDispositionData( prgCtx,	workID,	taskID )
			string disposition = dispositionData[1].Value
			if( disposition == 'Cancel' )
				return assoc{"ok" : true, "errMsg" : "" } 
			end
			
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
			
			Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
			DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if  isUndefined( mainDoc ) or isError ( mainDoc )
				return assoc{"ok" : true, "errMsg" : "Cant get mainDoc node: " + Str.String(mainDoc) } 
			end
			
			object	llNode = $LLIAPI.LLNodeSubsystem.GetItem( mainDoc.pSubType )
			assoc	nodeData = llnode.NodeCategoriesGet( mainDoc )
			dynamic	attrData = nodeData.AttrData
			
			dynamic c, settings = $KPOFIN.Utils.getFCApprovalSettings( prgCtx )
			integer catID = settings.FinanceMemoCategoryID
			
			list key, catKeys = assoc.keys( attrData.fDefinitions )
			for c in catKeys 
				if( c[1] == catID )
					key = c
					break
				end
			end
			
			if( length( key ) == 0 )
				return assoc{ "ok" : true }
			end
			
			list docTypeValues, CatOfMemoValues
			for c in attrData.fDefinitions.( key ).Children
				string attrName = str.replaceAll( c.DisplayName, ' ', '_' )
				if attrName == "Doc_type"
					docTypeValues = attrData.fData.( key ).Values[ 1 ].( c.ID ).Values
				end
				if attrName == "Category_of_Memo"
					CatOfMemoValues = attrData.fData.( key ).Values[ 1 ].( c.ID ).Values
				end
			end
			
			for r in attrDefs
				if( r.Name == "Doc_type" )
					attrVals.( r.ID ).Values = docTypeValues
				end
				if( r.Name == "Category_of_Memo" )
					attrVals.( r.ID ).Values = CatOfMemoValues
				end
			end
			
			string sqlStr
			assoc res
			
			for r in attrDefs
				if( r.Name == "Category_of_Memo" )
					sqlStr = "select [Attr_FCApproval], [Attr_APApproval], [Attr_FAApproval], [Attr_TrApproval], [Attr_TrSlApproval], [Attr_PerfAllValSteps]  from [KPO_FIN_CategoriesOfMemo] where [Attr_RecordID] = %1"
					sqlStr = str.format( sqlStr, attrVals.( r.ID ).Values[ 1 ] ) 
					res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
					if( res.ok && length( res.data ) > 0 )
												
						for r in attrDefs
							if( r.Name == "Require_FC_approve" )
								attrVals.( r.ID ).Values = { res.data[ 1 ].Attr_FCApproval }
							elseif ( r.Name == "Require_AP_approve" )
								attrVals.( r.ID ).Values = { res.data[ 1 ].Attr_APApproval }
							elseif ( r.Name == "Require_FA_approve" )
								attrVals.( r.ID ).Values = { res.data[ 1 ].Attr_FAApproval }
							elseif ( r.Name == "Require_Tr_approve" )
								attrVals.( r.ID ).Values = { res.data[ 1 ].Attr_TrApproval }
							elseif( r.Name == "Require_TrSl_approve" )
								attrVals.( r.ID ).Values = { res.data[ 1 ].Attr_TrSlApproval }
							elseif( r.Name == "Require_All_Valuable_Steps" )
								attrVals.( r.ID ).Values = { res.data[ 1 ].Attr_PerfAllValSteps }
							end
						end
						
					else
						return assoc{"ok" : false, "errMsg" : "Error. Attribute ( Category_of_Memo ) isn't filled." }
					end
					break
				end
			end
			
			//update map attrs
			
			attrPkg = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
			
			if ( IsDefined( attrPkg ) )
				
				assoc retVal = attrPkg._UpdateAttributes( prgCtx, data )
				if( !retVal.ok )
					return retVal
				end
			end
			
			return assoc{"ok" : true, "errMsg" : "" } 
		end
	endscript
end