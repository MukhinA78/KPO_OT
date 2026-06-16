package KPONOTIFICATIONS::Agents

public object writeToQueue inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9026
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
		integer i, j, k, len = Length( headers ), ruleID//, dataRuleCounter
		Assoc	dataForRule, recipientsForRuleData, emailData
		Date	nextTime
		for( i = 1; i<=len; i += 1 )
			dynamic header = headers[i]
			nextTime = Date.NextTime( Date.Now(), header.MinuteMask, header.HourMask, header.DayMask )
			if( !header.IsActive )
				continue
			end
			
			ruleID = header.ID
			
			if( selectedRuleID && selectedRuleID != ruleID )
				continue
			end
			
			//date nextTime = Date.NextTime( Date.Now(), header.MinuteMask, header.HourMask, header.DayMask )
			
			$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 (try get nodes for rule %2.)", .fAgentID, ruleID ), "Status":"message" })
			
			dataForRule = $KPONOTIFICATIONS.Utils.findDataByRule( prgCtx, ruleID )
			
			if( dataForRule.ok ) 
				$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 ( Found %2 nodes for rule %3.)", .fAgentID, Length( dataForRule.data ), ruleID ), "Status":"message" })
			else
				$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 (try get nodes for rule %2. Error: %3)", .fAgentID, ruleID, dataForRule.errMsg ), "Status":"error" })
			end
			if( !dataForRule.ok )
				$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":dataForRule.errMsg, "Status":"error" })
				continue
			end
			integer eLength
			RecArray writeData = RecArray.Create( {
				'NodeID',
				'RuleID',
				'eMail',
				'Recipient',
				'SingleSend',
				'WorkID',
				'SubWorkID',
				'TaskID',
				'UserID',
				'ProxyID',
				'NextTime',
				'ExtendedStrData',
				'ExtendedIntData'} )
			string mergeSql = "merge [KPONotificationsQueue] as target " + \
				"USING (select %1 as NodeID, %2 as RuleID, N'%3' as eMail, %6 as WorkID, %7 as SubWorkID, %8 as TaskID, CAST('%(11)' as datetime ) as NextTime, N'%(12)' as ExtendedStrData, %(13) as ExtendedIntData ) as source " + \
				"ON ( ( target.NodeID = source.NodeID or ( target.NodeID is null and source.NodeID is null ) )" +
					" and target.RuleID = source.RuleID " +
					" and ( target.WorkID = source.WorkID or ( target.WorkID is null and source.WorkID is null ) ) " +
					" and ( target.SubWorkID = source.SubWorkID or ( target.SubWorkID is null and source.SubWorkID is null ) ) " +
					" and ( target.TaskID = source.TaskID or ( target.TaskID is null and source.TaskID is null ) ) " +
					
					" and ( target.ExtendedIntData = source.ExtendedIntData or ( target.ExtendedIntData is null and source.ExtendedIntData is null ) ) " +
					" and ( target.ExtendedStrData = source.ExtendedStrData or ( target.ExtendedStrData is null and source.ExtendedStrData is null ) ) " +
					
					" and target.NextTime = source.NextTime " +
					" and target.eMail = source.eMail) " +
				"WHEN MATCHED THEN UPDATE SET [WriteTime]=SYSDATETIME(), [Recipient] = N'%4', [SingleSend] = %5 " + \
				"WHEN NOT MATCHED THEN INSERT ( [NodeID], [RuleID], [WriteTime], [eMail], [Recipient], [SingleSend], [WorkID], [SubWorkID], [TaskID], [UserID], [ProxyID], [NextTime], [ExtendedStrData], [ExtendedIntData] ) VALUES ( %1, %2, SYSDATETIME(), N'%3', N'%4', %5, %6, %7, %8, %9, %(10), '%(11)', N'%(12)', %(13) );"
			
			if( isDefined( dataForRule.type ) && dataForRule.type == 4  && Length( dataForRule.data ) > 0 )
				
				integer _i = 1
				for ( _i = 1; _i<=length( dataForRule.data ); _i += 1 )
					recipientsForRuleData = $KPONOTIFICATIONS.Utils.findRecipientsByRuleForCJ( prgCtx, dataForRule.data[_i], ruleID )
					if( recipientsForRuleData.ok )
						
						eLength = Length( recipientsForRuleData.data.( "jobRecipients" ).emails )
						for( k = 1; k<=eLength; k+=1 )
							
							emailData = recipientsForRuleData.data.( "jobRecipients" ).emails[k]
							
							RecArray.AddRecord(writeData, {
								dataForRule.data[_i].DataID,
								ruleID,
								emailData.email,
								emailData.recipientName,
								header.SingleSend,
								'NULL',
								'NULL',
								'NULL',
								IsDefined(emailData.userID) ? emailData.userID : 0,
								IsDefined(emailData.proxyID) ? emailData.proxyID : 0,
								nextTime,
								'NULL',
								'NULL'} )
						end
						
						if( Length( writeData ) > 0 )
							Assoc execRes
							for( j = 1; j <= Length( writeData ); j+=1 )
								string __mergeSql = str.format( mergeSql, 
									writeData[j].NodeID,
									writeData[j].RuleID,
									writeData[j].eMail,
									writeData[j].Recipient,
									writeData[j].SingleSend,
									writeData[j].WorkID,
									writeData[j].SubWorkID,
									writeData[j].TaskID,
									writeData[j].UserID,
									writeData[j].ProxyID,
									Date.DateToString( nextTime, '%Y-%m-%d %H:%M'),
									writeData[j].ExtendedStrData,
									writeData[j].ExtendedIntData )
								execRes = $SSCOMMON.Utils.execSQL( prgCtx, this, __mergeSql, true )
							end
							if( execRes.ok )
								$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 ( Data by Rule '%2' successully added to queue. )", .fAgentID, ruleID ), "Status" : "message" } )
							else
								$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 ( Added data by Rule '%2' complitted with error. Error: %3 )", .fAgentID, ruleID, execRes.errMsg ), "Status" : "error" } )
							end
						end
						
					else
						$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":recipientsForRuleData.errMsg, "Status":"error" })
					end
				end
			elseif( isDefined( dataForRule.type ) && dataForRule.type == 5 )
				recipientsForRuleData = $KPONOTIFICATIONS.Utils.findRecipientsByRuleForSJ( prgCtx, ruleID )
				if( recipientsForRuleData.ok )
					
					eLength = Length( recipientsForRuleData.data.( "jobRecipients" ).emails )
					integer m  = 1
					for( m = 1; m<=length( dataForRule.data ); m+=1 )
						
						for( k = 1; k<=eLength; k+=1 )
							
							emailData = recipientsForRuleData.data.( "jobRecipients" ).emails[k]
							RecArray.AddRecord(writeData, {
								'NULL', 
								ruleID,
								emailData.email,
								emailData.recipientName,
								header.SingleSend,
								'NULL',
								'NULL',
								'NULL',
								IsDefined(emailData.userID) ? emailData.userID : 0,
								IsDefined(emailData.proxyID) ? emailData.proxyID : 0,
								nextTime,
								( dataForRule.data[m].ExtendedStrData ) ? dataForRule.data[m].ExtendedStrData : 'NULL',
								( dataForRule.data[m].ExtendedIntData ) ? dataForRule.data[m].ExtendedIntData : 'NULL'
							} )
						end
					end
					
					if( Length( writeData ) > 0 )
						Assoc execRes
						for( j = 1; j <= Length( writeData ); j+=1 )
							string __mergeSql = str.format( mergeSql,
								writeData[j].NodeID,
								writeData[j].RuleID,
								writeData[j].eMail,
								writeData[j].Recipient,
								writeData[j].SingleSend,
								writeData[j].WorkID,
								writeData[j].SubWorkID,
								writeData[j].TaskID,
								writeData[j].UserID,
								writeData[j].ProxyID,
								Date.DateToString( nextTime, '%Y-%m-%d %H:%M'),
								writeData[j].ExtendedStrData,
								writeData[j].ExtendedIntData )
							execRes = $SSCOMMON.Utils.execSQL( prgCtx, this, __mergeSql, true )
						end
						if( execRes.ok )
							$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 ( Data by Rule '%2' successully added to queue. )", .fAgentID, ruleID ), "Status" : "message" } )
						else
							$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 ( Added data by Rule '%2' complitted with error. Error: %3 )", .fAgentID, ruleID, execRes.errMsg ), "Status" : "error" } )
						end
					end
					
				else
					$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":recipientsForRuleData.errMsg, "Status":"error" })
				end
			elseif( Length( dataForRule.data ) > 0 )
				
				$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 (try get recipients for rule %2.)", .fAgentID, ruleID ), "Status":"message" })
				
				recipientsForRuleData = $KPONOTIFICATIONS.Utils.findRecipientsByRule( prgCtx, ruleID, dataForRule.data )
				
				if( recipientsForRuleData.ok )
					$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 ( Found %2 recipients for rule %3.)", .fAgentID, Length( recipientsForRuleData.data ), ruleID ), "Status":"message" })
					// put records to agent data table
					List keys = Assoc.Keys( recipientsForRuleData.data )
					list nodes
					for( j = 1; j<=Length( keys ); j+=1 )
						
						eLength = Length( recipientsForRuleData.data.( keys[j] ).emails )
						for( k = 1; k<=eLength; k+=1 )
							integer workID = 0, subWorkID, taskID = 0, nodeID = 0
							if( Type( keys[j]) == ListType )
								workID =	keys[j][1]
								subWorkID =	keys[j][2]
								taskID =	keys[j][3]
							else
								nodeID = keys[j]
							end
							emailData = recipientsForRuleData.data.( keys[j] ).emails[k]
							nextTime = Date.NextTime( Date.Now(), header.MinuteMask, header.HourMask, header.DayMask )
							RecArray.AddRecord(writeData, {
									nodeID,
									ruleID,
									emailData.email,
									emailData.recipientName,
									header.SingleSend,
									workID,
									subWorkID,
									taskID,
									IsDefined(emailData.userID) ? emailData.userID : 0,
									IsDefined(emailData.proxyID) ? emailData.proxyID : 0,
									nextTime,
									'NULL',
									'NULL' } )
						end
						nodes = List.SetAdd( nodes,  keys[j] )
					end
					string nodesStr = str.join( nodes, ', ' )
					if( Length( writeData ) > 0 )
						Assoc execRes
						for( j = 1; j <= Length( writeData ); j+=1 )
							string _mergeSql = str.format( mergeSql,
								writeData[j].NodeID,
								writeData[j].RuleID,
								writeData[j].eMail,
								writeData[j].Recipient,
								writeData[j].SingleSend,
								writeData[j].WorkID,
								writeData[j].SubWorkID,
								writeData[j].TaskID,
								writeData[j].UserID,
								writeData[j].ProxyID,
								Date.DateToString( nextTime, '%Y-%m-%d %H:%M' ),
								'NULL',
								'NULL' )
							execRes = $SSCOMMON.Utils.execSQL( prgCtx, this, _mergeSql, true )
						end
						
						if( execRes.ok )
							$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 ( Data by Rule '%2' for objects '%3' successully added to queue. )", .fAgentID, ruleID, nodesStr ), "Status":"message" })
						else
							$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 ( Added data by Rule '%2' for nodes '%3' complitted with error. Error: %4 )", .fAgentID, ruleID, nodesStr, execRes.errMsg ), "Status":"error" })
						end
					end
				else
					$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":ruleID, "NodeID":"NULL", "NodeName":"","Message":str.format("Agent %1 (try get recipients for rule %2. Error: %3)", .fAgentID, ruleID, recipientsForRuleData.errMsg ), "Status":"error" })
				end
			end
		end 
		Assoc exeRes = Assoc{"ok":true}
		$KPONOTIFICATIONS.LogUtils.putToLog( prgCtx, Assoc{ "RuleID":"NULL", "NodeID":"NULL", "NodeName":"","Message":str.format("----- Agent %1 completed. -----", .fAgentID ), "Status":"message" })
		return exeRes
	end
	
	private function void _Test()
		assoc res = .Execute(37)
		string value = WEB.toJSON(res)
		echo(value)
	end
end
