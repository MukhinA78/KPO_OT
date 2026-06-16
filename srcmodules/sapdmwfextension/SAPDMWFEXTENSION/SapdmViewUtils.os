package SAPDMWFEXTENSION

public object SapdmViewUtils inherits SAPDMWFEXTENSION::SapdmwfextensionRoot

	public function void GetData(Assoc data, Dynamic form)
		
		if ( IsDefined( form ) && IsDefined(form) )
			data.StepType = form.SAPDMVIEW_STEPTYPE
			data.AdditionalParams = form.SAPDMVIEW_ADDPARAMS
			data.UseCalendar = form.SAPDMVIEW_USE_CALENDAR
			data.UseResultStorage = form.SAPDMVIEW_USE_RESULT_STORAGE
			data.ObjectId = form.SAPDMVIEW_OBJECT_ID		
			data.StorageGroupId = form.SAPDMVIEW_STORAGE_GROUP_ID
			data.RefreshTitle = form.SAPDMVIEW_REFRESH_TITLE
			data.TaskTitle = form.SAPDMVIEW_TASK_TITLE
			data.Duration = form.SAPDMVIEW_DURATION	
			data.UseStepDoneCustom = form.SAPDMVIEW_USE_STEP_DONE_CUSTOM	
			data.DueDateUtc = form.SAPDMVIEW_DUE_DATE_UTC
			data.ShowTaskForm = form.SAPDMVIEW_SHOW_TASK_FORM
		else
			data.StepType = ''
			data.AdditionalParams = ''
			data.UseCalendar = FALSE
			data.UseResultStorage = FALSE
			data.ObjectId = ''
			data.StorageGroupId = ''
			data.RefreshTitle = FALSE
			data.TaskTitle = ''
			data.Duration = ''
			data.UseStepDoneCustom = FALSE
			data.DueDateUtc = ''
			data.ShowTaskForm = TRUE
		end	
		
	end
	
	
	

	public function String GetDueDateUtc(Assoc form)
		if (IsDefined(form) && IsDefined(form) )
			if(IsDefined(form.SAPDMVIEW_DUE_DATE_UTC))
				return $LLIAPI.FormatPkg.ValToString(form.SAPDMVIEW_DUE_DATE_UTC)
			end
		end
		
		return ''
	end

	public function String GetDuration(Assoc form)
		if (IsDefined(form) && IsDefined(form) )
			if(IsDefined(form.SAPDMVIEW_DURATION))
				return $LLIAPI.FormatPkg.ValToString(form.SAPDMVIEW_DURATION)
			end
		end
		
		return ''
	end

	public function String GetObjectId(Assoc form)
		if (IsDefined(form) && IsDefined(form) )
			if(IsDefined(form.SAPDMVIEW_OBJECT_ID))
				return $LLIAPI.FormatPkg.ValToString(form.SAPDMVIEW_OBJECT_ID)
			end
		end
		
		return ''
	end

	public function String GetStepType(Assoc form)
		if (IsDefined(form) && IsDefined(form) )
			if(IsDefined(form.SAPDMVIEW_STEPTYPE))
				return $LLIAPI.FormatPkg.ValToString(form.SAPDMVIEW_STEPTYPE)
			end
		end
		
		return ''
	end

	public function String GetStorageGroupId(Assoc form)
		if (IsDefined(form) && IsDefined(form) )
			if(IsDefined(form.SAPDMVIEW_STORAGE_GROUP_ID))
				return $LLIAPI.FormatPkg.ValToString(form.SAPDMVIEW_STORAGE_GROUP_ID)
			end
		end
		
		return ''
	end

	public function String GetTaskTitle(Assoc form)
		if (IsDefined(form) && IsDefined(form) )
			if(IsDefined(form.SAPDMVIEW_TASK_TITLE))
				return $LLIAPI.FormatPkg.ValToString(form.SAPDMVIEW_TASK_TITLE)
			end
		end
		
		return ''
	end

	public function boolean NeedRefreshTitle(Assoc form)
		if (IsDefined(form) && IsDefined(form) )
			if(IsDefined(form.SAPDMVIEW_REFRESH_TITLE))
				return form.SAPDMVIEW_REFRESH_TITLE
			end
		end
		
		return FALSE
	end

	public function void PutData(Record r, Assoc form)
	
		if ( IsFeature( r, 'StepType' ) )
			form.SAPDMVIEW_STEPTYPE = $LLIAPI.FormatPkg.ValToString( r.StepType )
		else
			form.SAPDMVIEW_STEPTYPE = ''
		end
		
		if ( IsFeature( r, 'AdditionalParams' ) )
			form.SAPDMVIEW_ADDPARAMS = $LLIAPI.FormatPkg.ValToString( r.AdditionalParams )
		else
			form.SAPDMVIEW_ADDPARAMS = ''	
		end	
		
		if ( IsFeature( r, 'UseCalendar' ) )
			form.SAPDMVIEW_USE_CALENDAR = TRUE
		else
			form.SAPDMVIEW_USE_CALENDAR = FALSE
		end
		
		if ( IsFeature( r, 'Duration' ) )
			form.SAPDMVIEW_DURATION = $LLIAPI.FormatPkg.ValToString( r.Duration )
		else
			form.SAPDMVIEW_DURATION = ''
		end			
		
		if ( IsFeature( r, 'UseResultStorage' ) )
			form.SAPDMVIEW_USE_RESULT_STORAGE = TRUE
		else
			form.SAPDMVIEW_USE_RESULT_STORAGE = FALSE
		end
		
		if ( IsFeature( r, 'ObjectId' ) )
			form.SAPDMVIEW_OBJECT_ID = $LLIAPI.FormatPkg.ValToString( r.ObjectId )
		else
			form.SAPDMVIEW_OBJECT_ID = ''
		end
		
		if ( IsFeature( r, 'StorageGroupId' ) )
			form.SAPDMVIEW_STORAGE_GROUP_ID = $LLIAPI.FormatPkg.ValToString( r.StorageGroupId )
		else
			form.SAPDMVIEW_STORAGE_GROUP_ID = ''
		end	
		
		if ( IsFeature( r, 'RefreshTitle' ) )
			form.SAPDMVIEW_REFRESH_TITLE = TRUE
		else
			form.SAPDMVIEW_REFRESH_TITLE = FALSE
		end
		
		if ( IsFeature( r, 'TaskTitle' ) )
			form.SAPDMVIEW_TASK_TITLE = $LLIAPI.FormatPkg.ValToString( r.TaskTitle )
		else
			form.SAPDMVIEW_TASK_TITLE = ''
		end	
		
		if ( IsFeature( r, 'UseStepDoneCustom' ) )
			form.SAPDMVIEW_USE_STEP_DONE_CUSTOM = TRUE
		else
			form.SAPDMVIEW_USE_STEP_DONE_CUSTOM = FALSE
		end	
		
		if ( IsFeature( r, 'DueDateUtc' ) )
			form.SAPDMVIEW_DUE_DATE_UTC = $LLIAPI.FormatPkg.ValToString( r.DueDateUtc )
		else
			form.SAPDMVIEW_DUE_DATE_UTC = ''
		end
		
		if ( IsFeature( r, 'ShowTaskForm' ) )
			form.SAPDMVIEW_SHOW_TASK_FORM = TRUE
		else
			form.SAPDMVIEW_SHOW_TASK_FORM = FALSE
		end	
	
	end

	public function boolean ShowTaskForm(Assoc form)
		if (IsDefined(form) && IsDefined(form) )
			if(IsDefined(form.SAPDMVIEW_SHOW_TASK_FORM))
				return form.SAPDMVIEW_SHOW_TASK_FORM
			end
		end
		
		return TRUE
	end

	public function boolean UseCalendar(Assoc form)
		if (IsDefined(form) && IsDefined(form) )
			if(IsDefined(form.SAPDMVIEW_USE_CALENDAR))
				return form.SAPDMVIEW_USE_CALENDAR
			end
		end
		
		return FALSE
	end
	

	public function boolean UseResultStorage(Assoc form)
		if (IsDefined(form) && IsDefined(form) )
			if(IsDefined(form.SAPDMVIEW_USE_RESULT_STORAGE))
				return form.SAPDMVIEW_USE_RESULT_STORAGE
			end
		end
		
		return FALSE
	end

end
