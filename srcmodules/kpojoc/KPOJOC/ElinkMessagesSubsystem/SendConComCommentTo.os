package KPOJOC::ElinkMessagesSubsystem

public object SendConComCommentTo inherits KPOWFEXTENTION::ElinkMessagesSubsystem::PostReceiveMessage
	override	Boolean	fEnabled = true
	override	String	fLogFile = "C:\OPENTEXT\logs\agents\JOC_Resolution_CrossMailing.log"
	
	function void _test()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc message = assoc{}
		message.header = assoc{}
		message.header.('to') = "<el.wfdisp.4823254.4823254.10.1@elinkdev.kpo.kz>"
		message.header.('from') = "<voropm@kpo.kz>"
		Assoc res = .Execute(prgCtx, message)
		echo(res)
	end
	
	override script Execute
		function Assoc Execute( Object prgCtx, assoc message )
			
			//String messageBody = $ELINK.MessageUtil.GetMessageBody(message)
			
			$SSCOMMON.Utils.AgentLog( str.format("----start----: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
			
			string	field_to = message.header.('to'),
					field_from = message.header.('from')
			integer firstPos = str.locate(field_to, '<') 
			field_to = field_to[ firstPos + 1 : length( field_to ) - 1 ]
			firstPos = str.locate(field_from, '<') 
			field_from = field_from[ firstPos + 1 : length( field_from ) - 1 ]
			
			list details_to = Str.Elements( field_to, '@' )
			if( length( details_to ) <= 1 )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: incorrect field 'to' in message: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			details_to = Str.Elements( details_to[1], '.' )
			if( length( details_to ) < 6 )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: message is not wf distanation err1: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			if( details_to[1] != 'el' && details_to[2] != 'wfdist' )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: message is not wf distanation err2: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			assoc CrossMalingSettings = $KPOJOC.ResolutionsUtils.getCrossMalingConComMap( prgCtx )
			if( !CrossMalingSettings.ok )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: JOC resolution settings is wrong: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			list availableSteps = assoc.keys( CrossMalingSettings.map )
			
			integer workId = Str.StringToInteger( details_to[3] ),
					subWorkId = Str.StringToInteger( details_to[4] ),
					taskId = Str.StringToInteger( details_to[5] ),
					dispositionId = Str.StringToInteger( details_to[6] )
					
			if(!workId || !subWorkId || !taskId )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: error parse work details from adress: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			assoc mapNameData = $KPOJOC.ResolutionsUtils.getMapObjectNameByWorkID( prgCtx, workId )
			if !( mapNameData.ok && length( mapNameData.data ) > 0 && mapNameData.data[1].Name == "ConCom Approvals" )
				return assoc{ "ok":true, "proceed":true }
			end
			
			if!( taskId in availableSteps )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: steps for availabe recipients is not filling: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			list crosMailingSteps = CrossMalingSettings.map.( taskId )
			string		stepName, wfName, disposition, comment
			Object		wapiCtx = prgCtx.WSession()
			dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
										WorkID, \
										SubWorkID, \
										TaskID )
			if( isError( currentTaskInfo ) )
				$SSCOMMON.Utils.AgentLog( str.format("Error: can't get currentTaskInfo: WorkID=%1, SubWorkID=%2, TaskID=%3", WorkID, SubWorkID, TaskID ), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			WAPIWORK	work = wapiCtx.AllocWork()
			dynamic 	status = WAPI.AccessWork( work, WorkID, SubWorkID )
			if ( IsError( status ) )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: can't get acces to work: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			dynamic		pack, packages = $WFMain.WAPIPkg.GetWorkPackages( prgCtx, work, currentTaskInfo[1] )
			if ( isError( packages ) )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: can't get work packages: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			if( isError( currentTaskInfo ) )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: can't get current task info: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			if( length( currentTaskInfo ) > 0 )
				stepName = currentTaskInfo[ 1 ].SubWorkTask_Title
				wfName = currentTaskInfo[ 1 ].SubWork_Title
				list dispositions = currentTaskInfo[ 1 ].MapTask_UserData.PERMFLAGS.Dispositions
				disposition = dispositions[ dispositionId ]
			end
			
			assoc attrsVals
			list attrDefinition, cc = {}
			String ccRaw = Undefined
			boolean attrsIsFind = false
			for pack in packages
				if( isFeature( pack, "USERDATA") && 
					Type ( pack.USERDATA ) == assoc.AssocTYpe && 
					isFeature( pack.USERDATA, 'StepData' ) && isDefined( pack.USERDATA.StepData ) )
					attrsVals = pack.USERDATA.StepData.AttrData.Values[ 1 ]
					attrDefinition = pack.USERDATA.StepData.AttrDefinition.Children
					attrsIsFind = true
					break
				end
			end
			
			if( !attrsIsFind )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: attributes was not find in work packages: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			dynamic attr, attrCommentsTepmlate
			boolean attrCommentsMessageTemplateIsFind = false
			for attr in attrDefinition
				
				if( attr.Type == 600 && attr.DisplayName == "Comments message tepmplate" )
					attrCommentsTepmlate = attr
					attrCommentsMessageTemplateIsFind = true
				end
				
				if ( attr.Type == 11 && attr.Name == "CC" )
					ccRaw = attrsVals.( attr.ID ).Values[1]
				end
			end
			
			if( !attrCommentsMessageTemplateIsFind )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: attribute comments template was't find: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			integer commentsTemplateId = attrsVals.( attrCommentsTepmlate.ID ).Values[1]
			
			
			//cc
			if IsDefined(ccRaw)
				// input format may be: "Blom, Edwin <BlomE@kpo.kz>; Voropaev, Mikhail <voropm@kpo.kz>; ..."
				List splitBySemicolon = Str.Elements(Str.Trim(ccRaw), ';')
				String dirtyEmail
				for dirtyEmail in splitBySemicolon
					if Length(dirtyEmail) < 3 // too short for email
						continue
					end
					// found email between < >
					List openDelim = Str.Elements(Str.Trim(dirtyEmail), '<')
					if Length(openDelim) < 2
						continue
					end
					List closeDelim = Str.Elements(Str.Trim(openDelim[2]), '>')
					if Length(closeDelim) < 2
						continue
					end
					String email = closeDelim[1]
					if IsUndefined(Str.Locate(email, '@')) //just simple check
						continue
					end
					cc = {@cc, email}
				end
			end
			
			//dynamic		part, part1
			RecArray	attachmentsRecArray = RecArray.Create( {
					'fileName',
					'displayName',
					'encodingType',
					'mimeType',
					'stringData'
				} )
			//File	f
			//Dynamic s
			
			// Option 1: Plain text, but we lose line breaks
			// comment = $ELINK.MessageUtil.GetMessageBodyTXT(message)
			
			// Option 2: We get html body 
			message = $ELINK.MessageUtil.GetMessageBody(message) //
			// and remove all tags except <br> line breaks (second true param)
			comment = $KPOJOC.Utils.HTMLtoPlainText(message.Body, true)
			
			// Option 3: we can not convert to plain text, and send to user original html message.Body
			// message = $ELINK.MessageUtil.GetMessageBody(message)
			// comment = message.Body
			
			// build message and send
			
			//field_from, field_to
			//stepName, wfName, disposition, comment, attachmentsRecArray
			
			assoc templateData = assoc{ 
				"comment":comment,
				"stepName": currentTaskInfo[1].SubWorkTask_Title,
				"WFName": currentTaskInfo[1].SubWork_Title,
				"disposition": disposition
				
			}
			
			assoc commentsTemplateData = getCommentsTemplateMessage( prgCtx, attrCommentsTepmlate, commentsTemplateId, templateData )
			if( !commentsTemplateData.ok )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: can't build message body: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			string	subject = "WF Approval (" + wfName + ") answer from : " + stepName
			
			// get require recipients 
			
			list recipientsList
			integer tid
			for tid in crosMailingSteps
				//!!
				dynamic taskInfo = wapiCtx.LoadTaskStatus( \
					workId, \
					subWorkId, \
					tid \
				)
				assoc conComSettings = $KPOJOC.ResolutionsUtils.GetConComSettings( prgCtx )
				dynamic requiredKMGK = $kpowfextention.WFUtils.GetAttrValueByID( prgCtx, work, conComSettings.requiredKMGK_ID )
				string crStepName = taskInfo[ 1 ].SubWorkTask_Title
				if(crStepName == "NOPs KMG-K" && !requiredKMGK.data )
					continue
				end
				//
				assoc emailData = $kpowfextention.WFUtils.getStepPerformerEmailByID( prgCtx, taskInfo[1].SubWorkTask_PerformerID )
				if( emailData.ok )
					recipientsList = list.setAdd( recipientsList, emailData.data )
				end
			end
			
			if( length( recipientsList ) <= 0 )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: recipiens list is empty: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			// send
			
			assoc	config, configAssoc, sendRes
			SMTPSession	mailSession
			configAssoc.configMail = $LLAgent.Utils.ConfigLoad( prgCtx.fDBConnect.fConnection, 100 )
			config = configAssoc.configMail
			
			if ( IsDefined( config ) )
				// Create an instance of the SMTP Client
				sendRes = KERNEL::MailUtils.GetSMTPSession( prgCtx,
														config.smtpServer,
														config.smtpPort,
														config.smtpssl,
														config.smtpauth,
														config.smtpUsername,
														config.smtpPassword,
														config.smtpTimeout,
														config.SMTPHELOHostName )
				
				if ( sendRes.ok )
					mailSession = sendRes.mailSession
				else
					
					$SSCOMMON.Utils.AgentLog( str.format("Error: can't get mail session: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
					return assoc{ "ok":true, "proceed":true }
				end
			end
			sendRes = $KPONOTIFICATIONS.Utils.sendMessageWithAttachments(  prgCtx,
							mailSession,
							"kpoWFProcessor@elink.kpo.kz", // sender
							recipientsList, // recipients
							recipientsList, // toAddress
							"kpoWFProcessor@elink.kpo.kz", // fromAddress
							"kpoWFProcessor@elink.kpo.kz", // replyTo
							subject, // subject
							commentsTemplateData.data, // message
							Undefined, // bodyFileName
							"text/html", // bodyFileMime
							attachmentsRecArray,
							cc, // CC
							undefined, // Use 'BCC' as 'RCPT TO' field in order to display 'To' field properly.
			 				Undefined, // xHeaders
			 				Undefined, // forward
			 				undefined )
			if( !sendRes.ok )
				
				$SSCOMMON.Utils.AgentLog( str.format("Error: send message return (%2) %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ), sendRes.errMsg ), .fLogFile )
				return assoc{ "ok":true, "proceed":true }
			end
			
			$SSCOMMON.Utils.AgentLog( str.format("----Successfuly finished----: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
			return assoc{ "ok":true, "proceed":true }
		end
		
		function assoc getCommentsTemplateMessage( Object prgCtx, assoc attr, integer value, assoc data )
			
			string templatePath, pk = attr.CurrentPrimaryKey
			string tableName = attr.DictionaryTableName
			string sqlStr = str.format( "select [Attr_TemplatePath] from  [%1] where [%2] = %3", tableName, pk, value )
			assoc dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if!( dbRes.ok && length( dbRes.data ) > 0 )
				return assoc{"ok":false, "data":undefined, "errMsg":"Can't find comments template path."}
			end
			
			templatePath = dbRes.data[1].Attr_TemplatePath
			String templateFullPath = $Kernel.ModuleSubsystem.GetItem("kpojoc").HTMLPrefix() + 'eLinkTemplates\\' + templatePath
			if !File.Exists( templateFullPath )
				return assoc{"ok":false, "data":undefined, "errMsg":"File for comments template is not exist."}
			end
			
			string tempDir = $eLink.ConfigUtil.PREF_TEMPDIR
			assoc checkVal = $eLink.configUtil.GetTempPath( tempDir )
			
			if !( checkVal.ok)
			
				return assoc{"ok":false, "proceed":true, "errMsg":checkVal.errMsg}
			end
			
			string tempPath = checkVal.tempPath
			
			string fileSpec = Str.Format( "%1%2-%3.html", tempPath, System.ThreadID(), Date.Tick() )
			
			//	Generate the HTML file.
			dynamic result = $WebLingo.WebScript.RunFileWithArglist( templateFullPath, filespec, this, { data } )
			if ( IsError( result ) )
				return assoc{"ok":false, "data":undefined, "errMsg":error.errorToString( result ) }
			end
			string resHtml = Str.FileToString( filespec )
			File.Delete( filespec )
			
			return assoc{"ok":true, "data":resHtml, "errMsg":""}
		end
	endscript
end
