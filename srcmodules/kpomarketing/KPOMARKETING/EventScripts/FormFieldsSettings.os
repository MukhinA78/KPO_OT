package KPOMARKETING::EventScripts

public Object FormFieldsSettings inherits KPOMARKETING::GeneralCallback
	
	public		String	fKPO_FormFieldsSettings = 'KPO: Marketing: Set form fields visible'
	
	Script KPO_FormFieldsSettings

		function Assoc FormFieldsSettingsExecute(\
			Object		prgCtx,\ // Program session
			WAPIWORK	work,\ // Work object
			Integer		workID,\ // Work identifier
			Integer		subWorkID,\ // SubWork identifier
			Integer		taskID,\ // Task identifier
			Integer		returnSubWorkID,\ // Return subWork identifier
			Integer		returnTaskID,\ // Return task identifier
			Dynamic		extraData )		// Extra data
			
			Dynamic		taskInfo = $WFMain.WAPIPkg.GetMapStatusInfo( prgCtx, workID, subWorkID )
			RecArray	workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			Dynamic		taskForm, formSettings, formValues, taskData, schema, result, resForm
			String		formName = 'DAA Acts View Form',
						initName = taskInfo.WorkRec.SubWork_Title,
						replaceName = '<WorkflowTitle />',
						attrTemplateName = 'TemplateName',
						templateName
			Object		formObj = $WFMain.WFPackageSubsystem.GetItemByName( 'Form' ),
						wSession = prgCtx.wSession()
			Record		pkg
			Boolean		success = FALSE
			WAPIMAPTASK	task
			Integer		stepID
			
			Assoc		retVal, workAttrValues = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
			
			if ( !workAttrValues.ok )
				
				return workAttrValues
			end
			
			Assoc	attrVals = workAttrValues.value
			
			if ( IsDefined( attrVals ) && IsFeature( attrVals, attrTemplateName ) && \
				IsDefined( attrVals.( attrTemplateName ) ) && Length( attrVals.( attrTemplateName ) ) > 0 )
				
				templateName = Str.String( attrVals.( attrTemplateName )[1] )
			end	
			
			result = WFMAIN::WAPIPkg.GetMapStatusInfo( prgCtx, workID, subWorkID )
			
			if ( result.OK == FALSE )
				
				return result
			end
			
			for pkg in workData
				
				if( pkg.SUBTYPE == formObj.fSubType )
					
					break
				end
			end
			
			for formSettings in pkg.USERDATA.Forms
				
				if ( formSettings.Name == formName )
					
					formValues = formSettings.Data.DataAssoc.Values[1]
					resForm = formObj.GetTemplateFieldInfo( prgCtx, formSettings.TemplateID )
					if ( resForm.OK )
						
						schema = resForm.Schema
					else
						
						return Assoc{ "ok":FALSE, "errMsg":resForm.errMsg }
					end
					
					break
				end
			end
			
			Integer		setID, formFieldSetID, wfStepNameSetID, formTemplateSetID, editFieldsSetID, reqFieldsSetID
			String		wfStepNameSetName = 'StepName',
						formFieldSetName = 'FieldsName',
						editFieldsSetName = 'FieldsNameRead',
						reqFieldsSetName = 'FieldsNameReq',
						templateSetName = 'TemplateName'
			List		formFieldsNames, editFieldsNames, reqFieldsNames
			Dynamic		schemaChildren, formValue
			
			setID = schema.Children[1].ID
			
			for schemaChildren in schema.Children[1].Children
				
				if schemaChildren.Name == wfStepNameSetName
					
					wfStepNameSetID = schemaChildren.ID
				end
				
				if schemaChildren.Name == formFieldSetName
					
					formFieldSetID = schemaChildren.ID
				end
				
				if schemaChildren.Name == editFieldsSetName
					
					editFieldsSetID = schemaChildren.ID
				end
				
				if schemaChildren.Name == reqFieldsSetName
					
					reqFieldsSetID = schemaChildren.ID
				end
				
				if schemaChildren.Name == templateSetName
					
					formTemplateSetID = schemaChildren.ID
				end
			end
			
			WAPIMAP		map = wSession.AllocMap()
			
			for taskData in result.MapRecord.TASKS
				
				success = wSession.CheckRetVal( WAPI.LoadMapByID( map, taskData.WORKINFO.SUBWORK_MAPID ) )
				if ( success )
					
					for formValue in formValues.( setID ).Values
						
						if ( taskData.Title == Str.Replace( formValue.( wfStepNameSetID ).Values[1], replaceName, initName ) && templateName == formValue.( formTemplateSetID ).Values[1] )
							
							stepID = taskData.TaskID
							formFieldsNames = Str.Elements( formValue.( formFieldSetID ).Values[1], ';' )
							editFieldsNames  = Str.Elements( formValue.( editFieldsSetID ).Values[1], ';' )
							reqFieldsNames  = Str.Elements( formValue.( reqFieldsSetID ).Values[1], ';' )
							task = WAPI.AllocNthMapTask( map, stepID )
							success = wSession.CheckRetVal( task )
							
							if ( success )
								
								taskForm = task.pFORM
								List	forms
								Dynamic form
								Dynamic field
								List	newForm = {}
								
								forms = taskForm.AttributeForm
								
								for form in forms
									
									Assoc	newField
									
									if ( ._InList( form.label._en_US, formFieldsNames ) )
										
										newField = Assoc.Copy(form)
									end
									
									for field in newField.fields
										if ( !( ._InList( field.label._en_US, formFieldsNames ) ) )
											newField.fields = List.SetRemove(newField.fields,field)
										else
											if ( ._InList( field.label._en_US, editFieldsNames ) )
												field.readonly = FALSE
											end
											
											if ( ._InList( field.label._en_US, reqFieldsNames ) )
												field.required = TRUE
											end
										end
									end
									
									newForm = List.SetAdd(newForm,newField)
								end
								
								task.pFORM.AttributeForm = newForm
								
								WAPI.FreeMapTask( task )
							end
						end
					end
					
					success = wSession.CheckRetVal( WAPI.ReplaceMap( map ) )
				end
			end
			
			WAPI.FreeMap( map )
			
			retVal.OK = TRUE
			retval.errMsg = ''
			
			return retVal
		end
	endscript
	
	function Boolean _InList(String valueName, List valuesList)
		
		Dynamic value
		
		For value in valuesList
			If (value == valueName)
				return True
			end
		end
		
		return False
	end
end
