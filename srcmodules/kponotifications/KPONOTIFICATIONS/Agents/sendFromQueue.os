package KPONOTIFICATIONS::Agents

public object sendFromQueue inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9025
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000

	override function Assoc Execute( integer selectedRuleID = undefined )
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":"NULL", "NodeID":"NULL", "NodeName":"","Message":str.format("----- Agent %1 started. -----", .fAgentID ), "Status":"message" })
		Assoc	headersData	= $KPONOTIFICATIONS.Utils.getAllRulesHeaders( prgCtx )
		$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":"NULL", "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 (try get rules for find documents)", .fAgentID ), "Status":"message" })
		if( !headersData.ok )
			$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":"NULL", "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 (Error: %2)", .fAgentID, headersData.errMsg ), "Status":"error" })
			return headersData
		end
		$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":"NULL", "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 (Rules for find documents successfuly finding.)", .fAgentID ), "Status":"message" })
		RecArray	headers = headersData.data
		integer l, i, j, len = Length( headers )
		Assoc	sendData
		Dynamic regItem, RegisterActions = $KPONOTIFICATIONS.ActionSubsystem.GetItems()
		
		for( i = 1; i<=len; i += 1 )
			dynamic header = headers[i]
			
			continueif !( header.isActive && header.isActive > 0)
			
			integer ruleID = header.ID
			date nextTime = Date.NextTime( Date.Now(), header.MinuteMask, header.HourMask, header.DayMask )
			boolean sendingEnabled = (	isDefined( header.EnableSend ) && \
										( header.EnableSend == true or header.EnableSend == 1 ) \
									 ) ? !!true : !!false
			
			continueif( selectedRuleID && selectedRuleID != ruleID )
			
			string sqlSendData =	"select distinct WMap.[Map_Title], [KPONotificationsQueue].*, WSubWorkTask.SubWorkTask_SubWorkID WorkID, WSubWorkTask.SubWorkTask_SubWorkID SubWorkID, WSubWorkTask.SubWorkTask_TaskID TaskID, WSubWorkTask.SubWorkTask_Title Task_Title, WSubWorkTask.SubWorkTask_DateReady DateInitiated, WSubWorkTask.SubWorkTask_PerformerID PerformerID from [KPONotificationsQueue] " +
									" left join WSubWorkTask on WSubWorkTask.SubWorkTask_SubWorkID = WorkID and WSubWorkTask.SubWorkTask_SubWorkID = SubWorkID and WSubWorkTask.SubWorkTask_TaskID = TaskID " + 
									" left join WSubWork on WSubWork.SubWork_WorkID = WorkID " +
									" left join WMap on WMap.Map_MapID = WSubWork.SubWork_MapID " +
									" left join DTreeCore dt on dt.DataID = NodeID" + 
									" where [RuleID]=%1 and [NextTime] < SYSDATETIME()" +
									" and (dt.Deleted is NULL or dt.Deleted not in (1,2))"
			
			string sqlSendDeleteData = " delete from [KPONotificationsQueue] where [RuleID]=%1 and [NextTime] < SYSDATETIME()"
			sqlSendData = str.format( sqlSendData, ruleID )
			sqlSendDeleteData = str.format( sqlSendDeleteData, ruleID )
			sendData = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlSendData )
			
			string	sqlGetActionsStr	=	"select RuleID, ActionID ID, ActionType from [KPONotificationsActionsMap] where [RuleID]=%1 order by [ID]"
			sqlGetActionsStr = str.format( sqlGetActionsStr, ruleID )
			Assoc	resActions	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetActionsStr, true )
			RecArray	actions
			if( resActions.ok )
				actions = resActions.data
			else
				$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 Error getting available actions. Error: %2", .fAgentID, resActions.errMsg ), "Status":"error" })
			end
			string	MessageTemplateID = headers[i].MessageTemplateID,
					UnsubscribeTemplateID = headers[i].UsubscribeTemplateID,
					fieldFrom = headers[i].From
			
			String sqlGetTemplateBody = 	"select Subject, Message from SSEmailTemplates WHERE TemplateID = :A1"
			Dynamic resTemplateBody = $SSCommon.Utils.execSQL(prgCtx, this, sqlGetTemplateBody, FALSE, {MessageTemplateID}),
					resUnsubscribeBody = $SSCommon.Utils.execSQL(prgCtx, this, sqlGetTemplateBody, FALSE, {UnsubscribeTemplateID})
			String	messageSubject, messageBody, unsubscribeBody
			
			if resTemplateBody.ok
				messageSubject = resTemplateBody.data[1].Subject
				messageBody = resTemplateBody.data[1].Message
			end
			if resUnsubscribeBody.ok
				unsubscribeBody = resUnsubscribeBody.data[1].Message
			end
			
			list unsubscribeEmails = $KPONOTIFICATIONS.Utils.getUnsubscribeEmails( prgCtx, ruleID )
			record sd
			integer slen
			Date writeTime
			if( sendData.ok && Length( sendData.data ) > 0 )
				slen = Length( sendData.data )
				Assoc	resSendData
				boolean proceed = false
				for( j = 1; j<=slen; j += 1 )
					sd = sendData.data[j]
					if( isError( nextTime ) )
						continue
					end
					
					proceed = true
					writeTime = sd.WriteTime
					dynamic sdKey
					if( sd.WorkID > 0 )
						sdKey = { sd.WorkID, sd.SubWorkID, sd.TaskID }
					elseif( isDefined( sd.NodeID ) )
						sdKey = sd.NodeID
					elseif( (	isDefined( sd.ExtendedIntData ) && sd.ExtendedIntData != 'NULL' ) \
								|| ( isDefined( sd.ExtendedStrData ) && sd.ExtendedStrData != 'NULL' ) )
						sdKey = str.string( sd.ExtendedIntData ) + "_" + str.string( sd.ExtendedStrData )
					else
						sdKey = sd.RuleID
					end
					// get tags for message template
					Assoc	AliacesValues = $KPONOTIFICATIONS.Utils.getAliacesValues( prgCtx, ruleID, unsubscribeBody, sd.NodeID, sd.WorkID, sd.SubWorkID, sd.TaskID, sd.DateInitiated, sd.Map_Title, sd.PerformerID, sd.Task_Title )
					
					if( !resSendData.( sdKey) )
						resSendData.( sdKey ) = Assoc.CreateAssoc()
						resSendData.( sdKey ).emails = {}
						resSendData.( sdKey ).recipients = {}
						resSendData.( sdKey ).cc = $KPONOTIFICATIONS.Utils.getCcValues( prgCtx, ruleID, sd.NodeID, sd.WorkID, sd.SubWorkID, sd.TaskID )
						resSendData.( sdKey ).templateID = MessageTemplateID
						resSendData.( sdKey ).from = fieldFrom
						if( AliacesValues.ok && length( AliacesValues.data ) > 0 )
							Assoc	repTags = AliacesValues.data
							resSendData.( sdKey ).repTags = repTags
						else
							resSendData.( sdKey).repTags = Assoc.CreateAssoc()
						end
					end
					
					//if( ( Str.Lower( sd.eMail ) in unsubscribeEmails ) <= 0 )
					resSendData.( sdKey ).emails = List.setAdd( resSendData.( sdKey ).emails, sd.eMail )
					//end
					
					resSendData.( sdKey ).recipients = List.setAdd( resSendData.( sdKey ).recipients, sd.Recipient )
					resSendData.( sdKey ).body = $KPONOTIFICATIONS.Utils.ReplaceTags( messageBody, resSendData.( sdKey ).repTags )
					resSendData.( sdKey ).subject = $KPONOTIFICATIONS.Utils.ReplaceTags( messageSubject, resSendData.( sdKey ).repTags )
					resSendData.( sdKey ).NodeID = sd.NodeID
					resSendData.( sdKey ).WorkID = sd.WorkID
					resSendData.( sdKey ).SubWorkID = sd.SubWorkID
					resSendData.( sdKey ).TaskID = sd.TaskID
					resSendData.( sdKey ).RuleID = ruleID
					resSendData.( sdKey ).SingleSend = sd.SingleSend
					resSendData.( sdKey ).RuleID = ruleID
					resSendData.( sdKey ).SingleSend = sd.SingleSend
					resSendData.( sdKey ).UserID = sd.UserID
					resSendData.( sdKey ).ProxyID = sd.ProxyID
					resSendData.( sdKey ).ExtendedStrData = sd.ExtendedStrData
					resSendData.( sdKey ).ExtendedIntData = sd.ExtendedIntData
					resSendData.( sdKey ).Task_Title = sd.Task_Title
				end
				
				if( !proceed )
					continue
				end
				List keys = Assoc.Keys( resSendData )
				integer keysLen = Length( keys )
				Assoc s
				
				for( j = 1; j<=keysLen; j += 1 )
					
					s = resSendData.( keys[j] )
					
					integer NodeIDToLog = 0
					if IsFeature(s, "NodeID") && IsDefined(s.NodeID) && Type(s.NodeID) == IntegerType && s.NodeID != 0
						NodeIDToLog = s.NodeID
					end
					integer MapIDToLog = 0
					if IsFeature(s, "WorkID") && IsDefined(s.WorkID) && Type(s.WorkID) == IntegerType && s.WorkID != 0
						MapIDToLog = s.WorkID
					end
					integer StepIDToLog = 0
					if IsFeature(s, "TaskID") && IsDefined(s.TaskID) && Type(s.TaskID) == IntegerType && s.TaskID != 0
						StepIDToLog = s.TaskID
					end
					
					Assoc sendRes = Assoc{"ok":true}
					
					for regItem in RegisterActions
						if( regItem.fEnabled )
							for( l = 1; l <=Length( actions ); l+=1 )
								if( actions[l].ID == regItem.methodID && actions[l].ActionType == 'pre' )
									Assoc actRes = regItem.Execute( \
										prgCtx,
										keys[j], ruleID, s.body, s.emails, s.cc,
										s.WorkID, s.SubWorkID, s.TaskID, 
										s.ExtendedStrData, s.ExtendedIntData) 
									if( actRes.ok )	
										s.body = actRes.messageBody
										s.emails = actRes.emails
										s.cc = actRes.cc
										$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{
											"RuleID": ruleID,
											"NodeID": NodeIDToLog,
											"MapID": MapIDToLog,
											"StepID": StepIDToLog,
											"NodeName": "",
											"Message": str.format("Agent %1 (Action pre sended, successfully complite. NodeID = %2, ActionName = %3 )", .fAgentID, keys[j], regItem.methodID ),
											"Status": "message"
										})
									else
										$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{
											"RuleID": ruleID,
											"NodeID": NodeIDToLog,
											"MapID": MapIDToLog,
											"StepID": StepIDToLog,
											"NodeName": "",
											"Message": str.format("Agent %1 (Action pre sended, complited with error. NodeID = %2, ActionName = %3, ErrorMessage = %4 )", .fAgentID, keys[j], regItem.methodID, actRes.messageBody ),
											"Status":"error"
										})
										sendingEnabled = false
									end
								end
							end
						end
					end
					
					if( sendingEnabled )
						
						list emailsTo, emailsCC
						if( Length( s.emails ) == 0  )
							s.emails = { headers[i].isRecipientsNull }
						end
						
						dynamic em
						
						for em in s.emails
							if( ( Str.Lower( em ) in unsubscribeEmails ) <= 0 )
								emailsTo = List.setAdd( emailsTo, em )
							end
						end
						
						for em in s.cc
							if( ( Str.Lower( em ) in unsubscribeEmails ) <= 0 )
								emailsCC = List.setAdd( emailsCC, em )
							end
						end
						
						string ruleSpec = "<br><br>" + \
						"<style>.messageSpec{ font: small-caps normal 10px/1 sans-serif; color: #B9B9B9; }</style>" +
						"<div class='messageSpec'>" +
						"<font color='B9B9B9'>" + 
						str.format( "ECM notifier. RuleID: %1",ruleID ) + ", " +
						str.format( "URL: %1", $KPONOTIFICATIONS.Utils.getFrontURL() ) +
						"</font>" +
						"</div>"
						s.body += ruleSpec
						
						sendRes = $KPONOTIFICATIONS.Utils.sendMessage( \
									prgCtx, \
									emailsTo, \				// List	to
									emailsCC, \				// List	cc
									(s.from) ? s.from :"notifyAgent@kpo.kz", \//from
									s.body, \
									s.subject )
					else
						$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{
							"RuleID": ruleID,
							"NodeID": NodeIDToLog,
							"MapID": MapIDToLog,
							"StepID": StepIDToLog,
							"NodeName": "",
							"Message": "Send messages is blocked, see opentext.ini in section [kponotifications]",
							"Status": "warning"
						})
					end	
					
					if( sendRes.ok && sendingEnabled )
						integer k 
						for ( k = 1; k<=Length(s.emails); k += 1 )
							
							string mergeSql = "merge [KPONotificationsSent] as target " + \
								"USING (select %1 as NodeID, %7 as WorkID, %8 as SubWorkID, %9 as TaskID, %2 as RuleID, '%3' as eMail) as source " + \
								"ON (target.NodeID = source.NodeID and target.WorkID = source.WorkID and target.SubWorkID = source.SubWorkID and target.TaskID = source.TaskID and target.RuleID = source.RuleID  and target.eMail = source.eMail) " + \
								"WHEN MATCHED THEN UPDATE SET target.[NodeID]=source.[NodeID] " + \
								"						,target.[WorkID]=source.[WorkID]"+ \
								"						,target.[SubWorkID]=source.[SubWorkID]"+ \
								"						,target.[TaskID]=source.[TaskID]"+ \
								"						,target.[Date]='%(10)' " + \
								"WHEN NOT MATCHED THEN INSERT ( [NodeID], [RuleID], [eMail], [cc], [SingleSend], [eTemplateID], [eTemplateBody], [Subject], [WorkID], [SubWorkID], [TaskID], [Date], [UserID], [ProxyID] ) VALUES ( %1, %2, N'%3', N'%4', %5, N'%6', :A1, :A2, %7, %8, %9, '%(10)', %(11), %(12) );" 
							string dateStr = Date.DateToString( writeTime, '%Y-%m-%d %H:%M:%S')
							mergeSql = str.format( mergeSql,(s.NodeID)?s.NodeID:'NULL',
															s.RuleID,
															s.emails[k],
															(Length(s.cc)>0)?str.join(s.cc, ', '):'',
															s.SingleSend,
															s.TemplateID,
															( s.WorkID ) ? s.WorkID : 0,
															( s.SubWorkID ) ? s.SubWorkID : 0,
															( s.TaskID ) ? s.TaskID : 0,
															dateStr,
															( s.UserID ) ? s.UserID : 0,
															( s.ProxyID ) ? s.ProxyID : 0)
							dynamic _key = s.NodeID
							
							if(!_key && isDefined( s.WorkID ) && isDefined( s.SubWorkID )&& isDefined( s.TaskID ) )
								_key = { s.WorkID, s.SubWorkID, s.TaskID }
							elseif( ( isDefined( s.ExtendedIntData ) && s.ExtendedIntData != 'NULL' ) \
									|| ( isDefined( s.ExtendedStrData ) && s.ExtendedStrData != 'NULL' ) )
								_key = str.string( sd.ExtendedIntData ) + "_" + str.string( sd.ExtendedStrData )
							end
							if(!_key )
								_key = s.RuleID
							end
							
							if( isFeature( resSendData, _key ) )
								
								Assoc mergeRes = $SSCOMMON.Utils.execSQL( prgCtx, this, mergeSql, true,  { resSendData.( _key ).body, resSendData.( _key ).subject } )
								if( header.type in { 1, 2 } )
									if( !mergeRes.ok )
										$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{
											"RuleID": ruleID, 
											"NodeID": sd.NodeID,
											"MapID": sd.WorkID,
											"StepID": sd.TaskID,
											"NodeName": "",
											"Message": str.format("Agent %1 Merging data into 'queue send'. Error: %2", .fAgentID, mergeRes.errMsg ),
											"Status": "error"
										})
									else
										$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{
											"RuleID": ruleID,
											"NodeID": sd.NodeID,
											"MapID": sd.WorkID,
											"StepID": sd.TaskID,
											"NodeName": "",
											"Message": str.format("Agent %1 Merging data into 'queue send'. Success.", .fAgentID, mergeRes.errMsg ),
											"Status": "message"
										})
									end
								end
							end
						end
						$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{
							"RuleID": ruleID,
							"NodeID": NodeIDToLog,
							"MapID": MapIDToLog,
							"StepID": StepIDToLog,
							"NodeName": "",
							"Message": str.format("Agent %1 (Message successfully sended to adresses {%2} )", .fAgentID, Str.Join( s.emails ) ),
							"Status": "message"
						})
					elseif( !sendRes.ok )
						$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{
							"RuleID": ruleID,
							"NodeID": NodeIDToLog,
							"MapID": MapIDToLog,
							"StepID": StepIDToLog,
							"NodeName": "",
							"Message": str.format("Agent %1 ( Error message sended to adresses {%2} ). Error: %3", .fAgentID, Str.Join( s.emails ), sendRes.errMsg ),
							"Status": "error"
						})
					end
					if( sendRes.ok && sendingEnabled )
						for regItem in RegisterActions
							if( regItem.fEnabled )
								for( l = 1; l <=Length( actions ); l+=1 )
									if( actions[l].ID == regItem.methodID && actions[l].ActionType == 'post' )
										Assoc actRes = regItem.Execute( prgCtx, keys[j], ruleID )
										if( actRes.ok )
											$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{
												"RuleID": ruleID,
												"NodeID": NodeIDToLog,
												"MapID": MapIDToLog,
												"StepID": StepIDToLog,
												"NodeName": "",
												"Message": str.format("Agent %1 (Action after sended, successfully complite. NodeID = %2, ActionName = %3 )", .fAgentID, keys[j], regItem.methodID ),
												"Status": "message"
											})
										else
											$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{
												"RuleID": ruleID,
												"NodeID": keys[j],
												"NodeName": "",
												"Message": str.format("Agent %1 (Action after sended, complited with error. NodeID = %2, ActionName = %3, ErrorMessage =  )", .fAgentID, keys[j], regItem.methodID, actRes.errMsg ),
												"Status": "error"
											})
										end	
									end
								end
							end 
						end
					end
				end
			end
			// delete write data
			$SSCOMMON.Utils.execSQL( prgCtx, this, sqlSendDeleteData )
		end
		Assoc exeRes = Assoc{"ok":true}
		return exeRes
	end
	
	function void test()
		dynamic RegisterActions = $KPONOTIFICATIONS.ActionSubsystem.GetItems()
		echo(RegisterActions)
	end
	
	private function void _Test()
		assoc res = .Execute(37)
		string value = WEB.toJSON(res)
		echo(value)
	end
end
