package KPOMARKETING::EventScripts

public Object CopyRefferenceAttrScript inherits KPOMARKETING::GeneralCallback

	public		String	fKPO_CopyRefAttr = 'KPO: Marketing: Copy reference attribute value to form attribute "RefCopyToForm"'
	
	override	Boolean	fEnabled = true
	
	public script KPO_CopyRefAttr
		
		function assoc KPO_CopyRefAttrExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			String		nameFormField = 'RefCopyToForm'
			
			Object		dapiCtx	= prgCtx.DSession()
			Object		wapiCtx = prgCtx.WSession()
			
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
									WorkID, \
									SubWorkID, \
									TaskID )
			Assoc 		resGetRefValue = ._GetRefValue(taskInfo, dapiCtx)
			
			if isUndefined( resGetRefValue ) or isError ( resGetRefValue )
				return Assoc{ "ok": false, "errMsg": 'Cant get reference attribute value.' }
			end	
			
			Dynamic		refValue = resGetRefValue.value
			Assoc		res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
			String		reqName
			
			if ( !res.ok )
				
				return res
			end
			
			Assoc	attrVals = res.value
			
			if ( IsDefined( attrVals ) && IsFeature( attrVals, nameFormField ) && \
					IsDefined( attrVals.( nameFormField ) ) && Length( attrVals.( nameFormField ) ) > 0 )
				
				reqName = Str.String( attrVals.( nameFormField )[1] )
			else
				String errMsg = Str.Format('There is no attribute %1 in the process', nameFormField)
				return Assoc{"ok": false, "errMsg": errMsg}
			end
			
			Object		formObj = $WFMain.WFPackageSubsystem.GetItemByName( 'Form' )
			RecArray	workArray = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			Record 		pkg
			Boolean		findPkg = FALSE
			Dynamic 	result
			Dynamic		schema
			
			for pkg in workArray
				if( pkg.SUBTYPE == formObj.fSubType )
					findPkg = TRUE
					result = formObj.GetTemplateFieldInfo( prgCtx, pkg.USERDATA.Forms[1].TemplateID )
					if ( result.OK )
						
						schema = result.Schema
					else
						
						return Assoc{"ok":false, "errMsg":result.errMsg}
					end
					
					break
				end
			end
			
			if (findPkg)
				Dynamic attr, attrID, formAttr = schema.Children
				
				for attr in formAttr
					
					if ( attr.DisplayName == reqName )
						
						attrID = attr.ID
						break
					end
				end
				
				if ( IsDefined( attrID ) )
					
					pkg.USERDATA.Forms[1].Data.DataAssoc.Values[1].( attrID ).Values[1] = refValue
					formObj.SaveWorkData(prgCtx, work, Undefined, pkg.USERDATA)
				end
			else
				return Assoc{"ok": false, "errMsg": 'There is no forms in workflow'}
			end
			
			return Assoc{"ok":true, "errMsg":""}
		end
	endscript
	
	function _GetRefValue(Dynamic taskInfo, Object dapiCtx)
		
		Assoc rtnVal = assoc{ "ok": true, "errMsg": '' }
		
		if IsError(taskInfo)
			return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
		end
		
		Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
		DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
		
		if isUndefined( mainDoc ) or isError ( mainDoc )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get mainDoc node: " + Str.String(mainDoc)
			return rtnVal
		end
		
		Object dataNode = $LLIAPI.LLNodeSubsystem.GetItem(mainDoc.pSubType)
		Assoc attrDef, category = dataNode.NodeCategoriesGet( mainDoc )
		
		if isUndefined( category ) or isError ( category )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get node category: " + Str.String(category)
			return rtnVal
		end
		
		Dynamic key, attrData = category.attrData
		Integer attrID
		
		for key in Assoc.Keys(attrData.fDefinitions)
			for attrDef in attrData.fDefinitions.(key).Children
				if attrDef.Type == $AttrTypeReferenceAttr 
					attrID = attrDef.ID
					rtnVal.value = attrData.fData.(key).Values[1].(attrID).Values[1]
					return rtnVal
				end
			end
		end
	end
end