package SAPDMWFEXTENSION

public object WFSapdmView inherits WFMAIN::WFObjectTypes::WFDataTypes

	override	String	fDataName = [SAPDMWFEXT_LABEL.SapdmViewDataName]
	override	Integer	fSubType = 1
	override	String	fTagName = 'SapdmView'
	override	Integer	fType = 1015


	// Create a new instance of the data type.
	
	override function Assoc CreateNewInstance( \
		Object		prgCtx, \
		Dynamic		map = Undefined, \
		Dynamic		info = Undefined )
	
		Assoc		retVal
		
		
		retVal.OK = True
		retVal.Data = {}
		
		return( retVal )
	end

	// Add the data type to the workflow.
	
	override function Assoc CreateWorkData( \
		Object		prgCtx, \
		WAPIWORK	work, \
		List		wfInfo, \
		Record		data )
		
		Assoc		retVal
		
		Object		session = prgCtx.WSession()
		
		
		retVal.OK = True
		
		if ( session.StartTrans() )
			retVal =  $WFMain.WAPIPkg.AddWorkDataPackage( \
														work, \
														.fType, \
														.fSubType, \
														wfInfo[ 2 ], \
														data.Description )
			
			if ( !session.EndTrans( retVal.OK ) )
				retVal.OK = False
				retVal.ErrMsg = [WFMain_ErrMsg.ErrorEndingTransaction]
			end
		else
			retVal.OK = False
			retVal.ErrMsg = [WFMain_ErrMsg.ErrorStartingTransaction]
		end
		
		return( retVal )
	end

	// Return any data that should be displayed at the start step.
	
	override function Dynamic LoadStartTaskWorkData( \
		Object		prgCtx, \
		Record		taskInfo, \
		Dynamic		data, \
		Integer		holderID )
		
		Dynamic		retVal = Undefined
		
		
		return( retVal )
	end

	// Sync any references to the data type data that
	// might be stored with a step in the workflow when the data changes.
	
	override function Boolean SyncTasksPkgData( \
		Object		prgCtx, \
		RecArray	tasks, \
		Record		data, \
		Boolean		update = False )
		
		Boolean		success = True
		Record      task
		Object		const = $WFMain.WFConst
		
		if (update == FALSE)
			for task in tasks
				if ( RecArray.IsColumn( task, 'FORM' ) )
					if ($Sapdmwfextension.SapdmViewUtils.NeedRefreshTitle(task.FORM))
						if ( IsDefined( task.READYCB ) )
							task.READYCB = { @task.READYCB, { const.kCBRunEventScript,  'SapdmRefreshTitle' } }
						else
							task.READYCB = { { const.kCBRunEventScript,  'SapdmRefreshTitle' } }
						end					
					end			
					if ($Sapdmwfextension.SapdmViewUtils.UseCalendar(task.FORM))
						if ( IsDefined( task.READYCB ) )
							task.READYCB = { @task.READYCB, { const.kCBRunEventScript,  'SapdmCalculateDueDate' } }
						else
							task.READYCB = { { const.kCBRunEventScript,  'SapdmCalculateDueDate' } }
						end					
					end
					if ($Sapdmwfextension.SapdmViewUtils.UseResultStorage(task.FORM))
						if ( IsDefined( task.READYCB ) )
							task.READYCB = { @task.READYCB, { const.kCBRunEventScript,  'SapdmAddTaskToStorage' } }
						else
							task.READYCB = { { const.kCBRunEventScript,  'SapdmAddTaskToStorage' } }
						end				
						if ( IsDefined( task.DONECB ) )
							task.DONECB = { @task.DONECB, { const.kCBRunEventScript,  'SapdmSaveTaskResultToStorage' } }
						else
							task.DONECB = { { const.kCBRunEventScript,  'SapdmSaveTaskResultToStorage' } }
						end					
					end				
				end
			end
		end
		
		return( success )
	end
	
	

end
