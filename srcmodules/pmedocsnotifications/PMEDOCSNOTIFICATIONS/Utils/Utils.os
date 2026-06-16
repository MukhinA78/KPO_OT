package PMEDOCSNOTIFICATIONS::Utils

public object Utils inherits PMEDOCSNOTIFICATIONS::PmedocsnotificationsRoot

	//Purpose: <The function write row to error log table>
	//Parameters:   <prgCtx> - program context
	//				<objID>  - Document	ID
	//Return: <Result recording>
	//Remark: <>
	public function Boolean checkSendLogDataByID( Object prgCtx, Integer objID, Integer userID, Date rDate = Date.Now() )
		Assoc		ret;
		String		sqlStr = "select * from [PMEDOCSNotificationsSendLog] where [ObjID] = " + Str.String( objID ) + " and [userID] = " + Str.String( userID ) + " and [RemaindDate] = '" + Date.DateToString( rDate, "%Y-%m-%d" )+ "'"
		ret	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( ret.ok && Length( ret.data ) > 0 )
			return true
		else
			return false
		end
	end
	//Purpose: <The function write row to error log table>
	//Parameters:   <prgCtx> - program context
	//				<objID>  - Document	ID
	//				<objName>  - Document	Name
	//				<SendDate>  - Send date
	//Return: <Result recording>
	//Remark: <>
	public function Dynamic putRecordSendLogData( Object prgCtx, Integer objID, Integer userID, Date revisionDate = date.now(), String objName = "--" )
		Assoc		ret;
		objName		= Str.ReplaceAll( objName, "'", "''");
		String		sqlStr = "insert into PMEDOCSNotificationsSendLog( [ObjID], [userID], [RemaindDate], [ObjName], [SendDate] ) values ( :A1, :A2, :A3, N'"
		sqlStr += ( objName )?objName:"" 
		sqlStr += "', :A4 )";
		ret	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true, { objID, userID, revisionDate, Date.Now() } )
		return ret;
	end
	//Purpose: <The function write row to error log table>
	//Parameters:   <prgCtx> - program context
	//				<message> - Error message
	//Return: <Result recording>
	//Remark: <>
	public function Dynamic putRecordToErrorLogData( Object prgCtx, String message )
		Assoc		ret;
		message		= Str.ReplaceAll( message, "'", "''");
		String		sqlStr = "insert into PMEDOCSNotificationsErrorLog( Message, ErrorDate ) values ( N'"
		sqlStr += ( message )?message:"" 
		sqlStr += "', :A1 )";
		ret	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true, {Date.Now() } )
		return ret;
	end	
	//Purpose: <The function representing the errorlogging information in a page form>
	//Parameters:   <prgCtx> - program context
	//				<startRow> - The first row in view
	//				<endRow> - The lat row in view
	//				<msgFilter> - The data of message filter
	//				<dateFrom> - Date from
	//				<dateTo> - Date to
	//Return: <Information about errorlogging objects in the current page>
	//Remark: <>
	public function Dynamic getErrorLogData( Object prgCtx, Integer startRow, Integer endRow, String msgFilter, String dateFrom, String dateTo )
		String		msgFilterSql = " and upper( l.[Message] ) like upper(N'%" + msgFilter + "%') "
		String		dateFilterSql = " and l.[ErrorDate] >= '" + dateFrom + "' and l.[ErrorDate] <='" + dateTo + "' "
		String		sqlStr =	"with AllRecords as " 
					sqlStr +=	"( "
					sqlStr +=	"select row_number() over(order by ID asc) as RowNumber, [ID] "
	  				sqlStr +=	",l.[Message] "
      				sqlStr +=	",[ErrorDate] "
  					sqlStr +=	"from [PMEDOCSNotificationsErrorLog] as l "
  					sqlStr +=	"where (1 = 1) ";
					
					if( msgFilter )
						sqlStr += msgFilterSql
					end
					if( dateFrom && dateTo )
						sqlStr += dateFilterSql
					end
					sqlStr +=	") ";
					sqlStr +=	"select * from AllRecords ";
					sqlStr +=	"where RowNumber BETWEEN " + Str.String( startRow ) + " AND " + Str.String( endRow ) + " ";
					
					sqlStr +=	"order by [ID] asc ";
		String		sqlCount = "select count(*) as totalCount from [PMEDOCSNotificationsErrorLog] as l ";
					sqlCount += "where ( 1 = 1 ) "
					if( msgFilter )
						sqlCount += msgFilterSql
					end
					if( dateFrom && dateTo )
						sqlCount += dateFilterSql
					end
		Assoc		recordsData	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false ), \
					totalCountData	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlCount, false );
		return Assoc{ 
			"recordsData": recordsData,
			"totalCountData": totalCountData
		};
	end
	// Function: GetRecipientList
	// Purpose:  Recursive getting list of recipient users mail addresses.
	// Parameters:  <prgCtx> - current program session; 
	//				<UserID> - user or group ID.	
	// Return: List <recList> - List of recipient users mail addresses.
	// Remark: 
	//		
	public function GetRecipientList( Object prgCtx, Integer userID )
		
		List recList = {}
		UAPISession usession = prgCtx.USession().fSession
		RecArray userInfo = UAPI.GetUserByID( usession, userID )
		if IsError( userInfo )
			
			Dynamic user, result = UAPI.ChildrenListByID( usession, userID )
			if ( IsNotError(result) )
				for user in result	
					if ( user.Type == UAPI.USER && IsDefined( user.MailAddress ) )
						recList = List.SetAdd( recList, user.MailAddress )
					else
						recList =  List.SetUnion( recList, $PMEDOCSNOTIFICATIONS.Utils.GetRecipientList( prgCtx, user.ID ))
					end
				end
			else
				$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, Str.Format( "Error during getting children list by user ID %1 ", userID ) );
			end
		elseif ( Length( userInfo ) > 0 )
			recList = { userInfo[1].MailAddress }
		else
			$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, Str.Format( "Error during getting user info for user ID %1 ", userID ) );
		end							
		return recList
			
	end
	// Function: MonitoringTask
	// Purpose:  Start monitoring document notification agent.
	// Parameters:  <request> - record incoming parameters; 
	//				<loginInfo> - current user login info.	
	// Return: 
	// Remark: 
	public function MonitoringTask( Record request = Undefined, Dynamic loginInfo = undefined )
		Assoc		settings
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()	
		Dynamic		sData
		sData = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PMEDOCSNOTIFICATIONSAGENT', 'ExtendetAgentsData');
		if( sData ) 
			settings = sData;
			$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, "Info. Agent started. Begin." )					
			$PMEDOCSNOTIFICATIONS.Utils.SendNotificationsNew( settings, loginInfo, request )			
			$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, "Info. Agent started. End." )
		else
			$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, "Error. Agent not started. Configure error." )	
		end
	end
	public function String test( Date initDate = Date.StringToDate("2016-12-29", "%Y-%m-%d") )
		String stmt
		if( initDate )
				String 	sD = Date.DateToString( initDate, "%Y-%m-%d %H:%M" )
				stmt = "declare @dt datetime = DATEADD( month, 2,  CONVERT( DATETIME, '" + sD + "' ) ) ; "
			else		
				stmt = "declare @dt datetime = DATEADD( month, 2, GetDate() ) ; "
			end	
		return stmt
	end
	// Function: SendNotification
	// Purpose:  Send notification for one document.
	// Parameters:  <prgCtx> - current program session; 
	//				<dSession> - current dapi session;	
	//				<recInfo> - incoming parameter record;
	//				<settings> - agent monitoring settings;
	//				<request> - incoming record paramters;
	//				<connection> - capi database connection.
	// Return: Assoc with fields: 
	//				<ok> - FALSE if an error occurred; TRUE otherwise; 
	//				<errMsg> - Error message if an error occurred.
	// Remark: 
	public function SendNotificationsNew(  Assoc settings, Dynamic loginInfo = Undefined, Record	request = Undefined, Date initDate = Undefined, String urlPrefix = undefined, Boolean forced = false )
		Object	prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Integer count = 0, countErr = 0
		if( IsDefined( loginInfo ) && IsFeature( loginInfo,'ID' ) && IsDefined( loginInfo.ID ) )
			if( IsFeature( prgCtx, 'fWSession' ) && IsDefined( prgCtx.fWSession ) && IsFeature( prgCtx.fWSession,'fUserId' ) )
				prgCtx.fWSession.fUserId = loginInfo.ID
				prgCtx.fWSession.fUserName = loginInfo.User
			end
			
			//
			if( IsFeature( prgCtx, 'fUSession' ) && IsDefined( prgCtx.fUSession ) && IsFeature( prgCtx.fUSession,'fUserId' ) )
				prgCtx.fUSession.fUserId = loginInfo.ID
				prgCtx.fUSession.fUserName = loginInfo.User
			end
			//
			if( IsFeature( prgCtx, 'fDSession' ) && IsDefined( prgCtx.fDSession ) && IsFeature( prgCtx.fDSession,'fUserId' ) )
				prgCtx.fDSession.fUserId = loginInfo.ID
				prgCtx.fDSession.fUserName = loginInfo.User
			end
		end	
			
		//$SSCOMMON.Utils.execSQL( prgCtx, this, " delete from [PMEDOCSNotificationsSendLog]" )
		if !IsError( prgCtx ) && IsDefined( prgCtx )
			Object				dbConnect	=	prgCtx.fDbConnect
			CAPICONNECT			LLConnect	=	dbConnect.fConnection
			DAPISESSION			dSession 	= prgCtx.Dsession().fSession
			Dynamic 			rec, res

			String	stmt
			/*
			Integer recycleVolume = -1
			if ( $recyclebin )
				Dynamic R = $recyclebin.GetRecycleBinVolume( prgCtx, TRUE )
				if ( R.ok == TRUE )
					recycleVolume = R.volume.pID
				end
			end
			*/
			if( initDate )
				String 	sD = Date.DateToString( initDate, "%Y-%m-%d %H:%M" )
				stmt = "declare @dt datetime = DATEADD( day, 60,  CONVERT( DATETIME, '" + sD + "' ) ) ; "
			else		
				stmt = "declare @dt datetime = DATEADD( day, 60, GetDate() ) ; "
			end	
			stmt += "SELECT distinct ll.ID  docID,ll.ValDate RevisionDate, dd.Name  docName, ll2.ValInt userID, ll3.ValDate IssueDate " 			
			stmt += "FROM LLAttrData ll "	
			stmt += " inner join DTree dd on dd.DataID = ll.ID " 
					//+ "and ABS( dd.OwnerID ) != ABS( " + Str.String( recycleVolume ) + ")"			
			stmt += " inner join LLAttrData ll2 on ll2.ID = ll.ID and ll2.DefID = ll.DefID and ll2.AttrID = %1 and not ll2.ValInt is NULL "
			stmt += " 		and ll2.VerNum = (select MAX(ll4.VerNum) from LLAttrData ll4 where ll4.DefID = " + Str.String( Settings.attrDefData.IssueDatePublic.category ) + " and ll4.AttrID = " + Str.String( Settings.attrDefData.RevisionDeadlinePublic.attribute ) + "and ll4.ID = ll.ID ) "
			stmt += " left join LLAttrData ll3 on ll3.ID = ll.ID and ll3.DefID = ll.DefID and ll3.AttrID = %2  and not ll3.ValDate is NULL "
			stmt += " 		and ll3.VerNum = (select MAX(ll4.VerNum) from LLAttrData ll4 where ll4.DefID = " + Str.String( Settings.attrDefData.IssueDatePublic.category ) + " and ll4.AttrID = " + Str.String( Settings.attrDefData.RevisionDeadlinePublic.attribute ) + " and ll4.ID = ll.ID ) "
			stmt += " where ll.DefID = %3  and "
			stmt += " 		ll.AttrID = %4 and "
			stmt += " 		ll.VerNum = (select MAX(ll4.VerNum) from LLAttrData ll4 where ll4.DefID = %5 and ll4.AttrID = %6 and ll4.ID = ll.ID ) and "
			stmt += " 		DAY(ll.ValDate) = DAY(@dt) and "
			stmt += " 		MONTH(ll.ValDate) = MONTH(@dt) "
			stmt += " 		and YEAR(ll.ValDate) = YEAR(@dt) "
			stmt += "UNION ALL  "
			stmt += "SELECT distinct ll.ID  docID,ll.ValDate RevisionDate,dd.Name  docName, ll2.ValInt userID, ll3.ValDate IssueDate "
			stmt += "FROM LLAttrData ll "	
			stmt += " inner join DTree dd on dd.DataID = ll.ID " //
					//+ "and  dd.OwnerID  !=  " + Str.String( recycleVolume ) + "  and  dd.OwnerID  != -" + Str.String( recycleVolume )
			stmt += " inner join LLAttrData ll2 on ll2.ID = ll.ID and ll2.DefID = ll.DefID and ll2.AttrID = %7 and not ll2.ValInt is NULL "
			stmt += " 		and ll2.VerNum = (select MAX(ll4.VerNum) from LLAttrData ll4 where ll4.DefID = " + Str.String( Settings.attrDefData.IssueDateKPO.category ) + " and ll4.AttrID = " + Str.String( Settings.attrDefData.RevisionDeadlineKPO.attribute ) + " and ll4.ID = ll.ID ) "
			stmt += " left join LLAttrData ll3 on ll3.ID = ll.ID and ll3.DefID = ll.DefID and ll3.AttrID = %8  and not ll3.ValDate is NULL "
			stmt += " 		and ll3.VerNum = (select MAX(ll4.VerNum) from LLAttrData ll4 where ll4.DefID = " + Str.String( Settings.attrDefData.IssueDateKPO.category ) + " and ll4.AttrID = " + Str.String( Settings.attrDefData.RevisionDeadlineKPO.attribute ) + " and ll4.ID = ll.ID ) "
			stmt += " where ll.DefID = " + Str.String( Settings.attrDefData.IssueDateKPO.category ) + "  and "
			stmt += " 		ll.AttrID = " + Str.String( Settings.attrDefData.RevisionDeadlineKPO.attribute ) + " and "
			stmt += " 		ll.VerNum = (select MAX(ll4.VerNum) from LLAttrData ll4 where ll4.DefID = " + Str.String( Settings.attrDefData.IssueDateKPO.category ) + " and ll4.AttrID = " + Str.String( Settings.attrDefData.RevisionDeadlineKPO.attribute ) + " and ll4.ID = ll.ID ) and "
			stmt += " 		DAY(ll.ValDate) = DAY(@dt) and "
			stmt += " 		MONTH(ll.ValDate) = MONTH(@dt) and "
			stmt += " 		YEAR(ll.ValDate) = YEAR(@dt) "
			stmt = Str.Format( stmt,	Settings.attrDefData.ReminderToPublic.attribute, 		// 1  
										Settings.attrDefData.IssueDatePublic.attribute,  		// 2
										Settings.attrDefData.IssueDatePublic.category , 		// 3
										Settings.attrDefData.RevisionDeadlinePublic.attribute,  // 4
										Settings.attrDefData.IssueDatePublic.category , 		// 5 9
										Settings.attrDefData.RevisionDeadlinePublic.attribute,	// 6 10
									 	Settings.attrDefData.ReminderToKPO.attribute, 			// 7 5
									 	Settings.attrDefData.IssueDateKPO.attribute, 			// 8 6
									 	Settings.attrDefData.IssueDateKPO.category 				// 9 7
									 	 )	
			Boolean doSend, ch
			Assoc dbResult = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt );
			if ( dbResult.ok )
				if( Length( dbResult.data ) > 0 )
					for rec in dbResult.data
						if( !settings.isTest )
							doSend = false
							ch = $PMEDOCSNOTIFICATIONS.Utils.checkSendLogDataByID( prgCtx,rec.docID, rec.userID, rec.RevisionDate )
							if( !ch )
								doSend = true
							end
							res = Assoc{"ok":false}
							if( doSend )
								res = $PMEDOCSNOTIFICATIONS.Utils.SendNotification( prgCtx, dSession, rec, settings, request, LLConnect, urlPrefix, forced )
							else							
								Dynamic uD = UAPI.GetUserByID( prgCtx.USession().fSession, rec.userID )
								String mail
								if( length( ud ) > 0 )
									uD = uD[1]					
									mail = uD.MAILADDRESS
								else
									mail= "undefined"
								end
								String cT = ""
								if( !settings.isTest )
									if( IsFeature( settings, 'sendCopyTo' ) && settings.sendCopyTo )
										cT = ", Copy to Email: " + settings.sendCopyTo 
									end
								end
								$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( \
											prgCtx, \
											"Document's notification ( DocID: " + Str.String( rec.docID ) + \
											", Doc name:  " + rec.docName + \
											", UserID:  " + Str.String( rec.userID ) + \
											", User e-mail: " + mail + \
											cT +\
											" ) are not sent because they were sent earlier." );
							end
							if res.ok
								count += 1
							else
								countErr += 1
							end
						else
							Dynamic user, u
							List recipientList
							for user in settings.testUsers
								if( user && user.id )												
									recipientList = List.SetAdd( recipientList, user.id )
								end
							end
							for u in recipientList
								doSend = false
								rec.userID = u
								ch = $PMEDOCSNOTIFICATIONS.Utils.checkSendLogDataByID( prgCtx,rec.docID, ( Type( rec.userID ) == StringType )?Str.StringToValue( rec.userID ):rec.userID, rec.RevisionDate )
								if( !ch )
									doSend = true
								end
								res = Assoc{"ok":false}
								if( doSend )
									res = $PMEDOCSNOTIFICATIONS.Utils.SendNotification( prgCtx, dSession, rec, settings, request, LLConnect, urlPrefix, forced )
								else							
									Dynamic uD = UAPI.GetUserByID( prgCtx.USession().fSession, ( Type(rec.userID) == StringType )?Str.StringToValue(rec.userID):rec.userID )
									String mail
									if( length( ud ) > 0 )
										uD = uD[1]					
										mail = uD.MAILADDRESS
									else
										mail= "undefined"
									end
									String cT = ""
									if( !settings.isTest )
										if( IsFeature( settings, 'sendCopyTo' ) && settings.sendCopyTo )
											cT = ", Copy to Email: " + settings.sendCopyTo 
										end
									end
									$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( \
												prgCtx,  
												"Document's notification ( DocID: " + Str.String( rec.docID ) + \
												", Doc name:  " + rec.docName + \
												", UserID:  " + Str.String( rec.userID ) + \
												", User e-mail: " + mail + \
												cT + \
												" ) are not sent because they were sent earlier." );
								end
								if res.ok
									count += 1
								else
									countErr += 1
								end
							end
						end
					end	
				else
					$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, "Info. Objects was not find." );
				end	
			else
				$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, Str.Format("Error during execute SQL-statement trying to get document notifications: %1 ", dbResult.errMsg) );
			end	
		else
			$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx,  Str.Format("Error getting admin program context trying to get document notifications ") );
		end			
		$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx,  Str.Format( "%1 notifications were sent, %2 notifications were not sent ", count, countErr) );
	end
	// Function: SendNotification
	// Purpose:  Send notification for one document.
	// Parameters:  <prgCtx> - current program session; 
	//				<dSession> - current dapi session;	
	//				<recInfo> - incoming parameter record;
	//				<settings> - agent monitoring settings;
	//				<request> - incoming record paramters;
	//				<connection> - capi database connection.
	// Return: Assoc with fields: 
	//				<ok> - FALSE if an error occurred; TRUE otherwise; 
	//				<errMsg> - Error message if an error occurred.
	// Remark: 
	//
	public function SendNotification( Object prgCtx, DAPISESSION dSession, Record recInfo, Assoc settings, Record request, CAPICONNECT connection, String urlPrefix = undefined, Boolean forced = false  )
															
		Assoc 	retVal
		
		List	emptyList				= {}, \
				recipientList			= {}
		String DOC_URL, ISSUE_DATE		= IsDefined( recInfo.IssueDate ) ? Date.DateToString( recInfo.IssueDate, "%d.%m.%Y" ) : ""
		
		
		recipientList			= $PMEDOCSNOTIFICATIONS.Utils.GetRecipientList( prgCtx, ( Type( recInfo.userID ) == StringType )?Str.StringToValue( recInfo.userID ):recInfo.userID )
		if( !settings.isTest )
			if( IsFeature( settings, 'sendCopyTo' ) && settings.sendCopyTo )
				recipientList = List.SetAdd( recipientList, settings.sendCopyTo )
			end
		end
		if ( recipientList == emptyList )
			retval.ok = false
			retval.errMsg = Str.Format("Error during getting recipient list for user ID %1 ", recInfo.userID)
			$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx,  retval.errMsg );
		else	
			$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx,  Str.Format("Try send notification for document ( %1 ) ID: %2 Begin. Recipient list ( %3 )", recInfo.docName, recInfo.docID, Str.Join( recipientList, ', ' ) ) );			 
			DAPINode node = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, recInfo.docID )
			if ( IsUndefined( node ) || IsError( node ) )
				retval.ok = false
				retval.errMsg = [PMEDOCSNOTIFICATIONS_LABEL.ErrorCantGetContractByID]
				$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx,  Str.Format("Error sending document %1 %2 notification: can't get document by ID ", recInfo.docID, recInfo.docName) );
			else
				//Boolean doSend = false, ch = $PMEDOCSNOTIFICATIONS.Utils.checkSendLogDataByID( prgCtx, recInfo.docID, recInfo.userID )
				//if( forced )
				//	doSend = true;
				//else
				//	if( !ch )
				//		doSend = true
				//	end
				//end
				//if( doSend )
				if( true )
					$PMEDOCSNOTIFICATIONS.Utils.putRecordSendLogData( prgCtx,  recInfo.docID, ( type(recInfo.userID) == StringType )?Str.StringToValue( recInfo.userID ):recInfo.userID, recInfo.RevisionDate, recInfo.docName );
					urlPrefix = Settings.cs_urlPrefix
					if( node.pSUBTYPE == 144 )
						DOC_URL = urlPrefix + "?func=ll&objaction=overview&objid=" + Str.String( node.pID )
					else
						DOC_URL = urlPrefix + "?func=ll&objaction=browse&objid=" + Str.String( node.pID )
					end
					String docMessage = Str.Format( [PMEDOCSNOTIFICATIONS_LABEL.DocMessage], DOC_URL, recInfo.docName, ISSUE_DATE, DOC_URL, recInfo.docName, ISSUE_DATE)
					$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx,  "Send message: " + docMessage );
					
					Assoc	repTags =	Assoc{ 
						"ObjectLink":"<a href='" + DOC_URL + "'>"+ recInfo.docName +"</a>",
						"DateIssue": ISSUE_DATE
					};
					retVal = $PMEDOCSNOTIFICATIONS.Utils.SendSMTPMail( prgCtx, \
						repTags, \
						recipientList, \
						settings.emailTemplateID
					)
					//retVal = $PMEDOCSNOTIFICATIONS.Utils.SendSMTPMail_depricated( connection, recipientList, {''}, 'NotificationService', '', [PMEDOCSNOTIFICATIONS_LABEL.DocSubject], docMessage)
					if !retVal.ok
						$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx,  Str.Format("Error sending document %1 %2 notification: %3 ", recInfo.docID, recInfo.docName, retVal.errMsg) );
					end	
				else
					$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx,  "!!!  Notifications already sended." );	
				end	
			end	
			$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx,  "Try send notification. End." )
		end
		return retVal
	end
	
	// Function: SendSMTPMail
	// Purpose:  Send a full email message with subject, replyTo, body file and attachement as option.
	// Parameters:  <connection> - database connection; 
	//				<recipients> - List of recipients;
	//				<toAddress> - Address to send to;
	//				<fromAddress> - Address to send from;
	//				<replyTo> - Reply-to address;
	//				<subject> - E-mail subject;
	//				<message> - E-mail message;
	//				<bodyFileName> - E-mail body filename;
	//				<bodyFileMime> - E-mail body MIME type;
	//				<attachment> - Attachment filename;
	//				<attachmentMime> - Attachment MIME type;
	//				<attachmentDisplayName> - Attachment name;
	//				<attachmentEncoding> - Attachment encoding.
	// Return: Assoc with fields: 
	//				<ok> - FALSE if an error occurred; TRUE otherwise; 
	//				<errMsg> - Error message if an error occurred
	//				<apiError> - Error object if an error occurred
	//				<noSender> - TRUE if no sender is defined
	//				<noRecipient> - TRUE if no recipient is defined		
	// Remark: 
	public function Assoc SendSMTPMail_depricated( \
		CAPICONNECT connection,\							 
		List	recipients, \
		\
		List	toAddress = UNDEFINED, \	// header fields
		String	fromAddress = UNDEFINED, \
		String	replyTo = UNDEFINED, \							
		String	subject = UNDEFINED, \
		\
		String	message = '', \				// message body and attachment
		String	bodyFileName = UNDEFINED, \
		String	bodyFileMime = UNDEFINED, \
		String	attachment = UNDEFINED , \
		String	attachmentMime = UNDEFINED, \
		String  attachmentDisplayName = UNDEFINED, \
		String  attachmentEncoding = UNDEFINED )
		
		
		Assoc		rtnVal, config = $LLAgent.Utils.ConfigLoad( connection, 100 )						
		Object		smtpClient = OS.NewTemp( $Kernel.SMTPClient )
		
		String		sender, 
					//hostname, 
					server = config.SMTPServer
		Integer		port
			
		rtnVal.ok = TRUE
		if ( Length( server ) == 0 )
			rtnVal.errMsg = 'Mail Server is not configured'
			rtnVal.ok = FALSE
		else
			if IsUndefined( config.SMTPPortport )
				port = config.SMTPPort
			else
				port = 25
			end
			/*
			if IsDefined( config.SMTPHELOHostName )
				hostname = config.SMTPHELOHostName
			else
				hostname = ''
			end
			*/
			sender = config.DftMsgFromAddress
		end
		if ( rtnVal.ok )
			smtpClient.SMTPClient( server, port )
			rtnVal = smtpClient.Login()
		end
		if ( rtnVal.ok )
			rtnVal = smtpClient.SendMessage( \
				sender, recipients, toAddress, isDefined(fromAddress) ? fromAddress : config.DftMsgFromAddress, isDefined(replyTo) ? replyTo : config.DftMsgReplyTo, subject, message, \
				bodyFileName, 'text/html', attachment, attachmentMime, attachmentDisplayName,\
				attachmentEncoding )
			smtpClient.Logout()
		end
		OS.Delete( smtpClient )
		return rtnVal
	end
	public function Assoc SendSMTPMail( \
		Object	prgCtx, \
		Assoc	repTags, \
		List	recipients, \
		String	emailTemplateID
	)
		
		Assoc	sendRes = $Ssemailsupport.SendSMTPMailFromTemplate( prgCtx, \							 
														recipients, //List	recipients, \
														recipients, // header fields
														"notifyAgent@kpo.kz", //String	fromAddress, \
														"notifyAgent@kpo.kz", //String	replyTo, \							
														emailTemplateID, //String	templateId, \
														repTags,//Assoc	replacementTags, \
														UNDEFINED,//String	bodyFileName = UNDEFINED, \
														'text/html',//String	bodyFileMime = UNDEFINED,								
														{}//List	nodeIds = {}										 
													);
		return sendRes
	end
end
