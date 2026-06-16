package KPOWFEXTENTION::OverrideObjects

public object WFPkg inherits KPOWFEXTENTION::OverrideObjects::Patch

	private object WFPkg = WEBWORK::WFPkg
	private object WFMainWFPkg = WFMAIN::WAPIPkg
	
	function Assoc StartWorkflow( \
		Object		prgCtx, \
		Record		mapInfo, \
		Integer		mapID )
		
		Assoc		retVal, workData
		Dynamic		status
		List		data
		RecArray	pkgCopy
		
		retVal.OK = True
		
		// If data was to be added at the start step, then check that
		// all required data was added
		
		if ( mapInfo.Tasks[ 1 ].UserData.Display )
			pkgCopy = $LLIAPI.RecArrayPkg.CopyRec( mapInfo.WORK_PACKAGES )
			
			// Strip away data not available to the start step
			
			$WebWork.WFPkg.GetStartTaskData( prgCtx, mapInfo.Tasks[ 1 ], pkgCopy, mapID )
			
			data = $WFMain.WAPIPkg.CheckWrkPkgTaskDone( prgCtx, pkgCopy )
			
			if ( !data[ 1 ] )
				retVal.OK = False
				retVal.ErrMsg = data[ 2 ]
			end
		end
		
		if ( retVal.OK )
			// make sure title is set to something
			
			if ( !IsDefined( mapInfo.mapInfo.TITLE ) )
				mapInfo.mapInfo.TITLE = [Web_Misc.UntitledWorkflow]
			end
			
			// start the workflow
			
			status = $WFMain.WAPIPkg.StartWF( \
										prgCtx, \
										mapInfo, \
										mapInfo.mapInfo.TITLE, \
										undefined )
			
			if ( Type( mapInfo.MAPINFO ) == RecArray.RecArrayType )
				mapInfo.MAPINFO = mapInfo.MAPINFO[ 1 ]
			end
			
			if ( status.OK )
				workData.WorkID = status.WorkID
				workData.SubWorkID = status.WorkID
				
				retVal.CustomMsg = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, mapInfo.MAPINFO.EXATTS.CustomMsg, workData )
				retVal.WorkID = status.WorkID
				// OVERRIDE <<
				integer OrignObjID = -1, OrignMapObjID = -1, workID = -1, userID
				if(isFeature( mapInfo.mapInfo.customData.wfinitiation, 'docId' ) )
					OrignObjID = mapInfo.mapInfo.customData.wfinitiation.docId
				end
				OrignMapObjID = mapID
				workID = status.WorkID
				userID = prgCtx.fUserID
				string sqlStr = "insert into [KPO_InitiateWF_Data]( [NodeID], [UserID], [OriginalMapID], [WorkID], [InitiatedDate] ) values( %1, %2, %3, %4, '%5' )"
				sqlStr = str.format( sqlStr, OrignObjID, userID, OrignMapObjID, workID, Date.DateToString(Date.Now(), '%Y-%m-%d %H:%M:%S' ) )
				$SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
				// OVERRIDE >>
			else
				retVal = status
			end
		end
		
		return( retVal )
	end
	
	public function New()
		
		Dynamic _new = OS.NewTemp( this )
		.WrapScript( .WFPkg, 'StartWorkflow', .StartWorkflow )
		return _new
	end
end
