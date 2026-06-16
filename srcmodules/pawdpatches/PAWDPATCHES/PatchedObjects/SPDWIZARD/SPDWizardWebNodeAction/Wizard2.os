package PAWDPATCHES::PatchedObjects::SPDWIZARD::SPDWizardWebNodeAction

public Object Wizard2 inherits SPDWIZARD::SpdwizardWebNodeAction::Wizard2
	override script _Finish
		function Assoc _Finish( Object webNode, Record request, Assoc response )
			
			Assoc		cache					
			Assoc		caseTypeSpecificMLInfo	
			Assoc		headerArgs				
			Assoc		ret						
			Assoc		wizCache				
			Assoc		wrCheck					
			DAPINODE	templateNode			
			Dynamic		result					
			Integer		nodeSubType				
			List		caseTypeInfoList		
			Record		reqCopy					
			String		img						
			String		mlCaseName				
			String		name					
			String		url						
	
			Assoc		cacheValue				 = Assoc.CreateAssoc()
			Boolean		isCaseType				 = FALSE
			Boolean		isMLInfoAvailable		 = FALSE
			Boolean		IsContainer				 = request.webNode.LLNode().fContainer
	
	
			//
			// Manage SPDWizard Handlers Un-registration and Registration
			//
	
			if ( $doctemplates )
	
				$doctemplates.Util.ManageSPDWizardHandlersRegistration( request.prgCtx )
	
			end
	
	
			if ( IsContainer )	//revert the condition to pre pat08652...
	
				//
				//Check if this is a CaseType first
				//
	
				if ( IsFeature( webNode, 'IsCaseType' ) && webNode.IsCaseType() == TRUE )
	
					isCaseType = TRUE
	
					result = $Doctemplates.Util.GetCaseTypeInfoList( request.prgCtx, request )
	
					if ( result.ok == TRUE )
	
						caseTypeInfoList = result.caseTypeInfoList
	
					//error logging is done inside of the helper function...
	
					end
	
					// is CMF installed?
	
					if ( $Casebasic )
	
						nodeSubType = request.webNode.LLNode().fSubType
						result = $Casebasic.Utils.GetCaseTypeSpecificMLInfo( caseTypeInfoList, nodeSubType )
	
						if ( result.ok == TRUE )
	
							caseTypeSpecificMLInfo = result.caseTypeSpecificMLInfo
							isMLInfoAvailable = caseTypeSpecificMLInfo.isMLInfoAvailable
							mlCaseName = caseTypeSpecificMLInfo.mlCaseName
	
						end
	
					end
	
				end
	
				name = request.name
				wizCache = $LLIApi.CacheUtil.Load( request.prgCtx, request.cacheID )
	
				// Name is not set in the request when we are not in the 1st step.
	
				if ( wizCache.ok == TRUE )
	
					name = wizCache.ObjectValue.name
	
					if ( IsDefined(
						 	Pattern.Find(
						 		name,
						 		Pattern.CompileFind( '@<Category_<[!_]+>_<[!_/@[]+><[!/]*>@ /@>' ) ) ) && 
						 !IsFeature( wizCache.ObjectValue, 'tempname' ) )
	
						wizCache.ObjectValue.tempname = name
	
					end
	
				end
	
				// perform replace placeholder
	
				if ( IsDefined( wizCache.ObjectValue.tempname ) )
	
					result = $doctemplates.Util.ReplacePlaceholderForRootObjectName(
								 request.prgCtx,
								 request.ObjType,
								 wizCache.ObjectValue.tempname,
								 request.parentId,
								 wizCache )
	
				else
	
					result = $doctemplates.Util.ReplacePlaceholderForRootObjectName(
								 request.prgCtx,
								 request.ObjType,
								 name,
								 request.parentId,
								 wizCache )
	
				end
	
				if ( result.ok )
	
					if ( name != result.name )
	
						name = result.name
						
						//
						// We need to update the cache if the name is changed
						//
						wizCache.ObjectValue.name = name
						$LLiApi.CacheUtil.Update( request.prgCtx, request.cacheId, wizCache.ObjectValue )
	
					end
					
				end
				
				//TL Extension Start (rename the node created by wizard)
				// The patch should be applied in order:
				// 1. _Finish_Doctemplates
				// 2. _Finish_kpodocextension
				//
				// Patched by KPODOCEXTENSION //---------------------------------------------------------------------
				//
				integer classid = wizCache.ObjectValue.Document1Create.classid
				integer parentid = wizCache.ObjectValue.Document1Create.parentid
				if IsDefined(classid) and IsDefined(parentid)
					assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledClassification(request.prgCtx, classid)
					if res.ok and res.value
						dapinode parentNode = DAPI.getNodeById(request.prgCtx.DSession().fSession, DAPI.BY_DATAID, parentid)
						if isNotError(parentNode) 
							assoc categoryDefinitions = wizCache.ObjectValue.categoryFrame.fDefinitions
							assoc categoryData = wizCache.ObjectValue.categoryFrame.fData
							if parentNode.pSubType == 136
								// Generate volume name for workpack
								res = KPODOCEXTENSION::Utils::DocUtils.getAttr_Revision(request.prgCtx, undefined, categoryDefinitions, categoryData)
								string workpackRevision = (res.ok and IsDefined(res.value)) ? res.value : '-1'
								wizCache.ObjectValue.name = Str.Format("%1 (Rev %2) %3", parentNode.pNAME, workpackRevision, wizCache.ObjectValue.name)
								$LLiApi.CacheUtil.Update(request.prgCtx, request.cacheId, wizCache.ObjectValue)
							else
								// Generate system name for controlled document
								res = KPODOCEXTENSION::Utils::SysUtils.generateEdpmSystemNameByWizard(categoryDefinitions, categoryData)
								if res.ok
									if IsDefined(res.value) and Type(res.value) == StringType
										wizCache.ObjectValue.name = res.value
										$LLiApi.CacheUtil.Update(request.prgCtx, request.cacheId, wizCache.ObjectValue)
									else
										res = KPODOCEXTENSION::Utils::DocUtils.getAttr_SupplierNumber(request.prgCtx, undefined, categoryDefinitions, categoryData)
										if res.ok and IsDefined(res.value) and Type(res.value) == StringType
											wizCache.ObjectValue.name = res.value
											$LLiApi.CacheUtil.Update(request.prgCtx, request.cacheId, wizCache.ObjectValue)
										end
									end
								else
									response.error.message = res.errMsg
									return response
								end
							end
						end
					end
				end
				//---------------------------------------------------------------------------------------------------
	
				cacheValue.instanceID = wizCache.ObjectValue.instanceid
				cacheValue.templocation = wizCache.ObjectValue.templocation
				cacheValue.ProcessInfo = Assoc.CreateAssoc()
	
				if ( ( isCaseType == TRUE ) && ( isMLInfoAvailable == TRUE ) )
	
					cacheValue.ProcessInfo.content = 
						Str.Format( [DOCTEMPLATES_HTML.PleaseWaitWhileThe12IsCreatedThisMayTakeAFewMoments], mlCaseName, name )
					cacheValue.ProcessInfo.content2 = 
						Str.Format( [DOCTEMPLATES_HTML.The12WasSuccessfullyCreated], mlCaseName, name )
					headerArgs.title2 = mlCaseName
	
				else
	
					cacheValue.ProcessInfo.content = Str.Format(
														 [DOCTEMPLATES_HTML.PleaseWaitWhileThe12IsCreatedThisMayTakeAFewMoments],
														 request.webNode.Name(),
														 name )
					cacheValue.ProcessInfo.content2 = 
						Str.Format( [DOCTEMPLATES_HTML.The12WasSuccessfullyCreated], request.webNode.Name(), name )
					headerArgs.title2 = request.webNode.Name()
	
				end
	
				img = $Kernel.SystemPreferences.GetPrefGeneral( 'HTMLImagePrefix' )
	
				headerArgs.NoNavPopup = TRUE
				headerArgs.NoGlobalMenu = TRUE
				headerArgs.NoSearchDate = TRUE
				headerArgs.NoFunctionPopup = TRUE
				headerArgs.title1 = [WebDoc_HTMLLabel.Add_]
				headerArgs.imageURL = img + 'icon_add-create.gif'
				headerArgs.imageAlt = [ItemTemplate_AltText.AddCreate]
				headerArgs.titleColor = "#FFFFFF"
				headerArgs.bgImage = img + 'defaultheader.gif'
				cacheValue.ProcessInfo.HeaderArgs = headerArgs
	
				cache = $LLIApi.CacheUtil.New( request.prgCtx, cacheValue )
	
			end	//isContainer
	
			ret = _Finish_Doctemplates( webNode, request, response )
			
			//
			// Make sure there was no error before continuing
			//
	
			if ( !IsFeature( ret, 'error' ) ||
				   !IsFeature( ret.error, 'message' ) ||
				   ( IsUndefined( ret.error.message ) || Length( ret.error.message ) == 0 ) )
	
				if ( cache.ok == TRUE )
	
					cacheValue.ProcessInfo.nexturl = 
						request.SCRIPT_NAME + "?func=doctemplates.ProcessStatus2&cacheid=" + Str.String( cache.ObjectID )
					url = request.SCRIPT_NAME + "?func=doctemplates.ProcessStatus&cacheid=" + Str.String( cache.ObjectID )
					reqCopy = Assoc.ToRecord( Assoc.Copy( Assoc.FromRecord( request ) ) )
					request.handler.BrowserBegone( request.ctxIn, request.ctxOut, reqCopy, url )
	
				end
	
				//
				// Make sure the template id is defined before doing an update. If you have the document wizard running but 
				//  select a document from your desktop templateId will not exists so no update is needed
				//
	
				if ( IsFeature( ret, 'cacheAssoc' ) &&
					   IsFeature( ret.cacheAssoc, 'Document1Create' ) &&
					   IsFeature( ret.cacheAssoc.Document1Create, 'templateId' ) &&
					   IsDefined( ret.cacheAssoc.Document1Create.templateId ) )
	
					templateNode = 
						DAPI.GetNodeByID( request.prgCtx.DapiSess(), DAPI.BY_DATAID, ret.cacheAssoc.Document1Create.templateId )
					$Doctemplates.ColumnUtil.UpdateDisplayLocation( request.prgCtx, ret.data.node, templateNode )
	
				end
	
			end
	
			if ( isContainer && cache.ok )
	
				cacheValue.ProcessInfo.error = ret.error
				cacheValue.ProcessInfo.Status = true
				cacheValue.ProcessInfo.nexturl2 = response.data.nexturl
	
				//
				// integrated from pat08809
				//
	
				if ( IsUndefined( cacheValue.ProcessInfo.nexturl2 ) )
	
					cacheValue.ProcessInfo.nexturl2 = response.location
	
				end
				
				//TL Extension Start (relocate the node created by wizard)
				// The patch should be applied in order:
				// 1. _Finish_Doctemplates
				// 2. _Finish_kpodocextension
				//
				// Patched by KPODOCEXTENSION //---------------------------------------------------------------------
				// Description: Redirect nexturl to created obgect
				if isFeature(ret, 'data') and isFeature(ret.data, 'node') and (ret.data.node.pSUBTYPE == $TypeCompoundDoc)
					if isFeature(cacheValue.ProcessInfo, 'nexturl2') and isDefined(cacheValue.ProcessInfo.nexturl2)
						string compoundLocation, qw1 = cacheValue.ProcessInfo.nexturl2
						integer qw2 = Str.LocateI(qw1, '?func=ll')
						if isDefined(qw2) and (qw2 > 0)
							compoundLocation = qw1[:qw2] + 'func=ll&objId=' + Str.ValueToString(ret.data.node.pID) + '&objAction=browse&viewType=1'
							cacheValue.ProcessInfo.nexturl2 = compoundLocation
						end
					end
				end
				//---------------------------------------------------------------------------------------------------
				//TL Extension End
				
				$LLIApi.CacheUtil.Update( request.prgCtx, cache.ObjectID, cacheValue )
	
			end
	
			// check for and call any WebReport if necessary
			wrCheck = request.prgCtx.SettingsGet( "wrTriggerNextURL" )
	
			if ( ( IsDefined( wrCheck ) ) && ( IsFeature( wrCheck, "redirect" ) ) && ( wrCheck.redirect ) )
	
				// run the WebReport with the nextURL set to the original value
				ret.location = request.SCRIPT_NAME + wrCheck.nextURL + "&nexturl=" + Web.EncodeForURL( request.nextURL )
	
				// there doesn't seem to be a helper function for this so just drop it directly
				Assoc.Delete( request.prgCtx.fSettingsCache, "wrTriggerNextURL" )
	
			end
			// For Regulatory Safety
			if( ret.data && ret.data.node && ret.data.node.pID )
				Dynamic		settings	=	$KPOINTEGRATIONS.RegulatorySafetyUtils.getSettings( request.prgCtx )
				integer		RSCategoryID
				if( isNotError( settings )\
					&& isDefined( settings )\
					&& isFeature( settings, "RegulatorySafetyCategoryID")\
					&& isDefined( settings.RegulatorySafetyCategoryID ) )
					
					RSCategoryID = settings.RegulatorySafetyCategoryID
				end
				Dynamic RSAttrData
				Boolean RScatExists = false
				List tmpCat
				if( RSCategoryID && ret.createInfo )
					RSAttrData = getCreatedAttrData( request.prgCtx, ret.createInfo )
				end
				if( isDefined( RSAttrData ) )
					
					for tmpCat in Assoc.Keys( RSAttrData.fData)
						if RSCategoryID == tmpCat[1]
							RScatExists = true
							break
						end
					end
				end
				if( RScatExists )
					
					//dynamic ch = ret.CreateInfo.fData.( tmpCat ).Values[1].( settings.DummyAttributeID ).Values[ 1 ]
					//if( ch )
						
						ret.location = request.SCRIPT_NAME + "?func=ll&objId=" + str.string( ret.data.node.pParentID )+ "&objAction=browse&viewType=1"
					//end
				end
			end
			
			return ret
		
		end
		//script _Finish_Doctemplates
		function Assoc _Finish_Doctemplates( Object webNode,Record request, Assoc response)
						
			Assoc		result
			Dynamic		status
			Object		handler
			Object		prgCtx = request.prgCtx
			Object		dapiCtx = prgCtx.DSession()
			Boolean		ok = TRUE
		
			if ( dapiCtx.StartTrans() )
				request = ReadCache( prgCtx, request, response )
				
				// WizUseCustomCreate - Let the Wizard Step handle the creation
				if ( IsFeature( request, "WizUseCustomCreate" ) && IsDefined( request.WizUseCustomCreate ) && request.WizUseCustomCreate )
					Assoc	customCreateResult
					
					// call each steps create
					List	CustomSteps = $Spdwizard.WizardSubsystem.GetItems( request.objType )
					if IsDefined( request )
						CustomSteps = ._removeStepsFromList( CustomSteps, request.objType, request )
					end
					for handler in CustomSteps
						customCreateResult = handler.CustomCreate( prgCtx, request, response )
						if ( !customCreateResult.OK )
							ok = false
							response.error.message = customCreateResult.ErrMsg
							break
						end
					end
				else // Otherwise use good ol' Livelink
					//	Assign back to input request
					Assoc parm
					parm.request = request
					parm.response = response
					parm.prgCtx = prgCtx
					
					webNode.("Action-Create2")(parm)
		
					ok = IsUnDefined( parm.response.error.message )
				end
				// Give each step a chance to do their thing
				if ok 
					List	steps = $Spdwizard.WizardSubsystem.GetItems( request.objType )
					if IsDefined( request )
						steps = ._removeStepsFromList( steps, request.objType, request )
					end
					for handler in steps
						result = handler._SubclassCreate3( prgCtx, request, response, status )
					
						if !result.OK
							ok = false
							response.error.message = result.ErrMsg
							break
						end
					end
				end
				
				
				// Set the redirect and nuke the cache
				if ok
					// Redirect if successful
					response.location = request.nextURL
					$LLIApi.CacheUtil.Delete( prgCtx, request.cacheID )
				end
			else
				response.error.message = [LLAPI_LLNodeErr.CouldNotStartATransaction]
				ok = false
			end
			
			// close the transaction
			if !dapiCtx.EndTrans( ok )	
				response.error.message = Str.Format( 'Could not end a SQL transaction' )
			end
			
			return response
		end
		
		function Record ReadCache( Object prgCtx, Dynamic request, Dynamic response )
			
			Assoc		data
			Assoc		result
		
			String 		key
			Integer cacheID = request.cacheID
			
			// useful functions in the handler
			Object handler = $Spdwizard.WizardSubsystem.GetItem( request.objType, 1 )
			
			result = $LLIApi.CacheUtil.Load( prgCtx, cacheID )
			
			request = Assoc.FromRecord( request )
			
			if result.OK
				for key in Assoc.Keys( result.ObjectValue )
					request.( key ) = result.ObjectValue.( key )
				end
				
				// This mimics the category popup window when doing a normal add 
				Frame f = handler.GetCategoryFrameFromCache(prgCtx, result.ObjectValue)	
				if IsDefined(f)
					result = f.UpdateCache()
					request.CREATE_CacheID = Str.ValueToString(result.CacheID)
				end
			
				// Add all defaults if we miss some information
				List	steps = $Spdwizard.WizardSubsystem.GetItems( request.objType )
				if IsDefined( request )
					steps = ._removeStepsFromList( steps, request.objType, request )
				end
				for handler in steps
					data = handler.GetDefaults()
					for key in Assoc.Keys( data )
						if !Assoc.IsKey( request, key )
							request.( key ) = data.( key )
						end
					end
				end
			end
			
			return Assoc.ToRecord( request )
		end
		
		function Dynamic getCreatedAttrData(Object prgCtx, Assoc createInfo)
			if( isFeature( createInfo, 'request') && IsFeature(createInfo.request, "categoryFrame"))
				return createInfo.request.categoryFrame	
			elseif( isFeature( createInfo, 'request') \
						&& createInfo.request.HTTP_USER_AGENT	== 'Enterprise Connect' \
						&& IsFeature(createInfo, 'attrCacheID'))
				Assoc	attrCache = $LLIApi.CacheUtil.Load( prgCtx, createInfo.attrCacheID )
				if (attrCache.ok)
						return attrCache.objectValue
				else
						return Undefined
				end
			else
				return Undefined
			end
		end
	endscript
end
