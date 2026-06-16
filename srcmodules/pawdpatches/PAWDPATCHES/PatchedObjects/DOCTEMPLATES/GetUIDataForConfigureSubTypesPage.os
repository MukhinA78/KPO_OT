package PAWDPATCHES::PatchedObjects::DOCTEMPLATES

public Object GetUIDataForConfigureSubTypesPage inherits DOCTEMPLATES::UIAdapter

	/**
	 * This method will get all the data needed to properly display the node information for the configure subtypes page
	 *
	 * @param None 
	 *
	 * @return {Assoc} 
	 * @returnFeature {Boolean} ok                         If there were no errors or problems then return TRUE
	 * @returnFeature {String} errMsg                      This will represent any application errors we encounter
	 * @returnFeature {Dynamic} apiError                   This will represent any API errors we encounter that are sent back from the C level
	 * @returnFeature {Assoc} uiData                       This is all the information the EditCaseType request handler needs to display
	 * @returnFeatureFeature {RecArray} nodeDisplayInfo    A recarray containing the display information record for each node type. Each record will contain the following { "LLNode", "WebNode", "Name", "Enabled", "NameLocale" }
	 */
	override function Assoc GetUIDataForConfigureSubTypesPage()
	
		Assoc		config				
		Assoc		retVal				
		Assoc		uiData				
		Integer		subtype				
		List		caseTypeIds			
		List		enabledSubtypes		
		Object		handler				
		Object		llNode				
		Object		prgCtx				
		Object		webNode				
		RecArray	nodeDisplayInfo		
		String		errMsg				
		String		nameLocale			
	
		List		requiredSubtypes	 = { $TypeCompoundDoc, $TypeEcmWorkspace, $TypeTransactionBinder, $TypeDocument, $TypeFolder,$TypeInterview, $TypePostAwardFeedBack }
	
		Boolean		isEnabled			 = FALSE
		Boolean		ok					 = TRUE
		Dynamic		apiError			 = Undefined
		Object		webNodes			 = $WebNode.WebNodes
		List		handlers			 = $Doctemplates.DoctemplatesManagedObjectTypesSubsytem.GetItems()
	
	
		prgCtx = $Doctemplates.Util.GetPrgCtx()
	
		if ( IsDefined( prgCtx ) )
	
			config = $Llconfig.Utils.GetSettings(
						prgCtx,
						'Settings_Doctemplates_Configure_ConfigureSubtypes',
						[DOCTEMPLATES_ERRMSG.CouldNotReadTheDoctemplatesConfigurationFromKIni],
						FALSE,
						TRUE )
	
			if ( ( config.ok == TRUE ) && IsDefined( config.settings ) )
	
				enabledSubTypes = config.settings.SubTypes
	
			end
	
		end
	
		for handler in handlers
	
			requiredSubtypes = 
				List.SetUnion( requiredSubTypes, handler.GetNodeTypes() )
	
	
	
	
	
	
	
	
		end
	
		//
		//	Generate a RecArray for displaying the list of node types that can be enabled in the doctemplate volume
		//
		nodeDisplayInfo = RecArray.Create( { "LLNode", "WebNode", "Name", "Enabled", "NameLocale" } )
	
		for subtype in requiredSubTypes
	
			llNode = $LLIApi.LLNodeSubsystem.GetItem( subtype )
	
			if ( llNode.fAttrUsage && IsUndefined( llNode.fProxySubType ) )
	
				//
				// default the locale of the name to an empty string
				//
				webNode = webNodes.GetItem( llNode.fSubType )
	
				//
				// Check if the id of the node has been enabled previously in the document templates configuration
				//
	
				if ( llNode.fSubType in enabledSubtypes )
	
					isEnabled = TRUE
	
				else
	
					isEnabled = FALSE
	
				end
	
				//
				// Check to see if we have a case node. If we do then let's check to see what locale the name is from to set up
				//  the display properly.
				//
	
				if ( ( Length( caseTypeIds ) > 0 ) && ( llNode.fSubType in caseTypeIds ) )
	
					if ( IsFeature( llNode, "fNameLocale" ) )
	
						nameLocale = llNode.fNameLocale
	
					end
	
				end
	
				//
				// Create a record with all the display information for this node and set it as part of our overall display info 
				//
	
				RecArray.AddRecord( nodeDisplayInfo, { llNode, webNode, webNode.Name(), isEnabled, nameLocale } )
	
			end
	
		end
	
		RecArray.Sort( nodeDisplayInfo, "Name" )
		uiData.nodeDisplayInfo = nodeDisplayInfo
	
	
		retVal.ok = ok
		retVal.apiError = apiError
		retVal.errMsg = errMsg
		retVal.uiData = uiData
	
		return retVal
	
	end

end
