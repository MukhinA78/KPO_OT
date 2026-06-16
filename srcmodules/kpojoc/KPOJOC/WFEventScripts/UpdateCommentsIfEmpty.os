package KPOJOC::WFEventScripts

public object UpdateCommentsIfEmpty inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_UpdateCommentsIfEmpty = 'KPO: Update step comment if it empty'
	override	Boolean	fEnabled = true
	
	public Script KPO_UpdateCommentsIfEmpty
		function assoc KPO_UpdateCommentsIfEmpty( \ 
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			recarray	array = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			string		commentTxt, dispositionTxt
			
			recarray 	disposition = $WFMain.WAPIPkg.GetDispositionData( \
													prgCtx, \
													subWorkID, \
													taskID )
			if( length( disposition ) > 0 )
				dispositionTxt = disposition[1].Value
			end
			Object		wapiCtx = prgCtx.WSession()
			dynamic taskInfo = wapiCtx.LoadTaskStatus( \
					WorkID, \
					SubWorkID, \
					taskID \
				)
			
			//string deleteFromQueue = "delete from [KPONotificationsQueue] where [WorkID]=%1 and [SubWorkID]=%2 and [TaskID]=%3"
			//deleteFromQueue = str.format( deleteFromQueue, WorkID, SubWorkID, taskID )
			//$SSCOMMON.Utils.execSQL( prgCtx, this, deleteFromQueue, false )
			
			RecArray packages = $WFMain.WAPIPkg.GetWorkPackages( prgCtx, work, taskInfo[1] )
			if !isError( array ) && isDefined( array ) && Length( array ) > 0
				dynamic r
				for r in array
					Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
					if ( IsDefined( dataType ) )
						if( dataType.OSName == 'WFComments' )
							
							recarray allComments = r.USERDATA
							dynamic c
							for c in allComments 
								if( c.TASKID == taskID )
									commentTxt = c.COMMENTS
									break
								end
							end
						end
					end
				end
			end
			
			if( dispositionTxt != "" && commentTxt == "" )
			
				$WFMain.WAPIPkg._SaveComment( prgCtx, taskInfo[1], packages, work, str.format( "Appointment of '%1' accepted", dispositionTxt ) )
			end
			return assoc{"ok":true}
		end
	endscript
end
