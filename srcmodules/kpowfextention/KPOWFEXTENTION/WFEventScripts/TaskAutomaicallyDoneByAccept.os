package KPOWFEXTENTION::WFEventScripts

public object TaskAutomaicallyDoneByAccept inherits KPOWFEXTENTION::WFEventScripts::EventScripts
	public		String	fKPO_TaskAutomaicallyDoneByAccept = 'KPO: The task will be automatically completed by the leader of the group of performers'
	override	Boolean	fEnabled = true
	public		String	xAction = "Accept"
	public		string	fError
	public		string	fErrorDetail
	
	function test()
		
		object prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		object uLeadPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "MukhiAl" )
		Object		uapiCtx = uLeadPrgCtx.pSession.USession()
		
		integer proxyID
		string proxyUName
		dynamic proxys = UAPI.ListUserProxysByID( uapiCtx.fSession, uLeadPrgCtx.pSession.fUserID )
		if( isNotError( proxys ) && Length( proxys ) > 0 )
			proxyID = proxys[1].ProxyID 
			RecArray prU = UAPI.getByID( prgCtx.uSession().fSession, proxyID )
			proxyUName = prU[1].Name
		end 
		echo( proxyUName )
	end
	
	public script KPO_TaskAutomaicallyDoneByAccept
	
		function assoc KPO_TaskAutomaicallyDoneByAccept( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			Object		wapiCtx = prgCtx.WSession()
			
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
										WorkID, \
										SubWorkID, \
										TaskID )
			integer performersGrID = taskInfo[1].SubWorkTask_PerformerID
			RecArray gr = UAPI.getByID( prgCtx.uSession().fSession, performersGrID )
			string stepUserName
			if( length( gr ) == 0 )
				
				return assoc{"ok":false, "errMsg": "Error. Performers group is empty." }
			end
			if( gr[1].Type != 1 ) //is user, just skip
				stepUserName = gr[1].name
				return assoc{"ok":true, "errMsg": "" }
			else
				if( !isFeature( gr[1], 'LeaderID' ) || !isDefined( gr[1].leaderID ) ) 
					
					return assoc{"ok":false, "errMsg": "Error. No leader assigned to the performer group." }
				end
				RecArray leader = UAPI.getByID( prgCtx.uSession().fSession, gr[1].leaderID )
				if( length( leader ) == 0 )
				
					return assoc{"ok":false, "errMsg": "Error. Error getting group leader." }
				end
				stepUserName = leader[1].name
			end
			
			object uLeadPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( stepUserName )
				
			if( !uLeadPrgCtx.ok ) 
				return assoc{"ok":false, "errMsg": str.format( "Error. Can't get program context (%1)", uLeadPrgCtx.errMsg ) }
			end
			Object uapiCtx = uLeadPrgCtx.pSession.USession()
			
			//integer proxyID
			string proxyUName = stepUserName
			assoc proxyData = getProxyID( prgCtx, uapiCtx, uLeadPrgCtx.pSession.fUserID, taskInfo[1] )
			if( isDefined( proxyData.proxyID ) )
				//proxyID = proxyData.proxyID
				
				proxyUName = proxyData.proxyName
				uLeadPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( proxyUName )
			end 
			
			if( uLeadPrgCtx.ok )
				prgCtx = uLeadPrgCtx.pSession
			else
				return assoc{"ok":false, "errMsg": str.format( "Error. Can't get program context (%1)", uLeadPrgCtx.errMsg ) }
			end
			
			CheckError( prgCtx, $WFMain.WAPIPkg.AcceptTask( prgCtx, taskInfo[1] ) )
			if( .fError )
				return assoc{"ok":false, "errMsg": .fError }
			end
			return assoc{"ok":true, "errMsg":""}
		end
		
		function assoc getProxyID( object prgCtx, Object uapiCtx, integer userID, Dynamic	data )
			
			dynamic proxys = UAPI.ListUserProxysByID( uapiCtx.fSession, userID )
			integer proxyID
			string proxyUName
			RecArray prU
			if( isNotError( proxys ) && Length( proxys ) > 0 )
				proxyID = proxys[1].ProxyID
				prU = UAPI.getByID( prgCtx.uSession().fSession, proxyID )
				proxyUName = prU[1].Name
			end
			
			string sqlStr = "select wm.Map_MapObjID from WSubWork sw " + 
							"inner join WMap wm on wm.Map_MapID = sw.SubWork_MapID " +
							"where sw.SubWork_WorkID = %1"
			sqlStr = str.format( sqlStr, data.SubWork_WorkID )
			assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
			if( !res.ok || length( res.data ) <= 0 )
				return assoc{"proxyID":( proxyID ) ? proxyID : undefined, "proxyName" : proxyUName}
			end
			integer mapID = res.data[1].Map_MapObjID
			sqlStr = "select [ProxyUserID] from [KPO_JOC_Users_Proxy] where [WFMapID]=%1 and [userID] = %2"
			sqlStr = str.format( sqlStr, mapID, userID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
			if( length( res.data ) > 0 && isDefined( res.data[1].ProxyUserID ) )
				
				prU = UAPI.getByID( prgCtx.uSession().fSession, res.data[1].ProxyUserID )
				proxyUName = prU[1].Name
				return assoc{"proxyID":( res.data[1].ProxyUserID ) ? res.data[1].ProxyUserID : undefined, "proxyName" : proxyUName}
			end
			return assoc{"proxyID":( proxyID ) ? proxyID : undefined, "proxyName" : proxyUName}
		end
		function Boolean CheckError( \
			Object  prgCtx, \
			Dynamic	data, \					//	Data to validate.
			String	errMsg = Undefined )	//	End-user error message.
			
			Assoc	result
			
			Object	dbConnect = prgCtx.fDBConnect
			Boolean	ok = TRUE
			
			//	Check data for an error.
			result = dbConnect.CheckError( data )
			//	Is data an Error?
			if ( !result.ok )
				
				ok = FALSE
				SetError( errMsg, \
						  data, \
						  result.errorList )
				
			//	Is data an error Assoc?
			elseif ( Type( data ) == Assoc.AssocType && \
					 data.ok == FALSE && \
					 ( Assoc.IsKey( data, "errMsg" ) || \
					   Assoc.IsKey( data, "apiError" ) ) )
				
				ok = FALSE
				
				//	Check error.
				result = dbConnect.CheckError( data.apiError )
				
				errMsg = ( IsDefined( errMsg ) ) ? errMsg : data.errMsg
				
				//	Is apiError an Error?
				if ( !result.ok )
					
					SetError( errMsg, data.apiError, result.errorList )
				else
					.fError = errMsg
				end
			end
			
			return ok
		end
		
		function void SetError( \
			String	errMsg, \
			Dynamic	apiError, \
			List	errorList )
			
			//	Set .fError.
			.fError = ( Type( errMsg ) == StringType ) ? errMsg : Str.String( apiError )
			
			//	Do we have an error list?
			if ( Length( errorList ) > 0 )
				
				String	detail
				Assoc	element
				Integer	i
				//	Set .fErrorDetail.
				detail = [WebLL_ErrMsg.ErrorStack] + Str.LF
				
				for ( i = 1; i <= Length( errorList ); i += 1 )
					
					element = errorList[i]
					detail += Str.Format( "----> %1)  %2:%3:%4%5", \
										  i, \
										  Str.ValueToString( element.error ), \
										  element.errMsg, \
										  element.detail, \
										  Str.LF )
				end
				
				.fErrorDetail = detail
				
			end
		end
	endscript
end
