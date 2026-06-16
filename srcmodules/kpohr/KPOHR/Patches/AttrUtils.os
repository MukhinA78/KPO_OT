package KPOHR::Patches

public object AttrUtils inherits OTSAPXECM::Utils::AttrUtils
	override function Assoc SetAttributes( 
		Object prgCtx, 
											Frame wsCategory, 
											Dynamic/*Frame|Assoc*/ inAttrData, 
											Boolean utcToLocal = TRUE, 
											Object bulkCreateConfig = Undefined )
		/*
		 * Patched by KPOHR
		 * convert sap string keys to our dictionary RecordID 
		 */
		Assoc retval
		retval.ok = TRUE
		Assoc	result

		Boolean logDebug = ( IsUndefined( bulkCreateConfig ) || bulkCreateConfig.fBulkContext.fPerfLogsEnabled )

		if ( logDebug )

			$OTSAPXECM.LoggingUtils.LogDebug( "SetAttributes", this, "Begin" )

		end

		Integer		categoryNodeId = wsCategory.fId
		Integer		categoryNodeVersion = undefined
		Dynamic/*Frame|Assoc*/ attrDataFromDefinition = undefined
		Dynamic/*Frame|Assoc*/ attrData = undefined

		Integer		categoryDefinitionId = undefined
		Assoc		categoryDefinitionChildrenLookupCache = Assoc.CreateAssoc()
		Assoc		attrAlreadyCleared = Assoc.CreateAssoc()
		Assoc		categoryChild
		List		categoryKey
		Object		adminPrgCtx					 = $OTSAPXECM.Utils.GetAdminPrgCtx( prgCtx )

		//handle case, where only mappings are there and return immediately

		if ( !IsFeature( wsCategory, "fProperties" ) && !IsFeature( wsCategory, "fPropertyGroups" ) )

			retVal.attrData = inAttrData

			if ( logDebug )

				$OTSAPXECM.LoggingUtils.LogDebug( "SetAttributes", this, { prgCtx, wsCategory, inAttrData } )
				$OTSAPXECM.LoggingUtils.LogDebug( "SetAttributes", this, attrData )
				$OTSAPXECM.LoggingUtils.LogDebug( "SetAttributes", this, "End" )

			end

			return retval

		end

		result = .CheckAndFixWSCategories( prgCtx, wsCategory )

		if ( ! result.ok )

			retVal = result

		end

		if ( retVal.ok )

			if ( IsUndefined( bulkCreateConfig ) )

				result = .GetCategoryDefinition( adminPrgCtx, wsCategory.fId )

				if ( ! result.ok )

					retVal = result

				else

					categoryNodeId = wsCategory.fId
					categoryNodeVersion = result.categoryNodeVersion
					attrDataFromDefinition = result.attrData
					categoryKey = { categoryNodeId, categoryNodeVersion }

				end

			else

				result = bulkCreateConfig.GetCategoryDefinition( adminPrgCtx, wsCategory.fId )

				if ( ! result.ok )

					retVal = result

				else

					categoryNodeId = wsCategory.fId
					categoryNodeVersion = result.categoryNodeVersion
					attrDataFromDefinition = Str.StringToValue( Str.ValueToString( result.attrData ) )
					categoryKey = { categoryNodeId, categoryNodeVersion }

				end

			end

		end

		// if category definition was found
		// and there is no version conflict with categories on workspace then
		// attach category to Workspace

		if ( retval.OK )

			Assoc attrDataOld = Assoc.CreateAssoc()

			Boolean versionConflict = FALSE

			// Generate a list of category definition keys 
			// on workspace {12345,4} = {catID, versionID}
			List keys
			if( isDefined( inAttrData ) && isFeature( inAttrData, 'fData' ) && Type( inAttrData.fData ) == Assoc.AssocType )
				
				keys = Assoc.Keys( inAttrData.fData )
				Dynamic key
				
				for key in keys
					
					if ( key[1] == categoryNodeId && key[2] != categoryNodeVersion )
						
						versionConflict = TRUE
						categoryKey = { categoryNodeId, key[2] } // Update with new version
						
						break
					end
				end
			end
			
			if ( !versionConflict )

				attrDataOld.ok = TRUE
				attrDataOld.AttrData = attrDataFromDefinition

			else

				attrDataOld.ok = FALSE
				attrDataOld.AttrData = UNDEFINED

			end

			Assoc attrDataAdd = Assoc.CreateAssoc()
			attrDataAdd.ok = TRUE
			attrDataAdd.AttrData = inAttrData

			Assoc attrDataNew = .AddCats( attrDataOld, attrDataAdd )
			attrData = attrDataNew.AttrData

			if( IsFeature( wsCategory, "fNonInherit" ) )

				attrData.fData.( categoryKey ).NonInherit = wsCategory.fNonInherit

			end

		end


		// create a Assoc with all property definitions in it - key is DisplayName

		if ( retval.OK )

			categoryDefinitionId = attrData.fDefinitions.( categoryKey ).ID
			List children = attrData.fDefinitions.( categoryKey ).Children

			for categoryChild in children

				categoryDefinitionChildrenLookupCache.( categoryChild.DisplayName ) = categoryChild

			end

		end

		// Set property values

		if ( retval.OK )

			Assoc catAttr = UNDEFINED

			Assoc convCtxt
			convCtxt.prgCtx = prgCtx
			convCtxt.sourceTimezone = utcToLocal ? $OTSAPXECM.DateUtils.TZ_UTC   : $OTSAPXECM.DateUtils.TZ_LOCAL
			convCtxt.targetTimezone = utcToLocal ? $OTSAPXECM.DateUtils.TZ_LOCAL : $OTSAPXECM.DateUtils.TZ_UTC
			convCtxt.sourceDateFormat = $OTSAPXECM.DateUtils.DFLT_DATE_TIME_FMT
			convCtxt.targetDateFormat = $OTSAPXECM.DateUtils.DFLT_DATE_TIME_FMT

			// List of properties

			if ( IsFeature( wsCategory, "fProperties" ) )

				List wsProperties = wsCategory.fProperties
				Frame wsProperty

				for wsProperty in wsProperties

					String wsPropertyName = wsProperty.fName

					if ( Assoc.IsKey( categoryDefinitionChildrenLookupCache, wsPropertyName ) )

						categoryChild = categoryDefinitionChildrenLookupCache.( wsPropertyName )
						catAttr = attrData.fData.( categoryKey ).Values[categoryDefinitionId].( categoryChild.ID )

						// Check for number of values that exceed attribute defined Max

						if ( Length( wsProperty.fValues ) > categoryChild.MaxRows )

							retval.ok = FALSE
							retval.errMsg = [OTSAPXECM_ERROR.AttributeRowIDExceedsMax]

							break

						end

						if ( IsDefined( catAttr ) )

							List valuesConverted = {}

							categoryChild.readOnly = TRUE

							if ( categoryChild.Type == StringType )

								valuesConverted = wsProperty.fValues

							elseif ( categoryChild.Type == $AttrTypeReferenceAttr )

								valuesConverted = wsProperty.fValues

								//if the value is not generated already, it will be generated through CBCreatePre node call-back

								if ( wsProperty.fValues[ 1 ] == '' )

									valuesConverted = 
									attrData.fData.( categoryKey ).Values[ categoryDefinitionId ].( categoryChild.ID ).Values

								elseif ( IsDefined( attrData.fData.( categoryKey ).Values[ categoryDefinitionId ].

															  ( categoryChild.ID ).
															  Values[ 1 ] ) &&
										 wsProperty.fValues[ 1 ] != attrData.fData.( categoryKey ).Values[ categoryDefinitionId ].
																										   ( categoryChild.ID ).
																										   Values[ 1 ] )

									valuesConverted = 
									attrData.fData.( categoryKey ).Values[ categoryDefinitionId ].( categoryChild.ID ).Values

								end

							else

								// convert every list item from string to native datatype

								Dynamic wsPropertyValue

								for wsPropertyValue in wsProperty.fValues
									// ***** KPOHR patch start
									if IsFeature(categoryChild, "DictionaryTableName") && IsDefined(categoryChild.DictionaryTableName)
										if IsDefined(wsPropertyValue)
											if wsPropertyValue == '00000000'
												wsPropertyValue = Undefined
											else
												//Object 		adminCtx = $SSCOMMON.Utils.getAdminPrgCtx()
												Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'DictSyncAgentSettings' )
												if IsDefined(settings) && IsFeature(settings, "fms")
													Assoc fm
													for fm in settings.fms
														if fm.dbTable == categoryChild.DictionaryTableName
															Assoc res = $KPOHR.Utils.GetRecordIdBySapKey(prgCtx, str.trim(str.string(wsPropertyValue)), fm)
															if res.ok
																integer ___v = Str.StringToInteger( res.value )
																wsPropertyValue = ___v
															else
																//wsPropertyValue = undefined
															end
															break
														end
													end
												end
											end
										end
									end
									// ***** KPOHR patch end
									result = $otsapxecm.AttrUtils._StringToValue( convCtxt, wsPropertyValue, categoryChild, logDebug )
									Dynamic valueTyped = result.value

									if ( result.OK == TRUE )

										// in case a list of valid values is defined, check it and set value only if it is valid

										result = ._checkValueValid( prgCtx, valueTyped, categoryChild )

										if ( result.OK != TRUE )

											valueTyped = UNDEFINED
											retVal.OK = FALSE
											retVal.errMsg = result.errMsg

											break

										end

									else

										retVal.OK = FALSE
										retVal.errMsg = result.errMsg

										break

									end

									valuesConverted = { @valuesConverted, valueTyped }

								end

								if ( retVal.OK != TRUE )

									break

								end

							end


							if ( categoryChild.MaxRows > 1 )

								if ( !Assoc.IsKey( attrAlreadyCleared, catAttr.ID ) )

									catAttr.Values = { UNDEFINED }
									attrAlreadyCleared.( catAttr.ID ) = TRUE

								end

								// in case multiple rows extend list of values if there are already values set

								if ( IsUndefined( catAttr.Values[ 1 ] ) )

									catAttr.Values = valuesConverted

								else

									// extend list of values
									List values = catAttr.Values
									values = { @values, @valuesConverted }
									catAttr.Values = values

								end

							else

								catAttr.Values = valuesConverted

							end


							// Check again for values exceeding the designated MaxRow

							if ( Length( catAttr.Values ) > categoryChild.MaxRows )

								retval.ok = FALSE
								retval.errMsg = [OTSAPXECM_ERROR.AttributeRowIDExceedsMax]

								break

							end

						end

					end

				end

			end


			// List of property groups

			if ( IsFeature( wsCategory, "fPropertyGroups" ) )

				List wsPropertyGroups = wsCategory.fPropertyGroups
				Frame wsPropertyGroup

				for wsPropertyGroup in wsPropertyGroups

					String wsPropertyGroupName = wsPropertyGroup.fName

					// Look for matching category definition (match by display name of property group)

					if ( Assoc.IsKey( categoryDefinitionChildrenLookupCache, wsPropertyGroupName ) )

						categoryChild = categoryDefinitionChildrenLookupCache.( wsPropertyGroupName )
						Assoc catGroupAttr = attrData.fData.( categoryKey ).Values[categoryDefinitionId].( categoryChild.ID )
						//Assoc catGroupTmpl = attrData.fDefinitions.(categoryKey).ValueTemplate.Values[categoryDefinitionId].(categoryChild.ID)

						// Create cache for lookup of children in property group
						Assoc categoryDefinitionGroupChildrenLookupCache = Assoc.CreateAssoc()
						List groupChildren = categoryChild.Children
						Assoc groupCategoryChild

						for groupCategoryChild in groupChildren

							categoryDefinitionGroupChildrenLookupCache.( groupCategoryChild.DisplayName ) = groupCategoryChild

						end

						// handle the property group values: process each propertyGroupValue

						Frame wsPropertyGroupValues = wsPropertyGroup.fValues

						// handle the property rows: process each row

						List wsPropertyRows = wsPropertyGroupValues.fRows

						// Add missing rows in the category data by creating empty rows
						// empty rows are filled below with valid values
						// and to solve SAPRM-6992 remove rows, when there are more than we need

						// check maxrows
						Integer numRows = Length( wsPropertyRows )

						if ( numRows > categoryChild.MaxRows )

							retval.ok = FALSE
							retval.errMsg = [OTSAPXECM_ERROR.AttributeRowIDExceedsMax]

							break

						end

						if ( Length( wsPropertyRows ) == 0 )

							// just add an empty row. values will be filled later in this method.
							Frame emptyRowFrame = Frame.New( {} )
							Frame.AddSlot( emptyRowFrame, "fColumns", {} )
							wsPropertyRows = { emptyRowFrame }
							numRows = 1

						end

						Integer rowIndex

						if Length( catGroupAttr.Values ) > numRows

							// remove superflous rows
							catGroupAttr.Values = catGroupAttr.Values[1:numRows]

						end

						// Now iterate all rows delivered by the web service
						// (or the one row created as the minimum row) and copy the
						// values of each column into the corresponding category attributes.
						Frame wsPropertyRow

						for rowIndex = 1 to Length( wsPropertyRows )

							Boolean newRow = FALSE

							if ( rowIndex == Length( catGroupAttr.Values ) + 1 )

								// add additional row
								newRow = TRUE
								catGroupAttr.Values = { @catGroupAttr.Values, Assoc.CreateAssoc() }

							elseif ( rowIndex > Length( catGroupAttr.Values ) + 1 )

								retval.ok = FALSE
								retval.errMsg = [OTSAPXECM_ERROR.AttributeRowIDExceedsMax]

								break

							end

							wsPropertyRow = wsPropertyRows[ rowIndex ]


							// handle the property row: process the columns

							List wsGroupProperties = wsPropertyRow.fColumns
							Assoc wsGroupPropertiesByName = Assoc.CreateAssoc()
							Frame wsGroupProperty

							for wsGroupProperty in wsGroupProperties

								wsGroupPropertiesByName.( wsGroupProperty.fName ) = wsGroupProperty

							end

							for groupCategoryChild in groupChildren

								String wsGroupPropertyName = groupCategoryChild.DisplayName
								wsGroupProperty = wsGroupPropertiesByName.( wsGroupPropertyName )

								Boolean writeDefault = ( categoryChild.MaxRows > 1 )

								if ( newRow )

									catAttr = Assoc.CreateAssoc()
									catAttr.ID = groupCategoryChild.ID
									catGroupAttr.Values[ rowIndex ].( groupCategoryChild.ID ) = catAttr
									writeDefault = TRUE

								end

								catAttr = catGroupAttr.Values[ rowIndex ].( groupCategoryChild.ID )

								if ( IsDefined( catAttr ) && IsDefined( wsGroupProperty ) )

									groupCategoryChild.readOnly = TRUE

									// For reference attribute it's a special case, value can be generated through CallBacks "CBCreatePre or CBCreate"
									// and it will be available in inAttrData. So before clearring catAttr.Values to empty, taking that value.  
									// For reference attribute number of rows always only one. As we have set fUseRows = FALSE for reference attribute

									String referenceAttributeValue = ''

									if ( groupCategoryChild.Type == $AttrTypeReferenceAttr )

										referenceAttributeValue = 
										inAttrData.fData.( categoryKey ).Values[ categoryDefinitionId ].
												  ( categoryChild.ID ).
										Values[ rowIndex ].( groupCategoryChild.ID ).Values[ 1 ]


									end

									catAttr.Values = {}
									writeDefault = TRUE

									// handle the property: process each value

									Dynamic wsGroupPropertyValue

									// Check for number of values that exceed attribute defined Max

									if ( Length( wsGroupProperty.fValues ) > groupCategoryChild.MaxRows )

										retval.ok = FALSE
										retval.errMsg = [OTSAPXECM_ERROR.AttributeRowIDExceedsMax]

										break

									end

									for wsGroupPropertyValue in wsGroupProperty.fValues

										if ( groupCategoryChild.Type == $AttrTypeReferenceAttr )

											//if the value is not generated already, it will be generated through CBCreatePre or CBCreate node call-back

											if ( wsGroupPropertyValue == '' || 
													   IsDefined( referenceAttributeValue ) && 
													    wsGroupPropertyValue != referenceAttributeValue )

												wsGroupPropertyValue = referenceAttributeValue

											end

										end

										result = $otsapxecm.AttrUtils._StringToValue( convCtxt, wsGroupPropertyValue, groupCategoryChild, logDebug )

										if ( result.OK == TRUE )

											Dynamic groupValueTyped = result.value
											// in case a list of valid values is defined, check it and set value only if it
											// is valid
											result = ._checkValueValid( prgCtx, groupValueTyped, groupCategoryChild )

											if ( result.OK == TRUE )

												catAttr.Values = { @catAttr.Values, groupValueTyped }
												writeDefault = FALSE

											else

												retVal.OK = FALSE
												retVal.errMsg = result.errMsg

												break

											end

										else

											retVal.OK = FALSE
											retVal.errMsg = result.errMsg

											break

										end

									end

									if ( retVal.OK != TRUE )

										break

									end

								end

								if ( IsDefined( catAttr ) && writeDefault )

									if groupCategoryChild.Type==BooleanType

										catAttr.Values = { FALSE }

									else

										catAttr.Values = { Undefined }

									end

								end

							end

							if ( retVal.OK != TRUE )

								break

							end

						end

						if ( retVal.OK != TRUE )

							break

						end

					end

				end

			end

		end

		if ( retval.ok )

			retval.attrData = attrData

			if ( logDebug )

				$OTSAPXECM.LoggingUtils.LogDebug( "SetAttributes", this, { prgCtx, wsCategory, inAttrData } )

			end

		else

			$OTSAPXECM.LoggingUtils.LogError( "SetAttributes", this, { prgCtx, wsCategory, inAttrData } )
			$OTSAPXECM.LoggingUtils.LogError( "SetAttributes", this, retval.errMsg )

		end

		if ( logDebug )

			$OTSAPXECM.LoggingUtils.LogDebug( "SetAttributes", this, attrData )
			$OTSAPXECM.LoggingUtils.LogDebug( "SetAttributes", this, "End" )

		end

		return retval

	end

end
