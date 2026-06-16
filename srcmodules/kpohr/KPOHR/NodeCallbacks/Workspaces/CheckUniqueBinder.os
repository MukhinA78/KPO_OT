package KPOHR::NodeCallbacks::Workspaces

public object CheckUniqueBinder inherits KPOHR::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {848} // Workspace
	
	override function Assoc CBCreateInit( \
		Object		dapiCtx, \
		Assoc		createInfo, \
		Dynamic		context )
		
		// add check for Admin for massive upgrade categories without renaming
		//if dapiCtx.fSession.Login.UserID == 1000
		//	return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		//end
		
		if Math.Abs(createInfo.parent.pVolumeID) == Math.Abs($Doctemplates.fDocTemplateVolID)
			return assoc{ "ok":true, "errMsg":"" } //we check if this node is template
		end
		
		//Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object prgCtx = dapiCtx.fPrgCtx
		Dynamic res = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx )
			
		if IsUndefined( res ) or IsError( res )
			return assoc{ "ok":true, "errMsg":"Cannot read settings 'kpohr'" }
		end
		
		Assoc settings = Assoc.Copy(res)
		Assoc categoryValues
		
		Boolean catExists 
		if( isFeature( createInfo, 'request' ) && IsFeature( createInfo.request, "categoryFrame" ) )
			
			catExists = $KPOHR.Utils.isExistEmployeeCategory( prgCtx, createInfo.request.categoryFrame.fData, settings.categoryID )
		elseif( isFeature( createInfo, 'AttrDataObj') ) 
			
			catExists = $KPOHR.Utils.isExistEmployeeCategory( prgCtx, createInfo.AttrDataObj.fData, settings.categoryID )
		else
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		if (!catExists)
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		if( isFeature( createInfo, 'request') && IsFeature( createInfo.request, "categoryFrame" ) )
			
			categoryValues = $SSCOMMON.Utils.GetAttrValues( createInfo.request.categoryFrame, settings.categoryID )
		elseif( isFeature( createInfo, 'AttrDataObj' ) ) 
		
			categoryValues = $SSCOMMON.Utils.GetAttrValues( createInfo.AttrDataObj, settings.categoryID )
		else
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		if( !isFeature( categoryValues, settings.AttrEmployeeNumberID ) )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		Integer employeeNumber = categoryValues.( settings.AttrEmployeeNumberID )[1]
		
		if( !employeeNumber )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		if( !isFeature( categoryValues, settings.AttrCategoryID ) )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		String attrCategory = categoryValues.( settings.AttrCategoryID )[1]
		
		if( !isUndefined( attrCategory ) || attrCategory == '' )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		Dynamic			dbResults
		
		res = $KPOHR.Utils.GetWSByEmployeeNumberID( prgCtx, employeeNumber, attrCategory, settings )
		if (!res.ok)
			return assoc{"ok":false, "value": undefined, "errMsg" : res.errMsg }
		end
			
		dbResults  = res.Value
		
		if Length(dbResults) > 0
			string errMsg = [KPOHR.NodeExists1] + ": " + \
							"NodeID = " + Str.String( dbResults[1].DataID ) + ", " + dbResults[1].Name
							
			return assoc{ "ok":false, "errMsg":errMsg }
		else
			return assoc{ "ok":true, "errMsg": "" }
		end
		
	end
	
	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		//if dapiCtx.fSession.Login.UserID == 1000
		//	return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		//end
		if Math.Abs(node.pVolumeID) == Math.Abs($Doctemplates.fDocTemplateVolID)
			return assoc{ "ok":true, "errMsg":"" } //we check if this node is template
		end
		
		//Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object prgCtx = dapiCtx.fPrgCtx
		Dynamic res = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx )
			
		if IsUndefined( res ) or IsError( res )
			return assoc{ "ok":true, "errMsg":"Cannot read settings 'kpohr'" }
		end
		
		assoc	settings = Assoc.Copy(res)
		
		Boolean catExists = $KPOHR.Utils.isExistEmployeeCategory( prgCtx, updateInfo.attrData.fData, settings.categoryID )
		
		if (!catExists)
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		assoc	categoryValues = $SSCOMMON.Utils.GetAttrValues( updateInfo.AttrData, settings.categoryID )
		
		if( !isFeature( categoryValues, settings.AttrEmployeeNumberID ) )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		Integer employeeNumber = categoryValues.( settings.AttrEmployeeNumberID )[1]
		
		if( !employeeNumber )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		if( !isFeature( categoryValues, settings.AttrCategoryID ) )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		String attrCategory = categoryValues.( settings.AttrCategoryID )[1]
		
		if( !isUndefined( attrCategory ) || attrCategory == '' )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		Dynamic	dbResults
		
		res = $KPOHR.Utils.GetWSByEmployeeNumberID( prgCtx, employeeNumber, attrCategory, settings, node.pID )
		if (!res.ok)
			return assoc{"ok":false, "value": undefined, "errMsg" : res.errMsg }
		end
		
		dbResults  = res.Value
		
		if Length(dbResults) > 0
			string errMsg = [KPOHR.NodeExists1] + ": " + \
							"NodeID = " + Str.String( dbResults[1].DataID ) + ", " + dbResults[1].Name
							
			return assoc{ "ok":false, "errMsg":errMsg }
		else
			return assoc{ "ok":true, "errMsg": "" }
		end
	end
end