package KPOWFEXTENTION::WFCustomScriptPkg

public object CustomStartWF inherits WFMAIN::WFCustomScriptPkg

	
	override function Assoc StartWF( \
		Object		prgCtx, \
		Record		mapInfo, \
		String		name, \
		List		additions )
		
		Assoc		retVal
		Boolean		needCheckAttachments = False
		Boolean		found = False
		Dynamic		eachPkg, elmCB
		
				
		retVal.Name = name
		retVal.Additions = additions
		retVal.OK = True
		
		if IsDefined(mapInfo) && IsDefined(mapInfo.MAPINFO) && IsDefined( mapInfo.MAPINFO.INITIATECB ) && IsDefined( mapInfo.WORK_PACKAGES )
			if Length( mapInfo.MAPINFO.INITIATECB ) > 0
				for elmCB in mapInfo.MAPINFO.INITIATECB
					if elmCB[2] == 'InternalProcessing_CheckFilledAttachmentPkg'
						needCheckAttachments = TRUE
						break
					end
				end
			end
		end
		
		if ( needCheckAttachments )
			
			Object	pkgObj = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
			
			for eachPkg in mapInfo.WORK_PACKAGES
				if ( eachPkg.Type == pkgObj.fType ) && ( eachPkg.SubType == pkgObj.fSubType )
				
					found = TRUE
					break
				end
			end
			
			if ( found ) && IsDefined( eachPkg.USERDATA ) && ( Type(eachPkg.USERDATA) == IntegerType )
			
				DAPINODE attachNode = DAPI.GetNodeByID( prgCtx.Dsession().fSession, DAPI.BY_DATAID, eachPkg.USERDATA )
				if IsNotError( attachNode )
					
					Integer numSubNodes = DAPI.NumSubNodes( attachNode )
					if ( numSubNodes == 0 )
					
						retVal.OK			= FALSE
						retVal.errMsg		= [KPOWFEXTENTION.DataAttachmentIsEmpty]	
					end
				end
			end
		end
		
		return( retVal )
	end
end
