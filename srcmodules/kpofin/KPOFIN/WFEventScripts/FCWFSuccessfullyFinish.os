package KPOFIN::WFEventScripts

public object FCWFSuccessfullyFinish inherits KPOFIN::WFEventScripts::EventScripts
	public		String	fKPO_SuccessfulyFinishFCApproval = 'KPO FIN: Successfully finish FC Approval'
	override	Boolean	fEnabled = true
	
	public script KPO_SuccessfulyFinishFCApproval
	
		function assoc KPO_SuccessfulyFinishFCApproval( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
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
			assoc WFValues
			list copyToAbrs
			for r in attrDefs
				if( r.Name == "Require_FC_approve" )
					continue
				end
				if IsDefined(Str.LocateI(r.Name, "Require")) && attrVals.( r.ID ).Values[ 1 ] == true
					dynamic a = Str.Elements(r.Name, "_")[2]
					if( a )
						copyToAbrs = List.SetAdd( copyToAbrs, a )
					end
					continue
				end
				WFValues.( r.Name ) = attrVals.( r.ID ).Values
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
			if( length( c ) == 0 )
				return assoc{ "ok" : true }
			end
			
			list wfKeys = assoc.keys( WFValues )
			for c in attrData.fDefinitions.( key ).Children
				string attrName = str.replaceAll( c.DisplayName, ' ', '_' )
				if attrName in wfKeys
					attrData.fData.( key ).Values[ 1 ].( c.ID ).Values = WFValues.( attrName )
				end
			end
			
			assoc res = llNode.NodeCategoriesUpdate ( mainDoc, attrData )
			if( !res.ok )
				return res
			end
			
			// rename Doc type Category of Memo | Deadline | Currency of payment | Outgoing number
			Assoc attrDefDocType
			for attrDefDocType in attrData.fDefinitions.(key).Children
				if attrDefDocType.DisplayName == 'Doc type'
					break
				end
			end
			
			Assoc attrDefCatOfMemo
			for attrDefCatOfMemo in attrData.fDefinitions.(key).Children
				if attrDefCatOfMemo.DisplayName == 'Category of Memo'
					break
				end
			end
			String t1, t2
			t1 = IsDefined(WFValues.('Doc_type')) ? _getDictionaryText(prgCtx, attrDefDocType, WFValues.('Doc_type')[1]) : ''
			t2 = IsDefined(WFValues.('Category_of_Memo')) ? _getDictionaryText(prgCtx, attrDefCatOfMemo, WFValues.('Category_of_Memo')[1]) : ''
			
			string newName	=	Str.Format('%1 %2 | %3', \
								Str.Trim( t1 ), \
								Str.Trim( t2 ), \
								Str.Trim( mainDoc.pName ) )
			//	copy to approvers
			if( length( copyToAbrs ) <= 0 )
				return assoc{"ok" : false, "errMsg" : "Can't find finish folder." }
			end
			object admPrgCtx = $SSCommon.Utils.getAdminPrgCtx()
			res =  $Kpofin.Utils.relocateAftrerFinishedFCWF( admPrgCtx, copyToAbrs, mainDoc, newName )
			if( !res.ok )
				return res
			end
			return assoc{"ok" : true, "errMsg" : "" }
		end
		
		function String _getDictionaryText(Object prgCtx, Assoc attrDef, Integer value)
			String retVal = ''
			List res = $KPODICTIONARIES.Utils.getDisplayText(prgCtx, attrDef.DictionaryID, attrDef.DictionaryTableName, attrDef.CurrentPrimaryKey, {value})
			if length(res) == 0
				return retVal
			end
			return res[1]
		end
		
	endscript
end