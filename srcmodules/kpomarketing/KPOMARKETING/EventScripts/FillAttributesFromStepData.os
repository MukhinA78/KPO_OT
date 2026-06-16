package KPOMARKETING::EventScripts

public Object FillAttributesFromStepData inherits KPOMARKETING::GeneralCallback

	public		String	fKPO_AttributesFromStepData = 'KPO: Marketing: Fill attributes from step data'

	Script KPO_AttributesFromStepData

		function Assoc AttributesFromStepData(\
			Object			prgCtx,\ // Program session
			WAPIWORK		work,\ // Work object
			Integer			workID,\ // Work identifier
			Integer			subWorkID,\ // SubWork identifier
			Integer			taskID,\ // Task identifier
			Integer			returnSubWorkID,\ // Return subWork identifier
			Integer			returnTaskID,\ // Return task identifier
			Dynamic			extraData )		  // Extra data
			
			Assoc		retVal
			String		attrNameParametersList = 'PrametersList'
			Dynamic		taskInfo = $WFMain.WAPIPkg.GetMapStatusInfo( prgCtx, workID, subWorkID )
			Assoc		res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
			RecArray	workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			List		paramList
			
			if ( !res.ok )
				
				return res
			end
			
			if ( !taskInfo.ok )
				
				return taskInfo
			end
			
			Assoc	attrVals = res.value
			
			if ( IsDefined( attrVals ) && IsFeature( attrVals, attrNameParametersList ) && \
					IsDefined( attrVals.( attrNameParametersList ) ) && Length( attrVals.( attrNameParametersList ) ) > 0 )
				
				paramList = attrVals.( attrNameParametersList )
			end
			
			retVal.OK = TRUE
			retval.errMsg = ''
			
			Boolean	 findPkg = FALSE
			Dynamic	 pkg
			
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
			
			Dynamic	 param
			
			for param in paramList
				
				List	elements = Str.Elements( param, ',' )
				String  strBlockIDs = elements[3]
				strBlockIDs = Str.ReplaceAll( elements[3], "'", "" ) 
				List	blockIDs = Str.Elements( strBlockIDs, ';' )
				String  attrName = elements[1]
				String  paramNameS = elements[2]
				attrName = Str.ReplaceAll( attrName, "'", "" )
				paramNameS = Str.ReplaceAll( paramNameS, "'", "" )
				String  paramName = 'SubWorkTask_' + paramNameS
				String  blockID
				Integer blockIDN
				Assoc   attr
				Boolean findAttr
				Dynamic task
				
				findAttr = FALSE
				
				for attr in attrPkg.Children
					
					if ( IsFeature( attr, "DisplayName" ) && IsDefined( attr.DisplayName ) )
						
						if ( attr.DisplayName == attrName )
							
							findAttr = TRUE
							break
						end
					end
				end
				
				if ( findAttr )
					Integer maxLength = attr.MaxRows
					Integer num = 0
					List newAttrData = {}
					
					for blockID in blockIDS
						num = num + 1 
						if (num > maxLength)
							break
						end
						
						blockIDN = Str.StringToInteger( blockID )
						
						for task in taskInfo.Tasks
							
							if ( task.SubWorkTask_TaskID == blockIDN )
								
								newAttrData = List.SetAdd( newAttrData, task.( paramName ) )
							end
						end
					end
					attrData.( attr.ID ).Values = newAttrData
				end
			end
			
			pkg.USERDATA.Content.RootSet.ValueTemplate.Values[1] = attrData
			
			Object	obj = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
			obj.SaveWorkData( prgCtx, work, Undefined, pkg.USERDATA )
			
			return retVal
		end
	endscript
end