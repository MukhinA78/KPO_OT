package KPOWFEXTENTION::WFPackage

public object LinksPaint inherits WEBWFP::WFPackage

	override	Integer	fSubType = 1
	override	Integer	fType = 20
	string		fError

	
	override function Assoc GetMapData( \
			Object		prgCtx, \
			Dynamic		context, \
			Dynamic		data )
		
			Dynamic		retVal
		
			data = .GetDataTypeObj().ReadyForModification( prgCtx, data )
			
			if ( IsDefined( data ) && Length( data ) )
			
				retVal = Assoc.CreateAssoc()
				retVal.HTMLFile = 't_wflinks.html'
				retVal.ModuleName = 'pmedocswfextention'
				
				retVal.Data = Assoc.CreateAssoc()		
				retVal.Data.taskInfo = context
				retVal.Data.work = data
				
			end
			
			return( retVal )
		end

	
	override function Assoc GetMapPkgEditData( \
			Object		prgCtx, \
			Dynamic		context, \
			Dynamic		data, \
			Record		request, \
			Boolean		activePane = False )
			
			/*
			Assoc		retVal
			Assoc		status
			Dynamic		links
			
			Integer		index = 0
		
			retVal.HTMLFile 	=	'wflinkslist.html' //'t_wflinks_map.html'
			retVal.ModuleName 	=	'pmedocswfextention'
		
			retVal.Data = Assoc.CreateAssoc()
			
			links = .GetDataTypeObj().ReadyForModification( prgCtx, data )
		
			retVal.Data = Assoc.CreateAssoc()
			retVal.Data.Links = links
			*/
			
			return( Undefined )
			
		end

	
	override function Assoc GetTabInfo( \
			Object		prgCtx, \
			Record		request, \
			Dynamic		data, \
			Integer		paneIndex, \
			String		thisURL = Undefined )
			
			Assoc		retVal
			String		myURL = IsDefined( thisURL ) ? thisURL : $WebDSP.HTMLPkg.ArgsToURL( request )
				
			retVal.Label = .GetDataTypeObj().fDataName
			retVal.URL = $WebWork.WFPkg.SetPaneIndexArg( myURL, paneIndex )
			retVal.HelpKey = .GetDataTypeObj().OSName
			retVal.Active = FALSE
			retVal.HeaderLabel = Str.Format( [WebWFP_HTMLLabel.Workflow1], retVal.Label )
			
			return( retVal )
		end

	
	override function Assoc PutMapData( \
			Object		prgCtx, \
			Dynamic		context, \
			Dynamic		data, \
			Record		r )
		
			Assoc		retVal
			Boolean		LinkActive = FALSE, LinkLockBtn = FALSE, LinkHideBtn = FALSE
			String		LinkName = '', LinkURL = ''
			
			data = .GetDataTypeObj().ReadyForModification( prgCtx, data )
			
			if ( isFeature( r, 'LinkActive' ) && ( r.LinkActive == 'on' ) )
				LinkActive = TRUE
			end
			
			if ( isFeature( r, 'LinkLockBtn' ) && ( r.LinkLockBtn == 'on' ) )
				LinkLockBtn = TRUE
			end
			
			if ( isFeature( r, 'LinkHideBtn' ) && ( r.LinkHideBtn == 'on' ) )
				LinkHideBtn = TRUE
			end
			
			if IsFeature( r, 'LinkName' )
				LinkName = r.LinkName
			end
			
			if IsFeature( r, 'LinkURL' )
				LinkURL = r.LinkURL
			end
			
			Assoc linkData = Assoc.CreateAssoc()
				
			linkData.LinkActive		= LinkActive
			linkData.LinkName		= LinkName
			linkData.LinkURL		= LinkURL
			linkData.LinkLockBtn	= LinkLockBtn
			linkData.LinkHideBtn	= LinkHideBtn
				
			context.CUSTOMDATA.WFLINKS = linkData
				
			context.USERDATA = Assoc.CreateAssoc()
				
			context.USERDATA.WFLINKS = linkData
				
			retVal.OK = TRUE
			
			return retVal
			
		end

	
	override function Assoc PutPackageData( Object prgCtx, Assoc mapData, Record r )
		
			Assoc		retVal
			//Dynamic		data
			Record		d
			
			
			retVal.OK = True
			
			//for d in mapData.MapInfo.Work_Packages
			//	if ( { d.Type, d.SubType } == { .fType, .fSubType } )
			//		data = d.UserData
			//	end
			//end
			
			Assoc pkgData, newWFLinks
			
			newWFLinks.LinkActive	= FALSE
			newWFLinks.LinkName		= ''
			newWFLinks.LinkURL		= ''
			newWFLinks.LinkLockBtn	= FALSE
			newWFLinks.LinkInviseBtn= FALSE
			
			if IsFeature( r, 'LinkActive' ) && ( r.LinkActive == 'on' )
				newWFLinks.LinkActive	= TRUE
			end
			
			if IsFeature( r, 'LinkName' )
				newWFLinks.LinkName	= r.LinkName
			end
			
			if IsFeature( r, 'LinkURL' )
				newWFLinks.LinkURL	= r.LinkURL
			end
			
			if IsFeature( r, 'LinkLockBtn' ) && ( r.LinkLockBtn == 'on' )
				newWFLinks.LinkLockBtn	= TRUE
			end
			
			if IsFeature( r, 'LinkInviseBtn' ) && ( r.LinkInviseBtn == 'on' )
				newWFLinks.LinkInviseBtn	= TRUE
			end
			
			pkgData.WFLinks = newWFLinks
			
			for d in mapData.MapInfo.Work_Packages
				if ( { d.Type, d.SubType } == { .fType, .fSubType } )
					d.UserData =  pkgData 
				end
			end
			
			if ( !$WebWFP.WFPkg.SaveMap( prgCtx, mapData.MapInfo, mapData.MapHolder ) )
				.fError = Str.Format( [WebWFP_ErrMsg.CouldNotSaveMap1], prgCtx.WSession().fErrorMsg )
			end
			
			return( retVal )
			
		end

end
