package SAPDMWFEXTENSION

public object SapdmViewWork inherits WEBWORK::WFPackage

	override	String	fGif = '16form.gif'
	override	Integer	fSubType = 1
	override	Integer	fType = 1015

	private function boolean doGetData(dynamic Data, dynamic context)
		return	IsDefined(Data) &&
				IsFeature(context, 'MapTask_Form') &&
				IsDefined(context.MapTask_Form) &&
				$Sapdmwfextension.SapdmViewUtils.ShowTaskForm(context.MapTask_Form)
	end

	override function Assoc GetData( \
		Object		prgCtx, \
		Dynamic		context, \
		Record		pkgRec, \
		Record		request, \
		Boolean		forStatus = False, \		// Are we going to display status data?
		Boolean		activePane = False )
		Dynamic		retVal
		Dynamic		data = pkgRec.USERDATA
		
		String		key = Str.Format( '%1_%2_Instructions', .fType, .fSubType )
	
		if .doGetData(Data, context)
			retVal = Assoc.CreateAssoc()
			retVal.Data = data
			retVal.TaskInfo = context
		
			if (IsFeature ( request, "OneView" ) )
				retVal.HTMLFile = 'view_wwsapdmview.html'			
			elseif ( forStatus )
				retVal.HTMLFile = 'wwstatussapdmview.html'
			else
				retVal.HTMLFile = 'wwsapdmview.html'
			end

			retVal.ModuleName = 'sapdmwfextension'
			retVal.ForStatus = forStatus
			retVal.Description = pkgRec.Description
	
			if ( IsFeature( context, 'MapTask_Form' ) && IsDefined( context.MapTask_Form ) )
				retVal.Instructions = context.MapTask_Form.( key )
			elseif ( IsFeature( context, 'Form' ) && IsDefined( context.Form ) )
				retVal.Instructions = context.Form.( key )
			end
		end
		
		return( retVal )
	end

	// This function should return the assoc values needed
	// by tabber.html.  The assoc should contain the following:
	//		Label - String to be displayed in the tab
	//		Active - Boolean = FALSE
	//		URL - A url to go to when the tab is selected
	//		HelpKey - A String to be appended to the HelpKey.
	
	override function Assoc GetOverviewInfo( \
		Object		prgCtx, \
		Record		taskInfo, \
		Record		request, \
		Dynamic		data, \
		String		baseURL, \
		Integer		paneIndex )
		
		Assoc		retVal
		Assoc		taskData	
		String		key = Str.Format( '%1_%2_Instructions', .fType, .fSubType )
	
		retVal.Module = .GetModuleName()
		retVal.Label = .GetDataTypeObj().fDataName
		retVal.Gif = .fGif
		retVal.AltTag = retVal.Label
		retVal.Type = .fType
		retVal.SubType = .fSubType
	
		if ( IsFeature( taskInfo, 'MapTask_Form' ) && IsDefined( taskInfo.MapTask_Form ) )
			retVal.Instructions = taskInfo.MapTask_Form.( key )
		elseif ( IsFeature( taskInfo, 'Form' ) && IsDefined( taskInfo.Form ) )
			retVal.Instructions = taskInfo.Form.( key )
		end
		Boolean yes = true, no = false
		Boolean	editable = ( Str.UPPER( request.Func ) == 'WORK.TASKDETAIL' ) ? no : yes
		
		if ( editable && ( Str.Upper( request.Func ) == 'WORK.STATUSTASKS' ) )
			editable = False
			
			// Check manager permissions
			taskData = $WFMain.WAPIPkg.GetMapStatusInfo( prgCtx, request.WorkID, request.SubWorkID )
	
			if ( taskData.OK )
				editable = ( ( taskData.WorkRec.Permissions & $WFPChangeWork ) == $WFPChangeWork )
			end
		end	
		
		String templateUrl = $Kernel.SystemPreferences.GetPref('sapdmwfextension', 'TaskViewUrl', "%1GuiService/Task/View?WorkID=%2&SubWorkID=%3&TaskID=%4&editable=%5")
	
		String taskId = '-1'
		if ( IsFeature( request, 'TaskID' ) )
			taskId = $LLIAPI.FormatPkg.ValToString( request.TaskID )
		end
		
		String url = Str.Format(templateUrl, \
								$Sapdmutils.ParamUtils.GetSetting('GuiServerUrl'), \
								request.WorkID, \
								request.SubWorkID, \
								taskId, \
								editable )
		
		retVal.URL = url	
		
		return( retVal )
	end
	
	

end
