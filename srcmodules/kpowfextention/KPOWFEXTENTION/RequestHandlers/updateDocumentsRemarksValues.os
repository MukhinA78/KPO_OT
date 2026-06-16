package KPOWFEXTENTION::RequestHandlers

public object updateDocumentsRemarksValues inherits KPOWFEXTENTION::RequestHandlers::RequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { \
		{ 'workID', IntegerType, 'workID', FALSE }, \
		{ 'taskID', IntegerType, 'taskID', FALSE }, \
		{ 'value', StringType, 'JSON value', FALSE } \
	}
	
	override script Execute
		function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			Object		prgCtx	= .PrgSession()
			Integer 	workID, taskID, userID = prgCtx.fUSession.fUserId
			Dynamic		value = undefined
			
			workID = request.workID
			taskID = request.taskID
			value = Web.FromJSON( request.value )
			
			String outStr, headerString = "Pragma: no-cache" + Web.CRLF + \
										"Cache-Control: no-cache" + Web.CRLF + \
										"Content-Type: application/json; charset=utf-8" + ( Web.CRLF + Web.CRLF )
			
			Assoc exec,retValue = Assoc.CreateAssoc()
			retValue.OK = TRUE
			retValue.warning = FALSE
			List failedToUpdateFilesList = {}
		
			if IsUnDefined( workID ) 
				retValue.OK = FALSE
				retValue.errMsg = [KPOWFEXTENTION.MSG_NoWorkId]
			end
			
			if IsUnDefined( taskID ) 
				retValue.OK = FALSE
				retValue.errMsg = [KPOWFEXTENTION.MSG_NoTaskID]
			end
			
			if( retValue.OK && (IsUnDefined( value ) || Length( value ) == 0 ))	
				retValue.warning = TRUE				
				retValue.warnMsg = [KPOWFEXTENTION.MSG_NoChanges]
			end		
					
			if( retValue.OK && !retValue.warning )
				Dynamic item
				for item in value	
					String fileName, comment
					fileName = item.fileName
					comment = item.comment
					if IsDefined( fileName ) && IsDefined( comment )
						exec = updateCommentValue( prgCtx, userID, workID, taskID, fileName, comment ) 
						if !exec.OK
							if isDefined(exec.failedFileName)
								failedToUpdateFilesList = List.SetAdd( failedToUpdateFilesList, exec.failedFileName )
							else
								retValue.OK = FALSE
								retValue.errMsg = exec.errMsg
							end	
						end
					end
				end
			end
			
			if Length(failedToUpdateFilesList) > 0
				retValue.warning = TRUE
				Integer listLength = Length(failedToUpdateFilesList)
				if  listLength== 1
					retValue.warnMsg = [KPOWFEXTENTION.MSG_UnableFor]+Str.String(failedToUpdateFilesList[1])
				else
				
					String fName, warnMsg = [KPOWFEXTENTION.MSG_UnableFor]
					Integer i = 0
					for fName in failedToUpdateFilesList
						i = i+1
						warnMsg += fName
						if i<listLength
							warnMsg += ", "
						end
						
					end
					retValue.warnMsg = warnMsg
				end
			end
			
			if retValue.OK
				updateUserIDForNotUpdatedComments( prgCtx, userID, workID, taskID )
			end
				
			outStr = Web.ToJSON( retValue );
			
			Web.Write( ctxOut, headerString + outStr + ( Web.CRLF + Web.CRLF ) )
			
			if ( Type( ctxOut ) == Socket.SocketType )
					
				Socket.Close( ctxOut )
				.fSocketClosed = TRUE
			end
			
			
			return Undefined
		end
		
		function updateCommentValue(Object	prgCtx, Integer userID, Integer workID, Integer taskID, String fileName, String comment) 
			Object dbConnect = prgCtx.fDbConnect
			CAPICONNECT LLConnect = dbConnect.fConnection
			Assoc exec = Assoc.CreateAssoc()
			Date commentDate = Date.Now()
			Dynamic dbResults 				 
			String sqlStr = "UPDATE PMEDocs_pakage_comments_files " + \
						 "SET comment = N'"+comment+"', " + \
						 "commentDate = :A1 ,"+\
						 "userId = "+Str.String(userID) + " " + \
						 "WHERE fileName = N'"+fileName + "' " + \
						 "AND titleId = (SELECT ID from PMEDocs_pakage_comments_title where workId = "+Str.String(workID)+") "+\
						 "AND taskId = "+Str.String( taskID )
				
				if ( dbConnect.StartTrans() )
					dbResults = CAPI.Exec( LLConnect, sqlStr, commentDate)
					dbConnect.EndTrans( IsNotError( dbResults ) )
				end
				
				if( IsNotError( dbResults ) )
					if (dbResults == 0)
						exec.OK = FALSE
						exec.failedFileName = fileName
					else
						exec.OK = true
					end
				else
					exec.OK = false
					exec.errMsg = dbResults
				end
			return exec
		end
		
		function updateUserIDForNotUpdatedComments(Object prgCtx, Integer userID, Integer workID, Integer taskID) 
			Object dbConnect = prgCtx.fDbConnect
			CAPICONNECT LLConnect = dbConnect.fConnection
			Assoc exec = Assoc.CreateAssoc()
			
			Dynamic dbResults
			String sqlStr = "UPDATE PMEDocs_pakage_comments_files " + \
						 "SET userId = "+Str.String( userID ) + " " + \
						 "WHERE titleId = (SELECT ID from PMEDocs_pakage_comments_title where workId = "+Str.String( workID ) + ") " + \
						 "AND taskId = "+Str.String(taskID)
				
				if ( dbConnect.StartTrans() )
					dbResults = CAPI.Exec( LLConnect, sqlStr)
					dbConnect.EndTrans( IsNotError( dbResults ) )
				end
				
				if( IsNotError( dbResults ) )
					if (dbResults == 0)
						exec.OK = false
					else
						exec.OK = true
					end
				else
					exec.OK = FALSE
					exec.errMsg = dbResults
				end
			return exec
		end
	endscript
end
