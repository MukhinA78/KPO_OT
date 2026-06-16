package PAWDPATCHES::PatchedObjects::DOCTEMPLATES::SPDWizardWizardHandler

public object Document1Create inherits DOCTEMPLATES::SPDWizardWizardHandler::Document1Create 
	dynamic fbRootID
	override script _SubclassReadDataForStepMultilingual
		/**
		 * This method prepares the multilingual metadata information for display on the HTML page
		 *
		 * @param {Object} prgCtx 
		 * @param {Dynamic} request 
		 * @param {Dynamic} response 
		 *
		 * @return {Assoc} 
		 * @returnFeature {Boolean} ok 
		 * @returnFeature {String} errMsg 
		 * @returnFeature {Dynamic} apiError 
		 */
		function Assoc _SubclassReadDataForStepMultilingual( Object prgCtx, Dynamic request, Dynamic response )
		
			Assoc		cacheAssoc					
			Assoc		classification				
			Assoc		mlNamesCache				
			Assoc		multilingualCache			
			Assoc		retVal						
			Assoc		template					
			Assoc		templateMlNames				
		
		
			DAPINODE	classificationRootNode		
			DAPINODE	parentNode					
			DAPINODE	selectedTemplateNode		
			//DAPINODE	templateNode				
			Dynamic		apiError					
			Dynamic		checkVal					
			Dynamic		inputFields					
			//Dynamic		multilingualLanguages		
			Integer		parentId					
			Integer		selectedclassid				
			List		classTypes					
			List		documentTypes				
			List		nodeIds						
			List		objTypes					
			Object		multilingualWidget			
			Object		UIObj						
			String		errMsg						
			String		fullyQualifiedSelectionKey	
		
			Integer		selectedtemplateid			 = Undefined
		
		
			Assoc		data						 = response.data
		
			String		nameFieldName				 = "name"
			String		commentFieldName			 = "comment"
			String		classificationRootName		 = Undefined
		
			Boolean		ok							 = TRUE
			//Boolean		readOnly					 = FALSE
			String		echoThisName				 = "$Doctemplates:Document1Create._SubclassReadDataForStepMultilingual"
		
		
		
			parentId = request.parentId
			objTypes = { request.objType }
		
		
			// Get the metadata information
		
		
			UIObj = $WEBNODE.WidgetSubsystem.GetItem( "MultilingualNameComment" )
			multilingualWidget = UIObj.New( prgCtx )
		
			multilingualWidget.AddInputField( nameFieldName, [WEBNODE_HTMLLABEL.Name] )
			multilingualWidget.AddInputField( commentFieldName, [WEBNODE_HTMLLABEL.Description] )
		
			checkVal = multilingualWidget.SetDataToResponse( response )
		
			if ( checkVal.ok != TRUE )
		
				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError
		
			end
		
			// if the multilingual widget was created - make sure it gets deleted
		
			if ( IsDefined( multilingualWidget ) )
		
				multilingualWidget.Delete()
		
			end
		
			if ( ok )
		
				// Interview
		
				if ( $Interview )
		
					if ( request.objType == $TypeDocument )
		
						objTypes = { @objTypes, $TypeInterview }
		
					end
		
				end
		
				documentTypes = $DocTemplates.Util.CalcDocumentTypes( prgCtx, parentId, request.objType )
				classTypes = $DocTemplates.Util.GetDocumentTypes( prgCtx, documentTypes, objTypes )
		
				if ( Length( classTypes ) > 0 )
		
					classificationRootNode = $DocTemplates.Util.GetRootNode( prgCtx, classTypes[ 1 ].id )
		
					if ( IsDefined( classificationRootNode ) && Type( classificationRootNode ) == DAPI.DAPINODETYPE )
		
						classificationRootName = classificationRootNode.pName
					//---Overriden by Ochkurov. Clean dublicate root classifications-------------
					if ( 136 in objTypes )
							
						Dynamic clRec							
						Assoc aClasses
														
						for clRec in classTypes
								
							aClasses.( clRec.id ) = clRec
						end
								
						classTypes = Assoc.Items( aClasses )
					end
					//---------------------------------------------------------------------------
		
		
					else
		
						ok = FALSE
						errMsg = 
							Str.Format( "%1 - %2", [DOCTEMPLATES_ERRMSG.ErrorGetNodeClassifications], classificationRootNode )
		
					end
		
		
		
		
		
		
		
				end
		
				if ( IsFeature( data, "Document1Create" ) )
		
					selectedClassid = data.Document1Create.classid
		
				elseif ( Length( classTypes ) > 0 )
		
					selectedClassId = classtypes[ 1 ].id
		
				end
		
				if ( IsFeature( data, "Document1Create" ) )
		
					selectedTemplateId = data.Document1Create.templateId
		
				end
		
				// Get name values from node to pre-populate the GWT widget
				// Get the multilingual data and find the first template/selected template of the selected classification
		
				parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, parentId )
		
		
		
		
				mlNamesCache = Assoc.CreateAssoc()
		
				// Created a cacheAssoc to save and reuse the data while replacing placeholder tags in names
				cacheAssoc.mlNamesCache = Assoc.CreateAssoc()
				cacheAssoc.mlNamesUpdatedCache = Assoc.CreateAssoc()
		
				// Getting all the multilingual data for all the nodes at a time to improve performance
				nodeIds = { parentId }
		
				for classification in classTypes
		
					nodeIds = List.SetAdd( nodeIds, classification.id )
					nodeIds = List.SetUnion( nodeIds, classification.TemplatesIds )
		
				end
		
				checkVal = $DocTemplates.Util.GetMultilingualNamesForNodes( prgCtx, nodeIds )
		
				if ( checkVal.ok == TRUE )
		
					cacheAssoc.mlNamesCache = checkVal.results
		
					for classification in classTypes
		
						cacheAssoc.classificationNodeName = classification.name
		
						if ( classification.id == selectedClassId )
		
							if ( IsUndefined( selectedTemplateId ) )
		
								if ( Length( classification.Templates ) > 0 )
		
									selectedTemplateId = classification.Templates[ 1 ].id
		
								end
		
							end
		
						end
		
						//find the selected template
		
						for template in classification.Templates
		
		
		
		
		
		
		
		
		
							// build the multilingual data cache using $LLIApi.LanguagePkg.GetMultilingualNames instead of DAPI.GetNodeById for better performance
							checkVal = $DocTemplates.Util.ReplacePlaceholderMultilingual(
										prgCtx,
										template.id,
										Undefined,
										parentNode,
										Undefined,
										classification.id,
										undefined,
										cacheAssoc )
		
							if ( checkVal.ok == TRUE )
		
								mlNamesCache.( Str.Format( "%1_%2", template.id, classification.id ) ) = checkVal.names
		
								//update template name in the classification to use the name with resolved placeholders
		
								checkVal = $DocTemplates.Util.GetMultilingualValue( prgCtx, checkVal.names )
		
								if ( checkVal.ok )
		
									template.name = checkVal.mlValue	//get the name in the user preferred language
									template.activelangCode = checkVal.activelangCode
									template.nodeRec.NAME = checkVal.mlValue
		
								else
		
									//if retrieving mulitlingual value failed, then this is a system error and we must report it...
									ok = FALSE
									apiError = checkVal.apiError
									errMsg = checkVal.errMsg
		
								end
		
							else
		
								echoError(
									Str.Format(
									"ERROR - %1 Unable to resolve placeholder values for template: %2. %3",
									echoThisName,
									template.name,
									checkVal.errMsg ) )
		
							end
		
						end
		
					end
		
				else
		
					ok = FALSE
					apiError = checkVal.apiError
					errMsg = checkVal.errMsg
		
				end
		
			end
		
			if ( ok )
		
				//set data to the response 
				data.classificationRootName = classificationRootName
				data.classTypes = classTypes
				data.selectedClassId = selectedClassId
				data.selectedTemplateId = selectedTemplateId
		
				multilingualCache = Assoc.CreateAssoc()
				multilingualCache.templateNames = mlNamesCache
		
				data.multilingualCache = multilingualCache
		
				fullyQualifiedSelectionKey = Str.Format( "%1_%2", selectedTemplateId, selectedClassId )
		
		
				// data to intialize multilingual widget
		
				if ( IsDefined( selectedTemplateId ) )
		
					selectedTemplateNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, selectedTemplateId )
		
					if ( IsNotError( selectedTemplateNode ) &&
							IsDefined( selectedTemplateNode ) &&
							Type( selectedTemplateNode ) == DAPI.DAPINODETYPE )
		
						//for multilingualLanguages in selectedTemplateNode.pMultilingual
		
						for inputFields in data.multilingual.inputFields
		
							// This needs to be a case sensitive check since the GWT widget is case sensitive.
							// If a case insensitive check is used this check would pass but when the GUI page is 
							// displayed the global icon would not work
		
							if ( inputFields.controlName == nameFieldName )	//only the name property is re-used from the template
		
								templateMlNames = data.multilingualCache.templateNames.( fullyQualifiedSelectionKey )	// = multilingualCache  //selectedTemplateNode.pExtendedData.name.mlNames
								inputFields.values = templateMLNames
		
								/*
								if ( IsDefined( templateMlNames ) )
								
								inputFields.values.( multilingualLanguages.LanguageCode ) = templateMlNames.( multilingualLanguages.LanguageCode )
								
								else
								
								if ( Length( multilingualLanguages.Name ) > 0 )
								
								inputFields.values.( multilingualLanguages.LanguageCode ) = selectedTemplateNode.pExtendedData.name.name
								
								end
								
								end
								 */
		
							end
		
						end
		
		//---voropaev 04.09.2018 add multilingual comments 
						if IsFeature(request, 'multilingCommentsCacheID') && ( inputFields.controlName == commentFieldName )
							Dynamic res = $LLIApi.CacheUtil.Load(prgCtx, Str.StringToInteger(request.multilingCommentsCacheID))
							if res.ok
								Dynamic c, comments = res.objectValue
								inputFields.values = comments
								list locKeys = Assoc.Keys( inputFields.values )
								for c in locKeys
									if( IsDefined( comments.( c ) && comments.( c ) != '' ) )
										data.Comment = comments.( c )
										break
									end
								end
							end
						end
						//-----
						//end
		
		
						checkVal = $CMBase.NodeUtils.UpdateNameToShortName( data, selectedTemplateNode )
		
						if ( checkVal.ok != TRUE )
		
							ok = FALSE
							errMsg = checkVal.errMsg
							apiError = checkVal.apiError
		
						end
		
					end
		
				end
		
			end
		
			retVal.ok = ok
			retVal.errMsg = errMsg
			retVal.apiError = apiError
		
			return retVal
		
		end
	endscript
	
	/*
	public function New()
	
		Dynamic _new = OS.NewTemp( this )
		
		.WrapScript( .Document1Create, '_SubclassReadDataForStepMultilingual', ._SubclassReadDataForStepMultilingual )
		
		return _new
	end
	*/
	
	override script _SubclassSaveStepPost
		function Void _SubclassSaveStepPost(\
					Object 		prgCtx,\
					Dynamic 	request,\
					Dynamic 	response,\
					Assoc 		stepAssoc )
			
			/* Patched for fix adding custom step after this (KPOHR)
			*
			*/
			Assoc		data
			DAPINODE 	templatenode
			DAPINODE 	tn
			Dynamic 	result
			Integer 	InterviewNodeID // ********** Interview support *********
			List 		subNodes
			Object		callback
			Object 		handler
			String 		fname
			String 		s
			String		nodeMimeType
			Integer		index
			
			Object		editableObjs = $WebEdit.EditObjs.GetItem( "ActiveX" )
			Boolean		IsEditableMimeType = FALSE
			Boolean 	useInterview = FALSE // ********** Interview support *********
			Boolean 	isReadOnly = FALSE
			
			data.name = request.name
			
			if ( IsFeature( request, "templatelist" ) )
				
				data.classid = request.templatelist
			else
				
				data.classid = undefined
			end
			
			data.name = request.name
			data.parentid = request.parentID
			data.creationType = request.creationType
			
			stepAssoc.WizUseCustomCreate = TRUE
			handler = $Spdwizard.WizardSubsystem.GetItem( request.objType, request.stepID ) //get the current step handler
			
			//Wizard steps are executed in predefined sequence: Create, Category, Classification and Finish step. If Interview module is
			//installed, then Category step will be handled by the Interview module.	
			//Later step has higher stepId.
			//Since we are in the Create step handler, and the next step is Classification or later, then Category step is disabled
			
			if( request.nextStepID == handler.fStepIDFinish ||
					 request.nextStepID >= $DocTemplates.Document3Classification.fStepID )
				
				stepAssoc.ShowMetaDataStep = FALSE	
			else
				
				stepAssoc.ShowMetaDataStep = TRUE
			end
			
			if( request.TemplateChanged == "true" )
				
				// Template Changed. Reset saved Categories & Classifications
				
				if ( IsFeature( response.cacheAssoc, "CategoryFrame" ) )
					
					Assoc.Delete( response.cacheAssoc, "CategoryFrame" )
				end
				
				if ( IsFeature( response.cacheAssoc, "Document3Classification" ) )
					
					Assoc.Delete( response.cacheAssoc, "Document3Classification" )
				end
			end
			
			switch request.creationType
				
				case "Ex"
					
					fname = request.versionFile + ".DocTemplates"
					
					// updating the LLSYSPARAMS_ASSOC._uploadFilenames with updated versionFile name 
					// so that the existing file upload from the wizard will be valid
					// when checked in GetFileUploadInfo in WEBDOC/WebDocUtils.os
					
					if ( IsFeature( request.( "LLSYSPARAMS_ASSOC" ), "_uploadFilenames" ) )
						
						for index = 1 to Length ( request.( "LLSYSPARAMS_ASSOC" ).( "_uploadFilenames" ) )
							
							if ( request.( "LLSYSPARAMS_ASSOC" ).( "_uploadFilenames" )[index] == request.versionFile )
								
								request.( "LLSYSPARAMS_ASSOC" ).( "_uploadFilenames" )[index] = fname
							end
						end
					end
					
					$Kernel.FileUtils.Copy( request.versionFile, fname )
					stepAssoc.versionFile = request.versionFile = fname
				end
				
				case "New"
					
					if ( $DocTemplates.Util.WindowsClient( request ) )
						
						data.upOnCreate = request.UpOnCreate
					end
				end
				
				default
					
					if( Length( request.creationType ) > Length ( "NewFromTemplate" ) )
						
						s = data.creationType[16:]
						s = s[:Str.Locate( s, "_" )-1]
						data.templateid = Str.StringToInteger ( s )
						
						templatenode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, data.templateid )
						
						if ( IsError( templatenode ) )
							
							response.Error.message = Str.Format ( [DOCTEMPLATES_ERRMSG.CouldNotReadObjectID1], data.templateid )
							return
						end
						
						if ( $Interview )
							
							if ( templatenode.pSubType == $TypeInterview )
								
								InterviewNodeID = templatenode.pID
								useInterview = TRUE
							end
							
							if ( templatenode.pSubType in { $TypeTransactionBinder, $TypeContractFile } ) ||
									 ( IsDefined( $CaseBasic ) && templatenode.pSubType in GetCaseSubTypes() ) 
								
								// Binder / Contract File, or one of the case subtypes
								
								tn = templatenode
								
								if ( templatenode.pSubType == 31066 && ! $CMBase.NodeUtils.IsSubBinder( prgCtx, templatenode ) )
									
									tn = DAPI.GetNodeByID( prgCtx.dApiSess(), DAPI.BY_DATAID, -templatenode.pID )
									
									if ( IsError( tn ) )
										
										response.Error.message = Str.Format( [DOCTEMPLATES_ERRMSG.CouldNotReadObjectID1], -templatenode.pID )
										return
									end
								end
								
								subNodes = DAPI.ListSubNodes( tn, Str.Format( "SubType = %1", $TypeInterview ) )
								
								if ( IsNotError( subNodes ) && Length( subNodes ) > 0 )
									
									interviewNodeID = subNodes[1].pID
									useInterview = TRUE
								end
							end
						end
						
						stepAssoc.UseInterview = useInterview
						//stepAssoc.ShowMetaDataStep = !useInterview
						stepAssoc.InterviewNodeID = InterviewNodeID
						
						if ( !._IsContainer( templatenode ) && !useInterview )
							
							//save document to temp location on the disk
							result = ._SaveDocumentFromTemplateToDisk( prgCtx, templatenode, request )
							
							if ( result.ok )
								
								request.versionFile = result.fileLocation + result.fileName
								stepAssoc.versionFile = request.versionFile
								stepAssoc.versionFile_content_type = result.mimetype
								stepAssoc.versionFile_filename = result.fileLocation + result.versionFileName
								
								//setting the LLSYSPARAMS_ASSOC._uploadFilenames with updated versionFile name 
								//so that the file upload from the template from the wizard will be valid 
								//when checked in GetFileUploadInfo in WEBDOC/WebDocUtils.os
								
								if ( IsFeature( request.( "LLSYSPARAMS_ASSOC" ), "_uploadFilenames" ) )
									
									request.( "LLSYSPARAMS_ASSOC" ).( "_uploadFilenames" ) = 
									List.SetAdd( request.( "LLSYSPARAMS_ASSOC" ).( "_uploadFilenames" ), stepAssoc.versionFile )
								end
								
								//only do edit after creation if upOnCreate is turned on and 
								//content server support the mime type's active X edit
								nodeMimeType = Str.Lower( result.mimetype )
								
								if ( IsNotError( editableObjs ) && \
												IsDefined( editableObjs ) && \
												$doctemplates.Util.WebEditActiveXMimeAccepted( 
										prgCtx, 
																editableObjs, 
																templateNode, 
																nodeMimeType, 
																isReadOnly ) )
									
									IsEditableMimeType = TRUE
								else
									
									IsEditableMimeType = FALSE
								end
								
								if ( ( $DocTemplates.Util.GetConfig ().upOnCreate ) &&
										 IsEditableMimeType &&
										 $DocTemplates.Util.WindowsClient( request ) )
									
									// if the user is allowed to add the document assume it is also allowed to edit it.
									// Checking if he is allowed to edit the template is not a good test. 
									// Testing the destination also doesn't work.
									// Any problems with editing should be resolved in doctemplatesedit
									
									request.UpOnCreate = 'doctemplatesedit'
									data.upOnCreate = request.UpOnCreate
									response.cacheAssoc.uponCreate = data.upOnCreate
									stepAssoc.uponCreate = response.cacheAssoc.uponCreate
								end
							else
								
								response.Error.message = result.errMsg
								return
							end
						end
					end
				end
			end
			
			// ********** Interview support *********
			
			if( stepAssoc.ShowMetaDataStep )
				// *** Patch START ***
				// mvoropaev:
				// in original code was hardcoded redirect to 5 or 10 step, now we can use any custom step. I think it is really corrected logic anyway
				// original code:
				// stepAssoc.nextStepID = ( useInterview ? 5 : 10 ) // Interview : Categories
				if useInterview
					stepAssoc.nextStepID = 5
				end
				// *** Patch END ***
				request.nextStepID = stepAssoc.nextStepID
				
			elseif ( request.nextStepID < 0 && useInterview )
				
				response.Error.message = [DOCTEMPLATES_ERRMSG.TheNextWizardStepMustBeExecuted]
				return
			end
			
			stepAssoc.( .OSName ) = data
			
			if ( !IsFeature( response.cacheAssoc, "CategoryFrame" ) )
				
				// Calculate CatrgoryFrame to set values for early exit
				// needed, because CREATE_CahceID is posted for webnode.Create
				handler = $Spdwizard.WizardSubsystem.GetItem( request.objType, 10 /* Classification Step */ )
				response.cacheAssoc = stepassoc
				handler._SubclassReadDataForStep( prgCtx, response.cacheAssoc, request, response )
			end
			
			// Calculate Document3Classification to set values for early exit
			// not needed. It is done in Create3 from Classification step
			
			//
			// Allow for additional changes to be made on step save
			//
			
			if ( IsFeature( response, 'cacheAssoc' ) &&
					 IsFeature( response.cacheAssoc, 'objType' ) &&
					 Type( response.cacheAssoc.objType ) == IntegerType )
				
				callback = $DocTemplates.DoctemplatesSubsystem.GetItem( response.cacheAssoc.objType )
				
				//
				// Make sure a callback exists for this type
				//
				
				if ( IsDefined( callback ) )
					
					result = callback.SaveStepPostFinished( prgCtx, request, response )
					
					if ( result.ok != TRUE )
						
						response.Error.message = result.errMsg
					end
				end
			end
		end
		
		function List GetCaseSubTypes(\
			Object		prgCtx = Undefined )
			
			Assoc		result = $CaseBasic.Utils.GetCaseTypes( prgCtx )
			if (result.ok)
				return RecArray.ColumnToList(result.caseTypes, 'SubType')
			else
				return {}
			end
		end
	endscript
	
	override function Assoc CustomCreate(\
		Object		prgCtx,\
		Dynamic		request,\
		Dynamic		response )
		
		Assoc		cacheAssoc, parm, tempAssoc, retVal = Assoc.CreateAssoc()//tokenStatus, tmp
		Boolean		checkRequired, ok = TRUE
		Frame		categoryFrame
		Integer		subType
		Object		stepHandler, templateItem, wizardCreationStepStrategy
		
		Record		rmClassAttributes
		Dynamic		checkVal
		Assoc		requestAssoc
		String		errMsg//, wizardCreationStepStrategyType = request.wizardCreationStepStrategyType
		
		if ( !IsFeature( response, "cacheAssoc" ) || IsUndefined( response.cacheAssoc ) )
			
			response.cacheAssoc = Assoc.CreateAssoc()
		elseif ( IsUndefined( response.cacheAssoc.doctemplateConfig ) )
			
			response.cacheAssoc.doctemplateConfig = DOCTEMPLATES::Util.GetConfig( prgCtx, request.objType )
		end
		
		// ******* Interview 
		// Nothing to do if it's an interview: The docs are generated by Perfectus
		if( !( request.objType == $TypeDocument && response.cacheAssoc.UseInterview ) )
			
			//
			// Replace Category Place Holder for Multilingual system and update the request
			//
			$Doctemplates.Util.ReplaceMultilingualCategoryPlaceholderFromRequest(
				prgCtx,
				request,
				response.cacheAssoc )
			
			////////////// Save Categorie Definition (only needed if Exit on first Step)
			stepHandler = $Spdwizard.WizardSubsystem.GetItem( request.objType, 10 /* Category Step */ )
			categoryFrame = stepHandler.GetCategoryFrameFromCache( prgCtx, response.cacheAssoc )
			
			subType = request.ObjType
			templateItem = $DocTemplates.DoctemplatesSubsystem.GetItem( subtype )
			
			if( IsDefined( categoryFrame ) && Length( categoryFrame.fData ) > 0 )
				
				cacheAssoc = categoryFrame.UpdateCache()
				//
				//update the request record with new cacheId
				//
				requestAssoc.CREATE_CacheID = Str.ValueToString( cacheAssoc.CacheID )
				
				//
				// Check for Required Attributes. Its only done for llnode.IsAttrValueRequired() == True in action-create2
				//
				checkRequired = FALSE
				
				if ( IsDefined ( templateItem ) )
					
					checkRequired = templateItem.CheckRequiredInWizard (
										prgCtx,
										request.parentId,
										subType,
										categoryFrame )
				end
				
				if ( checkRequired )
					
					Assoc	required = categoryFrame.CheckAnyRequired( 0 )
					if ( required.AnyRequired )
						
						ok = FALSE
						errMsg = required.AnyRequiredMsg
					end
				end
			else
				
				requestAssoc.CREATE_CacheID = '0'
			end
			
			request = $Doctemplates.Util.AddValueToRecord( request, requestAssoc )
			
			///////////////////////////////////////////////////////////////////////////
			
			// Add template root's RM classification to request so that RM can apply properly
			//
			// need to populate the Template Root's classification attribute
			//
			
			if ( ok )
				
				checkVal = $Doctemplates.Util.GetNodeRMClassAttributes(
							request.prgCtx,
							request.Document1Create.templateid )
				
				if ( checkVal.ok && checkVal.exists )
					
					rmClassAttributes = checkVal.rmClassAttributes
					
					checkVal = $Doctemplates.Util.BindRMClassAttributesToAssoc( rmClassAttributes, requestAssoc )
					
					if ( checkVal.ok )
						
						requestAssoc = checkVal.resultAssoc
					end
					
					request = $Doctemplates.Util.AddValueToRecord( request, requestAssoc )
				end
				
				parm.request = request
				parm.response = response
				parm.prgCtx = prgCtx
				
				if ( IsDefined( templateItem ) )
					
					//Code to retain the sourceparentid when the workspaces are configured to create in different location
					
					if ( IsFeature( request, 'parentId' ) && IsDefined( request.parentId ) && request.parentId != '' )
						
						tempAssoc = Assoc.FromRecord( request )
						tempAssoc.sourceParentId = request.parentId
						request = Assoc.ToRecord( tempAssoc )
					end
					
					request.parentID = templateItem.SetDestinationID(
										request.prgCtx,
										request.parentId,
										subtype,
										parm )
				end
				
				wizardCreationStepStrategy = $DocTemplates.WizardCreationStepStrategySubsystem.DetermineStrategy(
												prgCtx,
												request,
												response,
												response.cacheAssoc )
				
				EchoInfo(
					Str.Format( 'Using the following CreateNode Strategy: %1', wizardCreationStepStrategy.GetUniqueIdentifier() ) )
				
				checkVal = wizardCreationStepStrategy.CreateNode( prgCtx, request, response, response.cacheAssoc )
				
				if ( checkVal.ok == TRUE )
					
					response.cacheAssoc.wizardCreationStepStrategyType = wizardCreationStepStrategy.GetWizardCreationStepStrategyType()
					parm.response.data.node = checkVal.node
					
					////////////// Save Classification (only needed if Classification Step is disabled)
					
					stepHandler = $Spdwizard.WizardSubsystem.GetItem( subType, 20 )// Classification Step
					
					if ( !stepHandler.IsEnabled ( subType, request ) )
						
						checkVal = stepHandler._SubclassCreate3( prgCtx, request, response, Undefined )
						
						if ( checkVal.ok != TRUE )
							
							ok = FALSE
							errMsg = checkVal.errMsg
						end
					end
				else
					
					ok = FALSE
					parm.response.Error.message = checkVal.errMsg
					errMsg = checkVal.errMsg
				end
			end
		end
		
		retVal.ok = ok
		retVal.errMsg = errMsg
		
		return retVal
	end



	override function Assoc ReadDataForStep( Object prgCtx, Dynamic request, Assoc response )

		Assoc   data = response.data

		Assoc   rtnVal
		Dynamic result
		Boolean ok = TRUE
		String  errMsg


		if ( request.cacheID == 0 )

			result = $LLIApi.CacheUtil.New( prgCtx, Assoc.CreateAssoc(), 360 )

			if result.OK

				request.cacheID = result.ObjectID

			end

		end
		
		result = $LLIApi.CacheUtil.Load( prgCtx, request.cacheID )

		if result.OK

			response.cacheAssoc = result.ObjectValue

			result = ._SubclassCreatePre( prgCtx, request, response )

			if IsUndefined( response.Error.message )

				result = ._SubclassReadDataForStep( prgCtx, response.cacheAssoc, request, response )

				if result.OK

					if IsFeature( result, "data" )

						response.data = Assoc.Merge( data, result.data )

					end

					if ( IsFeature ( request, "fbRootID" ) )

						response.data.fbRootID = request.fbRootID
						response.fbRootID = request.fbRootID
						.fbRootID = request.fbRootID

					end

					if IsFeature( result, "cacheAssoc" )

						response.cacheAssoc = result.cacheAssoc

					end

					result = $LLIApi.CacheUtil.Update ( prgCtx, request.cacheID, response.cacheAssoc )

					if !( result.OK )

						ok = FALSE
						errMsg = result.ErrMsg

					end

				else

					ok = FALSE
					errMsg = result.ErrMsg

				end

			else

				ok = FALSE
				errMsg = response.Error.message

			end

		else

			ok = FALSE
			errMsg = result.ErrMsg

		end

		//Get the module name
		response.moduleName = .ModuleName()

		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg

		return rtnVal

	end

end
