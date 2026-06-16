package PAWDATTRIBUTES::PatchedObjects::BusinessWorkspaceWidget

public object Attributes inherits OTSAPWKSP::BusinessWorkspaceWidget::Attributes

	override Script GetAttributeValue


		// Returns the attribute value for the specified category and attribute name.
		//
		// Parameters:
		//		prgCtx			Context
		//		categories		All categories of the node
		//		catId			ID of the category
		//		name			Name or id of the category attribute
		//
		// Returns:
		//		The value of category attribute 

		function Assoc GetAttributeValue( Object prgCtx, Assoc categories, Integer catId, Dynamic name )

			Assoc	retVal
			Assoc	result

			List attrSet = categories.AttrData.AttrGroupList()
			List l
			List as

			for as in attrSet

				if catId == as[1]

					l = as

					break

				end

			end

			if IsDefined( categories.AttrData.fDefinitions.( l ) )

				Assoc cat

				for cat in categories.AttrData.fDefinitions.( l ).Children

					if IsDefined( cat.Children ) // AttrSet

						Assoc child

						for child in cat.Children

							if child.DisplayName == name || child.ID == name

								List values = categories.AttrData.fData.( l ).Values[ 1 ].( cat.ID ).Values[1].( child.ID ).Values
								retVal = GetValue( prgCtx, child, values )

								break

							elseif ( cat.DisplayName == name || cat.ID == name )\
									&&
									 ( Str.CmpI( child.DisplayName, "name" ) == 0 ) // When name specifies a Set, we look for a attribute with the name "name"

								Dynamic values = categories.AttrData.fData.( l ).Values[ 1 ].( cat.ID ).Values
								Integer i

								for i = 1 to Length( values )

									result = GetValue( prgCtx, child, Values[i].( child.ID ).Values )

									if Length( result.valuesPlain ) > 0

										retVal.valuesPlain = { @retVal.valuesPlain, result.valuesPlain }

									end

								end

								break

							end

						end

					elseif cat.DisplayName == name || cat.ID == name

						List values = categories.AttrData.fData.( l ).Values[ 1 ].( cat.ID ).Values
						retVal = GetValue( prgCtx, cat, values )

						break

					end

				end

			end

			if IsUndefined( retVal.ok )

				retVal.ok = TRUE

			end

			return retVal

		end

		function Assoc GetValue( Object prgCtx, Assoc attrDef, List values )
			Assoc	rtnVal
			Object	attrTypeDef = $LLIApi.LLAttributeSubsystem.GetItem( attrDef.type )
			Dynamic	val
			String  s

			rtnVal.valuesPlain = {}
			rtnVal.valuesHTML = {}
			rtnVal.valuesDetails = {}

			if IsFeature( attrTypeDef, 'DisplayValueGet' )

				for val in values

					s = attrTypeDef.DisplayValueGet( prgCtx, attrDef, val )
					rtnVal.valuesPlain = { @rtnVal.valuesPlain, s }
					rtnVal.valuesHTML = { @rtnVal.valuesHTML, Web.EscapeHTML( s ) }

				end

			elseif attrDef.type == 10145 || attrDef.type == 10140 // 10145 = cpdbname, 10140 = cpdb group

				rtnVal.valuesPlain = values[1]
				rtnVal.valuesHTML = Web.EscapeHTML( values[1] )

			elseif attrDef.type == 14 // user

				Integer userId

				for userId in values

					if IsDefined( userId )

						s = $LLIAPi.UsersPkg.UserDisplayNameGet( prgCtx, userId, TRUE )
						rtnVal.valuesPlain = { @rtnVal.valuesPlain, s }
						rtnVal.valuesHTML = { @rtnVal.valuesHTML, Web.EscapeHTML( s ) }
						UAPISESSION uapiSess = UAPI.AllocSession( prgCtx.fDbConnect.fLogin )
						RecArray userData = UAPI.GetByID( uapiSess, userId )

						if Length( userData ) > 0

							Record rec = userData[1]
							Assoc details = Assoc.CreateAssoc()
							details.DisplayName = s
							details.UserId = userId
							details.Login = rec.Name
							details.Email = rec.MailAddress
							details.Type = rec.Type
							rtnVal.valuesDetails = { @rtnVal.valuesDetails, details }

						end

					end

				end

				rtnVal.typeName = "User"
			// OVERRIDE Begin
			elseif attrDef.type == 600 // dictionary
			
				list v = $KPODictionaries.Utils.getDisplayText( prgCtx, attrDef.DictionaryID, attrDef.DictionaryTableName, attrDef.CurrentPrimaryKey, values)
				rtnVal.valuesPlain = v
				rtnVal.valuesHTML = v
			elseif attrDef.type == 632 // StringKeyPopUp
				Dynamic keyVal
				for keyVal in Web.FromJSON(attrDef.attrRecordsData)
					if keyVal.key == values[1]
						rtnVal.valuesPlain = keyVal.value
						rtnVal.valuesHTML = keyVal.value
						break
					end
				end
			//OVERRIDE End	
			elseif attrTypeDef.fDataType == DateType

				for val in values

					if IsDefined( val )

						rtnVal.valuesPlain = { @rtnVal.valuesPlain, Date.DateToString( 
							val, 
																		attrDef.TimeField ? .fISODateTimeFormat : .fISODateFormat ) }

						rtnVal.valuesHTML = { @rtnVal.valuesHTML, Web.EscapeHTML(  
							$LLIAPI.FormatPkg.FormatDate( val, $LLIAPI.FormatPkg.GetHTMLDateFormatString() ) ) }


					else

						rtnVal.valuesPlain = { @rtnVal.valuesPlain, '' }
						rtnVal.valuesHTML = { @rtnVal.valuesHTML, '' }

					end

				end

				rtnVal.typeName = attrDef.TimeField ? "DateTime" : "Date"

			elseif IsFeature( attrTypeDef, 'ValueToDisplayValue' )

				for val in values

					if IsDefined( val )

						Assoc result = attrTypeDef.ValueToDisplayValue( prgCtx, attrDef, val )

						if result.ok

							val = result.displayValue

						end

						val = Str.String( val )
						rtnVal.valuesPlain = { @rtnVal.valuesPlain, val }
						rtnVal.valuesHTML = { @rtnVal.valuesHTML, Web.EscapeHTML( val ) }

					end

				end

			else

				for val in values

					if IsDefined( val )

						s = Str.String( val )
						rtnVal.valuesPlain = { @rtnVal.valuesPlain, s }
						rtnVal.valuesHTML = { @rtnVal.valuesHTML, Web.EscapeHTML( s ) }

					else

						rtnVal.valuesPlain = { @rtnVal.valuesPlain, '' }
						rtnVal.valuesHTML = { @rtnVal.valuesHTML, '' }

					end

				end

			end

			if !IsDefined( rtnVal.typeName )

				if IsDefined( val )

					rtnVal.typeName = DatatypeName( Type( val ) )

				else

					rtnVal.typeName = DatatypeName( attrTypeDef.fDataType )

				end

			end

			return rtnVal

		end



	endscript

end
