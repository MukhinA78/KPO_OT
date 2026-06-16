package KPOHR::NodeCallbacks::Binders

public object ChangeClassificationsPemisions inherits KPOHR::NodeCallbacks

	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144,31066} //Document, Binder
	
	
	override function Assoc CBCategoriesUpdatePre( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		Assoc		retVal, personAttrDef
		String		errMsg, personClassificationKey
		Dynamic		apiError
		
		Boolean		ok = TRUE
		if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic res
		List	newAsignClassifications
		//first of all, check if the category exists
		res = $KPOHR.Utils.GetPersonnelRegisterSettings( prgCtx )
			
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings 'kpohr'"
			return retVal
		end			
		
		Assoc	settings = Assoc.Copy(res)	
		Integer	categoryID 	= settings.categoryID
		
		List tmpCat
		Boolean catExists = false
		for tmpCat in Assoc.Keys(updateInfo.attrData.fData)
			if categoryID in tmpCat
				catExists = TRUE
				break
			end
		end
		
		if (catExists)
			//do logic
			Dynamic row
			Integer newPerson = Undefined
			if Length(updateInfo.valueChanges) > 0
				//find changed person
				//we use this case if we save category directly
				for row in updateInfo.valueChanges
					if row.AttrID == settings.AttrPersonID
						if row.Old != row.New
							newPerson = row.New
						end
						break
					end
				end
				// !!!!!!!!!!!!!!!
				//newPerson = row.new // Only Test after Delete
				// !!!!!!!!!!!!!!!
			else
				//this case if we update category by program
				Assoc categoryValues = $SSCOMMON.Utils.GetAttrValues(updateInfo.attrData, settings.categoryID) 
				newPerson = categoryValues.(settings.AttrPersonID)[1]
			end
			
			if IsDefined(newPerson)
				// get attr definition for attr person
				List childrenDefs, cat, catKeys = Assoc.Keys( updateInfo.attrData.fDefinitions )
				for cat in catKeys
					if( cat[1] == settings.categoryID )
						childrenDefs = updateInfo.attrData.fDefinitions.( cat ).Children
						integer i
						for( i = 1; i<=Length( childrenDefs ); i+=1 )
							if( childrenDefs[i].ID == settings.AttrPersonID )
								personAttrDef = childrenDefs[i]
								break
							end
						end
						break
					end
				end
				string personTableName = personAttrDef.DictionaryTableName
				string pk = personAttrDef.CurrentPrimaryKey
				string sqlGetPersonClass = str.format( "select [Attr_Classification] from [%1] where [%2]=%3", personTableName, pk, newPerson )
				Assoc  PersonClassRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlGetPersonClass )
				if( PersonClassRes.ok && Length( PersonClassRes.data ) > 0 )
					personClassificationKey = PersonClassRes.data[1].Attr_Classification
					if( personClassificationKey )
						newAsignClassifications = settings.personClassificationMap.( personClassificationKey )
					end
				end
				 
				if( IsUndefined(newAsignClassifications) || Length( newAsignClassifications ) == 0 )
					newAsignClassifications = { settings.DefaultClassifForMapping }
				end	
				
				if( Length( newAsignClassifications ) > 0 )
					for cat in catKeys
						if( cat[1] == settings.categoryID )
							childrenDefs = updateInfo.attrData.fDefinitions.( cat ).Children
							integer i
							for( i = 1; i<=Length( childrenDefs ); i+=1 )
								if( childrenDefs[i].Type == 652 )
									String v = $PAWDATTRIBUTES.Utils.getDisplayDataForAttrClassPath( prgCtx, node, updateInfo.attrData.fDefinitions.( cat ).Children[i], newAsignClassifications  )
									Dynamic v1 = updateInfo.attrData.fData.( cat ).Values[1].( childrenDefs[i].ID ).Values[1]
									if( v1 != v )
										updateInfo.attrData.fData.( cat ).Values[1].( childrenDefs[i].ID ).Values = {v}
									end
								end
							end
							break
						end
					end
				end
			end
		end
	
		if IsUndefined( retVal.OK )	
			retVal.OK = ok
			retVal.ErrMsg = errMsg
			retVal.ApiError = apiError
		end
		
		return retVal
	end
	
	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		Assoc		retVal, personAttrDef
		String		errMsg, personClassificationKey
		Dynamic		apiError
		
		if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		Boolean		ok = TRUE
		if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic res
		List	newAsignClassifications, deletedOldAsignClassifications
		//first of all, check if the category exists
		res = $KPOHR.Utils.GetPersonnelRegisterSettings( prgCtx )
			
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings 'kpohr'"
			return retVal
		end			
		
		Assoc	settings = Assoc.Copy(res)	
		Integer	categoryID 	= settings.categoryID
		
		deletedOldAsignClassifications = settings.allMappingClassifications
		List tmpCat
		Boolean catExists = false
		for tmpCat in Assoc.Keys(updateInfo.attrData.fData)
			if categoryID in tmpCat
				catExists = TRUE
				break
			end
		end
		if( !catExists)
			return assoc{"OK":ok, "ErrMsg":errMsg, "ApiError":apiError }
		end
		
		//do logic
		Dynamic row
		Integer newPerson = Undefined
		if Length(updateInfo.valueChanges) > 0
			//find changed person
			//we use this case if we save category directly
			for row in updateInfo.valueChanges
				if row.AttrID == settings.AttrPersonID
					if row.Old != row.New
						newPerson = row.New
					end
					break
				end
			end
			// !!!!!!!!!!!!!!!
			//newPerson = row.new // Only Test after Delete
			// !!!!!!!!!!!!!!!
		else
			//this case if we update category by program
			Assoc categoryValues = $SSCOMMON.Utils.GetAttrValues(updateInfo.attrData, settings.categoryID) 
			newPerson = categoryValues.(settings.AttrPersonID)[1]
		end
		
		if IsDefined(newPerson) 
			// get attr definition for attr person
			List childrenDefs, cat, catKeys = Assoc.Keys( updateInfo.attrData.fDefinitions )
			for cat in catKeys
				if( cat[1] == settings.categoryID )
					childrenDefs = updateInfo.attrData.fDefinitions.( cat ).Children
					integer i
					for( i = 1; i<=Length( childrenDefs ); i+=1 )
						if( childrenDefs[i].ID == settings.AttrPersonID )
							personAttrDef = childrenDefs[i]
							break
						end
					end
					break
				end
			end
			string personTableName = personAttrDef.DictionaryTableName
			string pk = personAttrDef.CurrentPrimaryKey
			string sqlGetPersonClass = str.format( "select [Attr_Classification] from [%1] where [%2]=%3", personTableName, pk, newPerson )
			Assoc  PersonClassRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlGetPersonClass )
			if( PersonClassRes.ok && Length( PersonClassRes.data ) > 0 )
				personClassificationKey = PersonClassRes.data[1].Attr_Classification
				if( personClassificationKey )
					newAsignClassifications = settings.personClassificationMap.( personClassificationKey )
				end
			end
			 
			if( IsUndefined(newAsignClassifications) || Length( newAsignClassifications ) == 0 )
				newAsignClassifications = { settings.DefaultClassifForMapping }
			end
			
			if( Length( deletedOldAsignClassifications ) > 0 )
				res = $Classification.ClassificationUtils.RemoveClassifications(prgCtx,	node.pID, FALSE, deletedOldAsignClassifications, {199, 196})
			end 
			if ( !res.ok )
				retVal.ok = FALSE
				retVal.errMsg = res.errMsg
				return retVal
			end
			
			//add new classification
			if( node.pSubType == 144 )
				//res = $Classification.ClassificationUtils.ApplyClassifications(prgCtx, node.pID, {newClassificationID, newClassificationDocID}, {199, 196})
				newAsignClassifications = List.setAdd( newAsignClassifications, settings.DocumentClassifID )
				res = $Classification.ClassificationUtils.ApplyClassifications(prgCtx, node.pID, newAsignClassifications, {199, 196})
			else
				//res = $Classification.ClassificationUtils.ApplyClassifications(prgCtx, node.pID, {newClassificationID}, {199, 196})
				res = $Classification.ClassificationUtils.ApplyClassifications(prgCtx, node.pID, newAsignClassifications, {199, 196})
			end
			
			if ( !res.ok )
				retVal.ok = FALSE
				retVal.errMsg = res.errMsg
				return retVal
			end		
						
		end
		
	
		res = $KPOHR.Utils.ChangePermissions(node, updateInfo.attrData)
		
		$KPOHR.Utils.doRename( node, updateInfo.attrData )
		
		if IsUndefined( retVal.OK )	
			return assoc{"OK":ok, "ErrMsg":errMsg, "ApiError":apiError }
		end
		
		return retVal
	end
end
