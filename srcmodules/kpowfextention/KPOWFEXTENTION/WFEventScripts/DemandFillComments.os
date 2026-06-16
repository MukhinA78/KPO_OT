package KPOWFEXTENTION::WFEventScripts

public object DemandFillComments inherits KPOWFEXTENTION::WFEventScripts::EventScripts
	public		String	fKPO_DemandFillComments = 'KPO: Demanding of filling comments + Add params'
	override	Boolean	fEnabled = true
	public 		String fAdditionalParams
	
	public Script KPO_DemandFillComments
		function assoc KPO_DemandFillComments( \ 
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
			
			List dispositionList = {}
			If Type(Str.StringToValue(.fAdditionalParams)) == ListType
				dispositionList = Str.StringToValue(.fAdditionalParams)
			else
				return assoc{"ok":false, "errMsg" : "EventScript KPO: Demanding of filling comments: Can't set disposition list"}
			end
			
			if( dispositionTxt in dispositionList && commentTxt == "" )
			
				return assoc{"ok":false, "errMsg" : "Before proceed please enter the coments."}
			end
			return assoc{"ok":true}
		end
	endscript
end
