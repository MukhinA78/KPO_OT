package KPOPOSTPREAWARD::WFEventScripts

public object TaskAutomaicallyDoneByAcceptIfReturnToExpeditor inherits KPOPOSTPREAWARD::WFEventScripts::EventScript
	public		String	fKPO_TaskAutomaicallyDoneByAcceptIfReturnToExpeditor = 'KPO : MIVQ Automatically accept done if return to Expeditor.'
	override	Boolean	fEnabled = true
	public		String	xAction = "Accept"
	public		string	fError
	public		string	fErrorDetail
	
	
	public script KPO_TaskAutomaicallyDoneByAcceptIfReturnToExpeditor
	
		function assoc KPO_TaskAutomaicallyDoneByAcceptIfReturnToExpeditorExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			Object		wapiCtx = prgCtx.WSession()
			
			dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
			if( !isDefined( cs ) )
				return assoc{ "ok" : false, "errMsg" : "Module KPOPostPreAward is't configured." }
			end
			
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
										WorkID, \
										SubWorkID, \
										TaskID )
			
			assoc attrVals, data
			data.Id = workID
			list attrDefs
			dynamic previewPerformer, attrPack = undefined
			recarray	workPackages = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			if !isError( workPackages ) && isDefined( workPackages ) && Length( workPackages ) > 0
				dynamic pack
				for pack in workPackages
					//Object dataType = $WFMain.WFPackageSubsystem.GetItem( { pack.TYPE, pack.SUBTYPE } )
					if( pack.Type == 1 and pack.SubType == 3 ) //attributes
						data.content = pack.USERDATA.Content
						attrDefs = data.content.RootSet.Children
						attrVals = data.content.RootSet.ValueTemplate.Values[ 1 ]
						attrPack = pack
						break
					end
				end
			end
			
			if( isDefined( attrPack) && length( attrDefs ) > 0 )
				
				string	routingAttributeName = Str.Trim( cs.ExpeditorAttributeName )
						routingAttributeName = Str.ReplaceAll( routingAttributeName, ' ', '_' )
				dynamic r
				for r in attrDefs
					if( r.Name == routingAttributeName )
						previewPerformer = attrVals.( r.ID ).Value
					end
				end
			end
			
			if( !previewPerformer )
				return assoc{"ok":true, "errMsg":""}
			end
			
			RecArray performer = UAPI.getByID( prgCtx.uSession().fSession, previewPerformer )
			if( length( performer ) == 0 )
				
				return assoc{"ok":false, "errMsg": "Error. Error getting group Preview step performer." }
			end
			string performerUserName = performer[1].name
			
			object uPerformerPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( performerUserName )
				
			if( !uPerformerPrgCtx.ok ) 
				return assoc{"ok":false, "errMsg": str.format( "Error. Can't get program context (%1)", uPerformerPrgCtx.errMsg ) }
			end
			
			CheckError( prgCtx, $WFMain.WAPIPkg.AcceptTask( uPerformerPrgCtx.pSession, taskInfo[1] ) )
			if( .fError )
				return assoc{"ok":false, "errMsg": .fError }
			end
			return assoc{"ok":true, "errMsg":""}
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
