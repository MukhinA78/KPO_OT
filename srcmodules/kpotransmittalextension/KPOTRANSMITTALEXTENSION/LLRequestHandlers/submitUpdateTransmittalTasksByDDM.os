package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public Object submitUpdateTransmittalTasksByDDM inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

	override	Boolean	fEnabled = TRUE

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtxUser = request.prgCtx
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object		dbConnect = prgCtx.fDBConnect
		DAPINODE	transmittal, transmittalListNode
		Assoc		rtnVal, sessionSMTP, placeholderData, rights
		String		textResult, subject, sender
		Dynamic		infoRecipients, transHeaderData, status, transListData, transData, transList, \
					nodeRights, updateTasks, rec, changesData, role
		Integer		userID, transmittalID, j
		RecArray	userInfo
		UAPISESSION uSession = prgCtx.Usession().fSession
		CAPICONNECT	capiConn = prgCtx.fDBConnect.fConnection
		Assoc		config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )
		Object		lltasklist	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeTaskList ), \
					lltranstask = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittalTask ), 
					lltransmittal
		List		emails_List, transRightsAdd, tasklistRightsAdd, transRightsDel, tasklistRightsDel
		
		textResult = Str.Format( "Transmittal update start %1", Date.DateToString( Date.Now(), "%d-%m-%Y %H:%M:%S" ) ) + Str.CRLF
		
		rtnVal.errMsg = ''
		rtnVal.ok = true
		
		if ( IsFeature( request, 'transmittalID' ) && isDefined( request.transmittalID ) )
			transmittalID = Str.StringToValue(request.transmittalID)
		end
		
		if (isFeature( request, 'updateTasks' ) && isDefined( request.updateTasks ) )
			updateTasks = Web.FromJSON(request.updateTasks)
		end

		if (isFeature( request, 'changesData' ) && isDefined( request.changesData ) )
			changesData = Web.FromJSON(request.changesData)
		end
		
		if ( Length( changesData ) == 0 )
			textResult += "There are no changes in DDM." + Str.CRLF
			textResult += Str.Format( "Transmittal update end %1", Date.DateToString( Date.Now(), "%d-%m-%Y %H:%M:%S" ) ) + Str.CRLF
			rtnVal.textResult = textResult
			rtnVal.ok = false
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( rtnVal ) )
		end
		
		//start Transaction
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		//Update compounds permissions
		status = $KPOTransmittalExtension.TransUpdateUtils.UpdateCompoundsPermissions(prgCtx, changesData, updateTasks)
		
		if !(status.ok)
			textResult += "Cannot update documents permissions." + Str.CRLF
			textResult += Str.Format( "Transmittal update end %1", Date.DateToString( Date.Now(), "%d-%m-%Y %H:%M:%S" ) ) + Str.CRLF
			rtnVal.textResult = textResult
			rtnVal.ok = false
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( rtnVal ) )
		end
		
		//Apply tasks changes
		for rec in updateTasks
			for role in Assoc.Keys( rec.Roles )
				status.ok = true
				//rec.(role).Event <> 'no' or not empty
				switch rec.Roles.(role).Event
					
					case 'remove'
						status = $KPOTransmittalExtension.TransUpdateUtils.RemoveTask( prgCtxUser, role, rec.DisciplineID, rec.users, rec.Roles.(role), transmittalID)
					end
					case 'edit'
						status = $KPOTransmittalExtension.TransUpdateUtils.UpdateTask( prgCtxUser, role, rec.DisciplineID, rec.users, rec.Roles.(role), transmittalID)
					end
					case 'new'
						status = $KPOTransmittalExtension.TransUpdateUtils.additionalCheckTask(prgCtxUser, role, rec.DisciplineID, transmittalID )
						if Length(status) > 0
							rec.Roles.(role).TaskID = status[1].TaskID
							status = $KPOTransmittalExtension.TransUpdateUtils.UpdateTask( prgCtxUser, role, rec.DisciplineID, rec.users, rec.Roles.(role), transmittalID)
						else
							status = $KPOTransmittalExtension.TransUpdateUtils.AddTask( prgCtxUser, role, rec.DisciplineID, rec.users, rec.Roles.(role), transmittalID)
						end					
					end

				end
					
				if !(status.ok)
					textResult += "Error of tasks updating." + Str.CRLF
					textResult += Str.Format( "Transmittal update end %1", Date.DateToString( Date.Now(), "%d-%m-%Y %H:%M:%S" ) ) + Str.CRLF
					rtnVal.textResult = textResult
					rtnVal.ok = false
					rtnVal.errMsg = status.errMsg
					CAPI.EndTransaction( con, CAPI.rollback )
					return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( rtnVal ) )
				end
				
				if (rec.Roles.(role).Event == 'add' && !(role == 'I'))
					transRightsAdd =  { @transRightsAdd, status.transRights }
					tasklistRightsAdd = { @tasklistRightsAdd, status.tasklistRights}
				end
				
				if (rec.Roles.(role).Event == 'remove' && !(role == 'I'))
					transRightsDel =  { @transRightsDel, status.transRights }
					tasklistRightsDel = { @tasklistRightsDel, status.tasklistRights}
				end
			end	
		end
		
		//update permissions for transmittal and tasklist
		
		//end Transaction
		CAPI.EndTransaction( con, CAPI.COMMIT )
		
		//////////////////////////////////
		
		textResult += "Update successful!" + Str.CRLF
		textResult += Str.Format( "Transmittal update end %1", Date.DateToString( Date.Now(), "%d-%m-%Y %H:%M:%S" ) ) + Str.CRLF
		rtnVal.textResult = textResult
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( rtnVal ) )

	end

end
