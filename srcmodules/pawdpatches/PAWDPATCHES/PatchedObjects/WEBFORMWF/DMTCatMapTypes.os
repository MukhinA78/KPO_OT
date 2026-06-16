package PAWDPATCHES::PatchedObjects::WEBFORMWF

public Object DMTCatMapTypes inherits WEBFORMWF::DMTCatMapTypes
	override Function Assoc GetFormTemplateField( \
		Object		prgCtx, \
		Dynamic		theMappedForm, \
		Dynamic		theMappedField, \
		Integer		theCattAttrType )
	
		Assoc		retVal
		
		retVal.OK = True
		
		Object		formTemplatePkg = $FormAPI.FormTemplatePkg
	
		//get the template node
		Dynamic	status = formTemplatePkg.TemplateNodeFromID( prgCtx, theMappedForm.TemplateID )
		
		//now get the template definition
		Dynamic theDef = formTemplatePkg.GetTemplateFieldInfo( status.Template )
		Dynamic fields
		Dynamic fields2

		//find the appropriate field definition slot to check type and get maxrows
		for fields in theDef.Schema.Children
			if ( fields.Type != $AttrTypeSet )
				if ( fields.ID == theMappedField.ID )

					if ( fields.Type == theCattAttrType || ( fields.Type == 301 && theCattAttrType == -7) )
						retVal.OK = True
						retVal.Field = fields
						retVal.SetField = Undefined
					else
						retVal.errMsg = [WEBFORMWF_ERRMSG.TheMappedFormFieldTypeDoesNotMatchTheExpectedType]
						retVal.OK = False
					end
					break
				end
			else
				Boolean found = False
				for fields2 in fields.Children
			
					if ( fields2.ID == theMappedField.ID )

						if ( fields2.Type == theCattAttrType || ( fields2.Type == 301 && theCattAttrType == -7 ) )
							retVal.OK = True
							retVal.Field = fields2
							retVal.SetField = fields
						else
							retVal.errMsg = [WEBFORMWF_ERRMSG.TheMappedFormFieldTypeDoesNotMatchTheExpectedType]
							retVal.OK = False
						end
						found = True
						break
					end
				end
				if ( found )
					break
				end									
			end
		end
		
		if( IsUndefined( retVal.Field ) )
			retVal.errMsg = [WEBFORMWF_ERRMSG.TheMappedFormFieldNoLongerExistsInThisWorkflow]
			retVal.OK = False		
		end
		
		return retVal	
	end
end
