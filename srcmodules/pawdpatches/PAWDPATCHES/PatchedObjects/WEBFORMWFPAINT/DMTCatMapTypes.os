package PAWDPATCHES::PatchedObjects::WEBFORMWFPAINT

public Object DMTCatMapTypes inherits WEBFORMWFPAINT::DMTCatMapTypes
	
	override function Assoc GetFieldData(\
		Object			prgCtx,\
		Record			request,\
		RecArray		workPackage,\
		Assoc			attr,\
		Assoc			mappingData )

		Assoc               data
		Assoc               htmlData
		Assoc               retVal
		Record              r

		//Assoc               attrData = Undefined
		//Boolean             sameName = FALSE
		Dynamic             formTemplateList = undefined
		Object              formTemplatePkg = $FormAPI.FormTemplatePkg
		Integer             attrType = attr.Type

		Boolean             ok = FALSE
		String              errMsg = [WebWFP_ErrMsg.TheWorkflowDoesNotContainAnyAttributesOfTheSameTypeAsTheSelectedCategoryAttributeThereforeAMappingCannotBeDefinedForTheCategoryAttribute]
		Integer             subKey = 1


		for r in workPackage

			if ( { r.Type, r.SubType } == { .fType, .fSubType } )

				formTemplateList = Str.StringToValue( r.UserData )

				break

			end

		end

		if ( attrType == $AttrTypeDate )

			attrType = $AttrTypeFormattedDate

		elseif ( attrType == $AttrTypeBoolean )

			attrType = $AttrTypeCheckBoxBoolean

		end

		if ( IsFeature ( request, 'SubKey' ) )

			subKey = Str.StringToValue( request.SubKey )

		end

		if ( IsDefined ( formTemplateList ) )

			List            theMatchingFormFields = {}


			//Now we need to fetch each template definition
			Integer         formIndex
			Integer         formCount = Length ( formTemplateList )


			//load each form

			for formIndex = 1 to formCount

				if( formTemplateList[ formIndex ].ID == subKey )

					//get the template node
					Dynamic status = formTemplatePkg.TemplateNodeFromID(
										prgCtx,
										formTemplateList[formIndex].TemplateID )


					//now get the template definition
					Dynamic theDef = formTemplatePkg.GetTemplateFieldInfo ( status.Template )
					Dynamic fields
					Dynamic fields2


					//load all matching field types.

					for fields in theDef.Schema.Children

						if ( fields.Type != $AttrTypeSet )

							if ( fields.Type == attrType )
								
								ok = TRUE
								errMsg = ""
								fields.TemplateName = formTemplateList[ formIndex ].Name
								fields.TemplateID = formTemplateList[ formIndex ].ID
								fields.TemplateNodeID = formTemplateList[ formIndex ].TemplateID

								theMatchingFormFields = { @theMatchingFormFields, fields }
							// OVERRIDE - start
							elseif( attrType == -7  && fields.Type == 301 ) // -7 Date attribute
								ok = TRUE
								errMsg = ""
								fields.TemplateName = formTemplateList[ formIndex ].Name
								fields.TemplateID = formTemplateList[ formIndex ].ID
								fields.TemplateNodeID = formTemplateList[ formIndex ].TemplateID

								theMatchingFormFields = { @theMatchingFormFields, fields }
							end
							// OVERRIDE - end

						else

							//set support

							for fields2 in fields.Children

								if ( fields2.Type == attrType )

									ok = TRUE
									errMsg = ""
									fields2.DisplayName = Str.Format(
															'%1.%2',
															fields.DisplayName,
															fields2.DisplayName )
									fields2.TemplateName = formTemplateList[ formIndex ].Name
									fields2.TemplateID = formTemplateList[ formIndex ].ID
									fields2.TemplateNodeID = formTemplateList[ formIndex ].TemplateID

									theMatchingFormFields = { @theMatchingFormFields, fields2 }
								// OVERRIDE - start
								elseif ( attrType == -7  && fields2.Type == 301 ) // -7 Date attribute

									ok = TRUE
									errMsg = ""
									fields2.DisplayName = Str.Format(
															'%1.%2',
															fields.DisplayName,
															fields2.DisplayName )
									fields2.TemplateName = formTemplateList[ formIndex ].Name
									fields2.TemplateID = formTemplateList[ formIndex ].ID
									fields2.TemplateNodeID = formTemplateList[ formIndex ].TemplateID

									theMatchingFormFields = { @theMatchingFormFields, fields2 }
								// OVERRIDE - end
								end

							end

						end

					end

					break

				end

			end

			data.Attributes = theMatchingFormFields
			data.CatAttr = attr
			data.DisplayStyles = $WebLL.WebUtils.DisplayStylesGet( prgCtx )
			data.NameLabel = request.AttrName

			htmlData.ModuleName = 'formwfpaint'
			htmlData.HTMLFile = 'dmtformattribute.html'
			htmlData.Data = data

			retVal.HTMLData = htmlData

		end

		retVal.OK = OK
		retVal.ErrMsg = errMsg

		return( retVal )

	end

end
