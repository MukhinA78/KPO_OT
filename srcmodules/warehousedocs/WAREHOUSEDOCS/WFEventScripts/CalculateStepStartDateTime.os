package WAREHOUSEDOCS::WFEventScripts

public Object CalculateStepStartDateTime inherits WAREHOUSEDOCS::WFEventScripts::EventScripts
	
	public		String	fKPO_CalculateStepStartDateTime = 'KPO : WAREHOUSE : MRR : Calculate step starting (Obsolete)'
	override	Boolean	fEnabled = true
	
	public Script KPO_CalculateStepStartDateTime
		
		function assoc KPO_CalculateStepStartDateTime( \ 
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object		wapiCtx = prgCtx.WSession()
			
			// get task info
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								workID, \
								subWorkID, \
								taskID )
			
			Boolean		success
			WAPIMAPTASK	task
			Object		session = prgCtx.WSession()
			WAPIMAP		map = session.AllocMap()
			Date		startDate
			Integer		nextTime, minutes
			
			success = session.CheckRetVal( WAPI.LoadMapByID( map, currentTaskInfo[1].SubWork_MapID ) )
			
			if ( success )
				task = WAPI.AllocNthMapTask( map, currentTaskInfo[1].SubWorkTask_TaskID )
				
				success = session.CheckRetVal( task )
				
				if ( success )
					
					minutes = Math.Trunc( ( Date.Minute(Date.Now()) + 10 ) / 5 ) * 5 + 5 //difference from 10 to 15 minutes
					nextTime = ( minutes >= 60 ) ? (minutes - 60) : minutes
					startDate = Date.NextCronTime( Date.Now(), Str.Format("%1 * * * *", Str.ValueToString(nextTime) ) )
					task.pSTARTDATE = startDate
					
					/*$WAREHOUSEDOCS.Utils.emailLog( Str.Format( '%1', Date.DateToString(Date.Now(), "%d.%m.%Y %H:%M:%S ") ) )
					$WAREHOUSEDOCS.Utils.emailLog( Str.Format( '%1', Date.DateToString(startDate, "%d.%m.%Y %H:%M:%S ") ) )*/
					
					WAPI.FreeMapTask( task )
					
					success = session.CheckRetVal( WAPI.ReplaceMap( map ) )
				end
			end
			
			WAPI.FreeMap( map )
			
			return assoc{"ok":success}
			
		end
		
	endscript

end
