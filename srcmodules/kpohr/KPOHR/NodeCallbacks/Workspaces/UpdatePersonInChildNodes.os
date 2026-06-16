package KPOHR::NodeCallbacks::Workspaces

public object UpdatePersonInChildNodes inherits KPOHR::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {848} //Workspace
	
	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		// add check for Admin for massive upgrade categories without renaming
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
		
		Assoc settings = Assoc.Copy( res )
		Boolean catExists = $KPOHR.Utils.isExistEmployeeCategory( prgCtx, updateInfo.attrData.fData, settings.categoryID )
		
		if (!catExists)
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		//do logic
		Dynamic row
		string newFirstName = Undefined
		string newLastName = Undefined
		string newPatronymic = Undefined
		//find changed person
		
		for row in updateInfo.valueChanges
			if row.AttrID == settings.AttrFirstNameID
				if row.Old != row.New 
					newFirstName = row.New
				end
			end
			if row.AttrID == settings.AttrLastNameID
				if row.Old != row.New
					newLastName = row.New
				end
			end
			if row.AttrID == settings.AttrPatronymicID
				if row.Old != row.New
					newPatronymic = row.New
				end
			end
		end
		Dynamic childAttrData
		if IsDefined( newFirstName ) || IsDefined( newLastName ) || IsDefined( newPatronymic )
			List children = $KPOHR.Utils.GetListAllSubNodeIDs( prgCtx, node.pID)
			
			Integer childID
			for childID in children
				DAPINODE child = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, childID)
				if( isUndefined( child ) || isError( child )  )
					continue
				end
				// Get AttrData
				res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, child, TRUE )
				If !res.OK
					return assoc{ "ok":false, "errMsg":[KPOCORRESPONDENCE_ERRORS.CannotGetNewnodeCategories] + " " + Str.String(res.errMsg) }
				end
				childAttrData = res.AttrData
				
				//set value
				if( newFirstName )
					$SSCOMMON.Utils.SetAttrValue(childAttrData, settings.categoryID, settings.AttrFirstNameID, newFirstName)//now not work for multiline attrs
				end
				if( newLastName )
					$SSCOMMON.Utils.SetAttrValue(childAttrData, settings.categoryID, settings.AttrLastNameID, newLastName)//now not work for multiline attrs
				end
				if( newPatronymic )
					$SSCOMMON.Utils.SetAttrValue(childAttrData, settings.categoryID, settings.AttrPatronymicID, newPatronymic)//now not work for multiline attrs
				end
				
				//update category
				Object newllNode = $LLIAPI.LLNodeSubSystem.getItem( child.pSubType )
				res = newllnode.NodeCategoriesUpdate( child, childAttrData)
				
				if !res.OK
					return assoc{	"ok":false,
									"errMsg":
									"( KPOHR::NodeCallbacks::Workspaces::UpdatePersonInChildNodes::CBCategoriesUpdatePost ) Error updating category." + " attachNodeID = " + 
									Str.String( childID ) + Str.String( res.errMsg ) + 
										": new lastname = " + str.string( newLastName ) + 
										": new firstname = " + str.string( newFirstName ) + 
										": new patronymic = " + str.string( newPatronymic ) }
				end	
			end
		end
		
		return assoc{ "ok":true, "errMsg":"" }
	end
end