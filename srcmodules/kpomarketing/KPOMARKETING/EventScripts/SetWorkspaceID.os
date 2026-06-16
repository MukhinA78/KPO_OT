package KPOMARKETING::EventScripts

public Object SetWorkspaceID inherits KPOMARKETING::GeneralCallback
	
	public		String	fKPO_SetWSID = 'KPO: Marketing: Set Workspace ID to WF attribute'
	
	Script KPO_SetWSID

		function Assoc SetWorkspaceIDExecute(\
			Object			prgCtx,\ 
			WAPIWORK		work,\ 
			Integer			workID,\ 
			Integer			subWorkID,\ 
			Integer			taskID,\ 
			Integer			returnSubWorkID,\ 
			Integer			returnTaskID,\ 
			Dynamic			extraData )
			
			Assoc retVal
			retVal.ok = true
			retVal.errMsg = ''
			
			Object  wapiCtx = prgCtx.WSession()
			
			if !IsDefined( wapiCtx )
				
				retVal.OK = FALSE
				retval.errMsg = Str.Format( [KPOMARKETING.CantGetWorkAttributes], 'wapiCtx is not defined' )
				
				return retVal
			end
			
			Dynamic	taskInfo = wapiCtx.LoadTaskStatus( WorkID, SubWorkID, TaskID )
			
			if ( IsDefined(taskInfo[1].Work_CustomData) && IsDefined(taskInfo[1].Work_CustomData.wfinitiation))
				
				Integer		mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
				String		attrName = 'WorkspaceID'
				//Assoc		res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
				RecArray	workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
				
				//if ( !res.ok )
					
				//	return res
				//end
				
				//Assoc	attrVals = res.value
				Boolean	findPkg = FALSE
				Dynamic	pkg
				
				for pkg in workData
					
					if ( { pkg.TYPE, pkg.SUBTYPE } == { 1, 3 } )
						
						findPkg = TRUE
						break
					end
				end
				
				if ( !findPkg )
					
					retVal.OK = FALSE
					retval.errMsg = Str.Format( [KPOMARKETING.CantFindAttributesPackage], workID )
					return retVal
				end
				
				Assoc	attrPkg = pkg.USERDATA.Content.RootSet
				Assoc	attrData = attrPkg.ValueTemplate.Values[1]
				
				Boolean	findAttr = FALSE
				Assoc	attr
				
				for attr in attrPkg.Children
					
					if ( IsFeature( attr, "DisplayName" ) && IsDefined( attr.DisplayName ) )
						
						if ( attr.DisplayName == attrName )
							
							findAttr = TRUE
							break
						end
					end
				end
				
				if ( findAttr )
					attrData.( attr.ID ).Values[1] = mainDocID
				end
				
				pkg.USERDATA.Content.RootSet.ValueTemplate.Values[1] = attrData
				
				Object  obj = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
				
				obj.SaveWorkData( prgCtx, work, Undefined, pkg.USERDATA )
			end
			
			return retVal
		end
	endscript
end