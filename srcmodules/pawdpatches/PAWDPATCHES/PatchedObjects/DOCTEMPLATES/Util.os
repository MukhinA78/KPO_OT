package PAWDPATCHES::PatchedObjects::DOCTEMPLATES

public object Util inherits DOCTEMPLATES::Util 
	/**
	 * This method will determine which categories should be returned in the result
	 *
	 * @param {Object} prgCtx         The program context
	 * @param {Integer) parentId      The id of the parent node
	 * @param {Integer} templateId    The id of the template node
	 * @param {Integer} classId       The id of the class node
	 * @param {Integer} subType       The sub-type of creating node required for categories calculation
	 *                                This parameter is used only when config is undefined i.e. template information is not available.
	 *
	 * @return {Assoc} resultCats     The resulting categories
	 *
	 */
	override function CalcCategories(
		Object		prgCtx,
		Integer		parentId,
		Integer		templateId,
		Integer		classId,
		Integer		subType			= Undefined )
		
		Assoc   classCats
		Assoc   parentCats
		Assoc   resultCats
		Assoc   templCats
		Boolean isParentCategoriesSet
		Dynamic apiError
		Dynamic classNode
		Dynamic parentNode
		Dynamic templateNode
		String  errMsg
		String  parentFeatureName
		
		Boolean ok = TRUE
		Assoc   config = Undefined
		
		//
		// Look at the parentNode for Cats
		//
		parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, parentId )
		
		if ( IsError( parentNode ) )
			
			ok = FALSE
			errMsg = [DOCTEMPLATES_ERRMSG.ErrorGettingItemFromNodeSubsystem]
			apiError = parentNode

		else
			if ( ( Type( templateId ) == IntegerType ) && ( templateId > 0 ) )
				
				templateNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, templateId )
				if( templateNode.pSubType == 800100 )
					
					parentCats = .GetCategoriesForNode( prgCtx, parentNode, true )
				else
					
					parentCats = .GetCategoriesForNode( prgCtx, parentNode )
				end
			else
				parentCats = .GetCategoriesForNode( prgCtx, parentNode )
			end
			resultCats = parentCats
			
			//
			// we need to keep a copy of parent attributes for inheritance to sub items. All these attributes should have been filtered out the non-inherit ones
			//
			parentFeatureName = "fParentCategories"
			
			isParentCategoriesSet = FALSE
			
			if ( IsFeature( resultCats.AttrData, ( parentFeatureName ) ) )
				
				isParentCategoriesSet = TRUE
			else
				
				isParentCategoriesSet = Frame.AddSlot( resultCats.AttrData, ( parentFeatureName ) )
				resultcats.AttrData.( parentFeatureName ) = Assoc.CreateAssoc()
			end
			
			if ( isParentCategoriesSet == TRUE )
				
				resultcats.AttrData.( parentFeatureName ).fData = Assoc.Copy( resultCats.AttrData.fData )
				resultcats.AttrData.( parentFeatureName ).fDefinitions = Assoc.Copy(
																			resultCats.AttrData.fDefinitions )
				
			end
			
			if ( ( Type( templateId ) == IntegerType ) && ( templateId > 0 ) )
				
				templateNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, templateId )
				
				if ( !IsError( templateNode ) )
					
					config = .GetConfig( prgCtx, templateNode.pSUBTYPE )

					templCats = .GetCategoriesForNode( prgCtx, templateNode, TRUE )

					if ( config.MergeAttributes )

						resultCats = .CategoryMerge( resultCats, templCats )

					else

						resultCats = .CategoryAdd( resultCats, templCats )

					end

				else

					ok = FALSE
					errMsg = Error.ErrorToString( templateNode )
					apiError = templateNode

				end

			end

			if ( ok )

				// If template is not available i.e. CreationType is "Ex" or "New" then config will be undefined
				// so we need to get configuration based on the sub-type we are creating using the wizard.

				if ( IsUnDefined( config ) )

					config = .GetConfig( prgCtx, subType )

				end

				if ( ( Type( classId ) == IntegerType ) && ( classId > 0 ) )

					classNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, classId )

					if ( !IsError( classNode ) )

						classCats = .GetCategoriesForNode( prgCtx, classNode )

						if ( config.MergeAttributes )

							resultCats = .CategoryMerge( resultCats, classCats )

						else

							resultCats = .CategoryAdd( resultCats, classCats )

						end

					else

						ok = FALSE
						errMsg = Error.ErrorToString( classNode )
						apiError = classNode

					end

				end

			end

			resultCats.AttrData = 
				._RemoveDuplicateNonInheritCategory( resultCats.AttrData, templCats.AttrData, parentFeatureName )

		end

		resultCats.ok = ok
		resultCats.errMsg = errMsg
		resultCats.apiError = apiError

		return resultCats

	end

end
