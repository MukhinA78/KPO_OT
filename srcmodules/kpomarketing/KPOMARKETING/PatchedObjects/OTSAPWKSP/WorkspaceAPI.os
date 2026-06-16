package KPOMARKETING::PatchedObjects::OTSAPWKSP

public Object WorkspaceAPI inherits OTSAPWKSP::API::WorkspaceAPI

	/**
	 * Returns the workspace types which can be created in the parent node.
	 *
	 * @param {Object} prgCtx               The program context.
	 * @param {DAPINODE} parentNode         The parent node.
	 * @param {Integer} objType             Object type. Default is $TypeEcmWorkspaceType
	 *
	 * @return {Assoc} retVal 
	 * @returnFeature {Boolean} ok          FALSE if an error occurred; TRUE otherwise
	 * @returnFeature {String} errMsg       Error message if an error occurred
	 * @returnFeature {Dynamic} apiError    Error object if an error occurred
	 * @returnFeature {List} wkspTypes      The found workspace types
	 */
	override function Assoc GetWkspTypesForCreate(
		Object			prgCtx,
		DAPINODE		parentNode,
		Integer			objType			= $TypeEcmWorkspace )

		Assoc   checkVal
		Assoc   classification
		Assoc   template
		Assoc   templateData
		Assoc   templatesById
		Assoc   wkspType
		Assoc   wkspTypesById
		Assoc   wkspTypesByNodeIds
		Dynamic apiError
		List    alltemplateIds
		List    classTypes
		List    documentTypes
		List    wkspTypes

		String  errMsg = ''
		Boolean ok = TRUE
		Boolean allowed = FALSE


		if ( $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $TypeECMWorkspace ) )

			checkVal = $OTSAPXECM.Utils.IsSubtypeCreatableInSubtype( prgCtx, objType, parentNode.pSubType )

			if ( checkVal.ok == TRUE )

				if ( $LLIAPI.NodeUtil.CheckPermissions( parentNode, { $PCreateNode } ) )

					allowed = TRUE

				end

			end

			if ( allowed )

				documentTypes = $OTSAPXECM.TemplatePkg.CalcDocumentTypes( prgCtx, parentNode.pID, objType )

				if ( IsDefined( documentTypes ) )

					classTypes = $OTSAPXECM.TemplatePkg.GetDocumentTypes( prgCtx, documentTypes, { objType } )

				end


				if ( IsDefined( classtypes ) && Length( classTypes ) > 0 )

					for classification in classtypes
						//TL
						if ( IsDefined( classification.Templates ) && Length( classification.Templates ) > 0 )
							
							for template in classification.Templates
							
								alltemplateIds = List.SetAdd( alltemplateIds, template.id )
								
							end
							
						end
						//alltemplateIds = List.SetUnion( alltemplateIds, classification.TemplateIds )
						
						//TL end

					end

					if ( Length( alltemplateIds ) > 0 )

						// Get reference types information for all the templates nodes at a time to improve the performance
						checkVal = $Otsapxecm.BusinessWkspLinks.GetRefTypesForNodes( prgCtx, alltemplateIds )

						if ( checkVal.ok == TRUE )

							wkspTypesByNodeIds = checkVal.refTypesByNodeIds

						else

							ok = FALSE
							errMsg = checkVal.errMsg
							apiError = checkVal.apiError

						end

						if ( ok )

							for classification in classtypes

								if ( Length( classification.Templates ) > 0 )

									for template in classification.Templates

										$OTSAPXECM.LoggingUtils.LogDebug(
											"GetWorkspaceTypesForNode",
											this,
											Str.Format( "Template: %1.", template ) )

										checkVal = wkspTypesByNodeIds.( template.id )

										if ( IsDefined( checkVal ) )

											$OTSAPXECM.LoggingUtils.LogDebug(
												"GetWorkspaceTypesForNode",
												this,
												Str.Format( "WkspType: %1.", checkVal ) )

											if ( IsUndefined( wkspTypesById.( checkVal.id ) ) )

												wkspType = Assoc.CreateAssoc()
												wkspType.id = checkVal.id
												wkspType.name = checkVal.name

												if ( checkVal.rm_enabled == 1 )

													wkspType.rm_enabled = TRUE

												else

													wkspType.rm_enabled = FALSE

												end

												wkspTypes += { wkspType }
												wkspTypesById.( wkspType.id ) = wkspType

											else

												wkspType = wkspTypesById.( checkVal.id )

											end

											if ( IsUndefined( templatesById.( { wkspType.id, template.id } ) ) )

												templateData = Assoc.CreateAssoc()
												templateData.id = template.id
												templateData.name = template.name
												templateData.subType = template.subType

												templatesById.( { wkspType.id, template.id } ) = templateData

												if ( IsUndefined( wkspType.templates ) )

													wkspType.templates = { templateData }

												else

													wkspType.templates = { @( wkspType.templates ), templateData }

												end

											end

										end

									end

								end

							end

						end

					end

				end

			end

		end

		return Assoc{ "ok": ok, "errMsg": errMsg, "apiError": apiError, "wkspTypes": wkspTypes }

	end

end
