package KPOPOSTPREAWARD::WFEventScripts

public object CheckNegativeScore inherits KPOPOSTPREAWARD::WFEventScripts::EventScript
	public		String	fKPO_CheckNegativeScore = 'KPO : MIVQ Check negative scores.'
	override	Boolean	fEnabled = true
	
	public Script KPO_CheckNegativeScore
		function assoc KPO_CheckNegativeScoreExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession()
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
			integer mainDocID
			if IsError(currentTaskInfo)
				return assoc{"ok":false, "errMsg":Str.String(currentTaskInfo)}
			end
			if IsDefined(currentTaskInfo[1].Work_CustomData.wfinitiation.DocID)
				mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			end
			assoc ns = $KPOPostPreAward.Utils.getNegativeSettings( prgCtx )
			if( !ns.ok )
				return assoc{"ok":false, "errMsg": "Incorect negative settings in module KPOPOSTPREAWARD" }
			end
			assoc nsData = $KPOPostPreAward.Utils.checkNegativeScore( prgCtx, mainDocID, ns.data )
			if( !nsData.ok )
				return assoc{"ok":false, "errMsg": "Error get negative score." }
			end
			
			boolean isNegative = nsData.data
			
			dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
			if( !isDefined( cs ) )
				return assoc{ "ok" : false, "errMsg" : "Module KPOPostPreAward is't configured." }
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
			if( isDefined( attrPack) && length( attrDefs ) > 0 )
				dynamic r
				for r in attrDefs
					
					string isNegativeAttributeName = Str.Trim( cs.isNegativeAttributeName )
					isNegativeAttributeName = Str.ReplaceAll( isNegativeAttributeName, ' ', '_' )
					
					if( r.Name == isNegativeAttributeName )
						
						attrVals.( r.ID ).Values = { isNegative }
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