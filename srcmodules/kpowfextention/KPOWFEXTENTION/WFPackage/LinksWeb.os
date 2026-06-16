package KPOWFEXTENTION::WFPackage

public object LinksWeb inherits WEBWORK::WFPackage

	override	String	fGif = '16link.png'
	override	Integer	fSubType = 1
	override	Integer	fType = 20


	
	override function Assoc GetData( \
			Object		prgCtx, \
			Dynamic		context, \
			Record		pkgRec, \
			Record		request, \
			Boolean		forStatus = False, \		// Are we going to display status data?
			Boolean		activePane = False )
		
			Assoc	 	retVal
			
			Dynamic		stepLinkData, permFlagsData
			
			retVal = Undefined
			
			if ( Type( context ) != RecArray.RecordType )
				context = context.WorkRec
			end
			
			if { context.TYPE, context.SUBTYPE } == { 1, 100 }
				return retVal
			end
			
			if IsDefined( context.MapTask_CustomData ) && Type( context.MapTask_CustomData ) == Assoc.AssocType
				
				if IsFeature( context.MapTask_CustomData, 'WFLINKS' )
				
					stepLinkData = context.MapTask_CustomData.WFLINKS
					
					if IsFeature( stepLinkData, 'LinkActive') && ( stepLinkData.LinkActive )
					
						retVal = Assoc.CreateAssoc()
							
						retVal.HTMLFile= 'formwork.html'
						retVal.ModuleName = 'formwf'
			
						retVal.Data = Assoc.CreateAssoc()
							
					end
				end
			end			 			
			 			
			if IsDefined( context.SubWorkTask_UserData ) && Type( context.SubWorkTask_UserData ) == Assoc.AssocType
				
				if IsFeature( context, 'SubWorkTask_Title' ) && ( Str.Locate(context.SubWorkTask_Title, "Р СѓС‡РЅР°СЏ РїСЂРѕРІРµСЂРєР° / Manual check" ) > 0 ) 
				
					WAPISESSION		wSession = prgCtx.WSession().fSession
					WAPIWORK work = WAPI.AllocWork( wSession )
					WAPI.AccessWork( work, context.SubWorkTask_WorkID, context.SubWorkTask_SubWorkID )
						
					Assoc tmpVal = $KPOWFEXTENTION.WFUtils.GetAttrValuesByName_InSession( prgCtx, work,  context.SubWorkTask_WorkID, context.SubWorkTask_SubWorkID, {'ConIn_PreviousStepResult'})
			
					if ( tmpVal.OK ) && IsFeature( tmpVal.Data, 'ConIn_PreviousStepResult' ) && IsDefined( tmpVal.Data.ConIn_PreviousStepResult ) \
						&& ( tmpVal.Data.ConIn_PreviousStepResult <> '' ) && (tmpVal.Data.ConIn_PreviousStepResult <> [KPOWFEXTENTION.Notification4]) \
						&& ( tmpVal.Data.ConIn_PreviousStepResult <> [KPOWFEXTENTION.Notification4Ad] )
												 				
						if IsFeature( context.SubWorkTask_UserData, 'PERMFLAGS' ) 
					
							permFlagsData = context.SubWorkTask_UserData.PERMFLAGS
						
							if IsFeature( permFlagsData, 'Dispositions' )
						
								Assoc addDispositionInfo 
								Dynamic item												
								
								if IsFeature( permFlagsData, 'Dispositions' ) 
								
									for item in permFlagsData.Dispositions
									
										if Str.Locate( item, 'Accept' ) > 0 
									
											addDispositionInfo.(item) = True
										else	
									
											addDispositionInfo.(item) = False
										end
									end
									
									permFlagsData.addDispositionInfo  = addDispositionInfo
									context.SubWorkTask_UserData.PERMFLAGS = 	permFlagsData		
								end															
							end													
						end										
					end
				end	
			end
			
			return( retVal )
			
		end

	
	override function Assoc GetOverviewInfo( \
			Object		prgCtx, \
			Record		taskInfo, \
			Record		request, \
			Dynamic		data, \
			String		baseURL, \
			Integer		paneIndex )
			
			Assoc		retVal
			String		url
		
			//Boolean		editable	= ( Str.UPPER( request.Func ) == 'WORK.TASKDETAIL' ) ? False : True
			//Boolean		startStep	= ( {taskInfo.TYPE, taskInfo.SUBTYPE} == {1, 100} )
			String		groupStep	= '0'
			String		key			= Str.Format( '%1_%2_Instructions', .fType, .fSubType )
			//String		myURL		= $WebDsp.HTMLPkg.ArgsToURL( request )
			
			WAPISESSION		wSession = prgCtx.WSession().fSession
			
			WAPIWORK	work
			Assoc		workData
			Dynamic		stepLinkData
			Integer		workID		= taskInfo.SubWorkTask_WorkID
			Integer		subWorkID	= taskInfo.SubWorkTask_SubWorkID
			
			retVal.Module		= .GetModuleName()
			retVal.Label		= .GetDataTypeObj().fDataName
			retVal.Gif			= .fGif
			retVal.AltTag		= retVal.Label
			retVal.Type			= .fType
			retVal.SubType		= .fSubType
			
			if !( $WFMain.WAPIPkg.CheckTaskAssignedToUser( prgCtx, taskInfo ) )	
				groupStep = '1'
			end
				
			if ( IsFeature( taskInfo, 'MapTask_Form' ) && IsDefined( taskInfo.MapTask_Form ) )
				retVal.Instructions = taskInfo.MapTask_Form.( key )
			elseif ( IsFeature( taskInfo, 'Form' ) && IsDefined( taskInfo.Form ) )
				retVal.Instructions = taskInfo.Form.( key )
			end
		
			if IsDefined( taskInfo.MapTask_CustomData ) && Type( taskInfo.MapTask_CustomData ) == Assoc.AssocType 
				
				if IsFeature( taskInfo.MapTask_CustomData, 'WFLINKS' )
				
					stepLinkData = taskInfo.MapTask_CustomData.WFLINKS
					
					if IsFeature( stepLinkData, 'LinkActive') && ( stepLinkData.LinkActive ) 
					
						retVal.Label = stepLinkData.LinkName	
						retVal.AltTag = retVal.Label
							
						url = stepLinkData.LinkURL
							
						work = WAPI.AllocWork( wSession )
						WAPI.AccessWork( work, workID, subworkID )
							
						workData = Assoc.CreateAssoc()
			
						workData.WorkPackage = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
						workData.WorkID = workID
						workData.SubWorkID = workID
						
						url = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, url, workData )
						
						
						if (Str.LocateI(url, '<GroupStep />') > 0 )	
							url = Str.ReplaceAll( url, '<GroupStep />', groupStep )
						end
						
						if (Str.LocateI(url,'<TaskID />') > 0 )
							url = Str.ReplaceAll( url, '<TaskID />', Str.String(taskInfo.SubWorkTask_TaskID) )
						end
						            	
						url = Str.Format( '%1'+url+'&nexturl=%2', request.SCRIPT_NAME, Web.Escape( 'test' ) )				
						
						if (Str.LocateI(url, 'cs.exe') > 0 )
							url = Str.Replace( url, 'cs.exe', 'llisapi.dll' )
						end
							
						WAPI.FreeWork( work )
							
						retVal.URL = url
						
					end
				end
			end
			
			return( retVal )
			
		end

	
	override function Assoc GetSubmapData( \
			Object		prgCtx, \
			Dynamic		context, \
			Dynamic		data, \
			Boolean		loadData = True )
		
		
			// When implementing a new dataType, this function should
			// either return Undefined (there is no information of this
			// type relevant to the task) or an Assoc. The fields
			// in this assoc must contain whatever information the html
			// file that is named by retVal.HTMLFile needs.
			//
			// These are the returned assoc fields.
			// 	retVal.Data = what ever data your html form needs.
			//	retVal.HTMLFile = the name of the html file.
			// It returns 'Undefined' if you don't want it to display anything.
			
			
			return( Undefined )
		end

	
	override function Assoc GetTabInfo( \
			Object		prgCtx, \
			Record		request, \
			Dynamic		data, \
			Integer		paneIndex )
			
			Assoc		retVal
			String		myURL = $WebDSP.HTMLPkg.ArgsToURL( request )
			
			
			retVal.Module = .GetModuleName()
			retVal.Label = .GetDataTypeObj().fDataName
			retVal.Gif = .fGif
			retVal.AltTag = retVal.Label
			retVal.URL = $WebWork.WFPkg.SetPaneIndexArg( myURL, paneIndex )
			retVal.HelpKey = .GetDataTypeObj().OSName
			retVal.Active = FALSE
			
			
			return( retVal )
		end

	
	override function Assoc PutSubmapData( \
			Object		prgCtx, \
			Dynamic		context, \
			Dynamic		data, \
			Record		r )
		
			Assoc		retVal
		
			//
			// This function is the companion to GetSubMapData().
			// 
			
			
			retVal.OK = TRUE
			
			return retVal
		end

	
	override function Assoc SaveData( Object prgCtx, Record Context, Dynamic Data)
		
			//
			// SaveData() is the companion function for GetData().
			//
			// From the web side, we need a way for each object to `get their
			// own data' and `save their own data'. These two functions fulfill
			// that need.
			//
			// Revision History:
			//	WJM	7/21/96	Initial Version
			//
			
			Assoc temp
			
			
			temp.OK = true
			temp.data = data
			
			return temp
			
		end

end
