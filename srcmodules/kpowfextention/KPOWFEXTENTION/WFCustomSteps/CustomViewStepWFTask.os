package KPOWFEXTENTION::WFCustomSteps

public Object CustomViewStepWFTask inherits WEBWORK::WFTask::UserGroup
	
	override	Integer	fSubType = 50001
	override	Integer	fType = 50001
	override	Boolean	fPaletteTask = true
	override	String	fSmallGif = 'wfstep16.png'
	
	override Script GetPainterInfo
		
		function Assoc GetPainterInfo(\
			Object		prgCtx,\
			Record		task		= Undefined )
			
			Assoc info, linkData, retVal
			
			String gif = .fTaskGif
			String name = .GetTaskName()
			
			if ( IsDefined( task ) )
				
				info = .GetDisplayInfo( prgCtx, task )
				name = info.Title
				gif = info.Gif
			end
			
			retVal.ID = Str.String( .fType ) + '_' + Str.String( .fSubType )
			retVal.Name = name								// Name for the task in the painter
			retVal.Gif = gif								// The gif of the icon to be displayed in the painter
			retVal.SmallGif = .fSmallGif					// The small gif of the icon to be display in the designer
			retVal.PaletteTask = .fpaletteTask				// Should this task be added to the task palette
			retVal.Duplicatable = .fDuplicatable			// Can this task be duplicated
			retVal.RHandler = 'wfp.TaskEdit'				// The name of the edit request handler for this task type
			retVal.RHandlerWorkView = 'work.TaskDetail'		// The name of the work view request handler.
			retVal.RHandlerChoose = 'wfp.TaskUserSet'		// The name of the "choose user" request handler for this task type
			retVal.Background = .fTaskColor					// The background color for the task in the scan window
			retVal.Module = GetModuleName()
			
			linkData = .GetTaskTypeObj().GetLinkInfo()
			
			retVal.MaxLinkTypes = linkData.MaxLinkTypes		// The maximum number of link types that can come from this task type
			retVal.LinkTypesTo = linkData.LinkTypesTo		// The type of links that can go to this task	
			retVal.LinkTypesFrom = linkData.LinkTypesFrom	// The type of links that can come from this task
			
			return( retVal )
		end
		
		function String GetModuleName()
			
			Dynamic modName
			Object  module = $Kernel.ModuleSubsystem.GetRefItem( this )
			
			if ( OS.IsObject( module ) )
				
				modName = module.ModuleName()
			end
			
			return( modName )
		end
	endscript
end
