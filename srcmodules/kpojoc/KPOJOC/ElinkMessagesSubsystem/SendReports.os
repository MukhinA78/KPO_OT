package KPOJOC::ElinkMessagesSubsystem

public object SendReports inherits KPOWFEXTENTION::ElinkMessagesSubsystem::PostReceiveMessage
	
	override	Boolean	fEnabled = true
	override	String	fLogFile = "C:\OPENTEXT\logs\agents\JOC_Resolution_getReports.log"
	
	function void _test()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc message = assoc{}
		message.header = assoc{}
		message.header.('to') = "<concom_reports@elinktest.kpo.kz>"
		message.header.('from') = "<mukhial@kpo.kz>"
		Assoc res = .Execute(prgCtx, message)
		echo(res)
	end
	override function Assoc Execute( Object prgCtx, assoc message )
		
		$SSCOMMON.Utils.AgentLog( str.format("----start----: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
		string field_to = message.header.('to'),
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
		assoc jocSettings = $Kpojoc.ResolutionsUtils.getResolutionsSettings( prgCtx )
		assoc conComSettings = $Kpojoc.ResolutionsUtils.GetConComSettings( prgCtx )
		assoc opComSettings = $Kpojoc.ResolutionsUtils.GetOpComSettings( prgCtx )
		assoc commonSettings = $Kpojoc.ResolutionsUtils.getCommonSettings( prgCtx )
		boolean proceed = true	
		if( ( isError( jocSettings ) || !isFeature( jocSettings, "reportsEmailAliace" ) || !jocSettings.reportsEmailAliace ) ||
			( isError( conComSettings ) || !isFeature( conComSettings, "reportsEmailAliace" ) || !conComSettings.reportsEmailAliace ) ||
			( isError( opComSettings ) || !isFeature( opComSettings, "reportsEmailAliace" ) || !opComSettings.reportsEmailAliace )
		)
			return assoc{ "ok":true, "proceed":true }
		end
		
		if!( ( Str.Lower( details_to[1] ) == Str.Lower( jocSettings.reportsEmailAliace ) ) ||
			( Str.Lower( details_to[1] ) == Str.Lower( conComSettings.reportsEmailAliace ) ) ||
			( Str.Lower( details_to[1] ) == Str.Lower( opComSettings.reportsEmailAliace ) ) 
		)
			$SSCOMMON.Utils.AgentLog( str.format("Error: message is not joc reports: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
			return assoc{ "ok":true, "proceed":true }
		else
			proceed = false
		end
		
		string currentWF
		if( Str.Lower( details_to[1] ) == Str.Lower( jocSettings.reportsEmailAliace ) )
			currentWF ="joc"
		end
		if( Str.Lower( details_to[1] ) == Str.Lower( conComSettings.reportsEmailAliace ) )
			currentWF ="conCom"
		end
		if( Str.Lower( details_to[1] ) == Str.Lower( opComSettings.reportsEmailAliace ) )
			currentWF ="opCom"
		end
		boolean go = false
		dynamic el
		list availableEmails = Str.Elements(commonSettings.availableEmails,str.EOL()) 
		//field_from
		for el in availableEmails
			if( Str.Locate( str.lower( field_from ), str.lower( el ) ) > 0 )
				go = true
				break
			end
		end
		
		string	errMsg
		assoc	requestData = assoc{"year":undefined, "status":undefined}
		assoc res, messageData = assoc{"ok":false}
		if( go )
			Dynamic dbRes
			string status, sqlStr, rData = '{}'
			integer year, yearID, StatusID, docTypeID
			
			if( currentWF == "joc")
				sqlStr = "select [Attr_RecordID] from [KPO_JOC_Resolution_Document_Types] where [Attr_DocumentType]=N'JOC Resolution'"
				dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
				if(dbRes.ok && length( dbRes.data ) > 0 )
					docTypeID = dbRes.data[1].Attr_RecordID
					rData = str.format( '{"Document Type":"%1"}', docTypeID )
				end
			end
			if( length( details_to ) == 2 )
				if( Type( Str.StringToValue( details_to[2] ) ) == IntegerType )
					//year
					year = Str.StringToValue( details_to[2] )
					if( currentWF == "joc")
						sqlStr = str.format( "select [Attr_RecordID] from [KPO_JOC_Resolution_Years] where [Attr_Year]=N'%1'", year )
					elseif( currentWF == "conCom")
						sqlStr = str.format( "select [Attr_RecordID] from [KPO_ConCom_Years] where [Attr_Year]=N'%1'", year )
					elseif( currentWF == "opCom")
						sqlStr = str.format( "select [Attr_RecordID] from [KPO_OpCom_Years] where [Attr_Year]=N'%1'", year )
					end
					dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
					if(dbRes.ok && length( dbRes.data ) > 0 )
						yearID = dbRes.data[1].Attr_RecordID
					end
					if( yearID )
						if( currentWF == "joc")
							rData = str.format( '{"Document Type":"%1", "Year":"%2"}', docTypeID, yearID )
						elseif( currentWF == "conCom")
							rData = str.format( '{"Year":"%1"}', yearID )
						elseif( currentWF == "opCom")
							rData = str.format( '{"Year":"%1"}', yearID )
						end
						requestData.year = year
					else
						errMsg = "Request contain incorrect data. Check and try again."
					end
				else
					//Status
					status = details_to[2]//KPO_ConCom_Statuses
					
					if( currentWF == "joc")
						sqlStr = str.format( "select [Attr_RecordID] from [KPO_JOC_Resolution_Statuses] where lower([Attr_Status])=N'%1'", str.lower(status) )
					elseif( currentWF == "conCom")
						sqlStr = str.format( "select [Attr_RecordID] from [KPO_ConCom_Statuses] where lower([Attr_Status])=N'%1'", str.lower(status) )
					elseif( currentWF == "opCom")
						sqlStr = str.format( "select [Attr_RecordID] from [KPO_OpCom_Statuses] where lower([Attr_Status])=N'%1'", str.lower(status) )
					end
					dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
					if( dbRes.ok && length( dbRes.data ) > 0 )
						StatusID = dbRes.data[1].Attr_RecordID
					end
					if( StatusID )
							
						if( currentWF == "joc")
							rData = str.format( '{"Document Type":"%1", "Status":"%2"}', docTypeID, StatusID )
						elseif( currentWF == "conCom")
							rData = str.format( '{"Status":"%1"}', StatusID )
						elseif( currentWF == "opCom")
							rData = str.format( '{"Status":"%1"}', StatusID )
						end
						requestData.status = status
					else
						errMsg = "Request contain incorrect data. Check and try again."
					end
				end
			elseif( length( details_to ) == 3 )
				year = Str.StringToValue( details_to[3] )
					
				if( currentWF == "joc")
					sqlStr = str.format( "select [Attr_RecordID] from [KPO_JOC_Resolution_Years] where [Attr_Year]=N'%1'", year )
				elseif( currentWF == "conCom")
					sqlStr = str.format( "select [Attr_RecordID] from [KPO_ConCom_Years] where [Attr_Year]=N'%1'", year )
				elseif( currentWF == "opCom")
					sqlStr = str.format( "select [Attr_RecordID] from [KPO_OpCom_Years] where [Attr_Year]=N'%1'", year )
				end
				dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
				if(dbRes.ok && length( dbRes.data ) > 0 )
					yearID = dbRes.data[1].Attr_RecordID
				end
				status = details_to[2]
				if( currentWF == "joc")
					sqlStr = str.format( "select [Attr_RecordID] from [KPO_JOC_Resolution_Statuses] where lower([Attr_Status])=N'%1'", str.lower(status) )
				elseif( currentWF == "conCom")
					sqlStr = str.format( "select [Attr_RecordID] from [KPO_ConCom_Statuses] where lower([Attr_Status])=N'%1'", str.lower(status) )
				elseif( currentWF == "opCom")
					sqlStr = str.format( "select [Attr_RecordID] from [KPO_OpCom_Statuses] where lower([Attr_Status])=N'%1'", str.lower(status) )
				end
				dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
				if( dbRes.ok && length( dbRes.data ) > 0 )
					StatusID = dbRes.data[1].Attr_RecordID
				end
				if( StatusID && yearID ) 
					
					if( currentWF == "joc")
						rData = str.format( '{"Document Type":"%1", "Status":"%2", "Year":"%3"}', docTypeID, StatusID, yearID )
					elseif( currentWF == "conCom")
						rData = str.format( '{"Status":"%1", "Year":"%2"}', StatusID, yearID )
					elseif( currentWF == "opCom")
						rData = str.format( '{"Status":"%1", "Year":"%2"}', StatusID, yearID )
					end
					requestData.year = year
					requestData.status = status
				else
					errMsg = "Request contain incorrect data. Check and try again."
				end
			end
			Record request
			if( currentWF == "joc")
				request = Assoc.ToRecord( Assoc{	
					"configID":str.string( jocSettings.reportsConfigID ),
					"nodeLocation":str.string( jocSettings.tempForDraftFolderID ),
					"rData":rData } )
			elseif( currentWF == "conCom")
				request = Assoc.ToRecord( Assoc{	
					"configID":str.string( conComSettings.reportsConfigID ),
					"nodeLocation":str.string( conComSettings.tempForDraftFolderID ),
					"rData":rData } )
			elseif( currentWF == "opCom")
				request = Assoc.ToRecord( Assoc{	
					"configID":str.string( opComSettings.reportsConfigID ),
					"nodeLocation":str.string( opComSettings.tempForDraftFolderID ),
					"rData":rData } )
			end
			
			Object rh = OS.NewTemp( KPOINTEGRATIONS::LLRequestHandlers::getJOCMultiReportData )
			res = rh.getData( request, "---url---", prgCtx )
			if( !res.ok )
				return undefined
			end
			if( currentWF == "joc")
				messageData = .getMessage( prgCtx, jocSettings.reportsTemplatePath, assoc{"data":res.data, "requestData":requestData } )
			elseif( currentWF == "conCom")
				messageData = .getMessage( prgCtx, conComSettings.reportsTemplatePath, assoc{"data":res.data, "requestData":requestData } )
			elseif( currentWF == "opCom")
				messageData = .getMessage( prgCtx, opComSettings.reportsTemplatePath, assoc{"data":res.data, "requestData":requestData } )
			end
			
		else
			if( currentWF == "joc")
				errMsg = "Dear user,<br>"
				errMsg += "<br>"
				errMsg += "You are not authorized to receive the requested information.<br>"
				errMsg += "Please refer to JOC Secretariat team at JOCSec@kpo.kz"
			elseif( currentWF == "conCom")
				errMsg = "Dear user,<br>"
				errMsg += "<br>"
				errMsg += "You are not authorized to receive the requested information.<br>"
				errMsg += "Please refer to Corporate Governance Controllership"
			elseif( currentWF == "opCom")
				errMsg = "Dear user,<br>"
				errMsg += "<br>"
				errMsg += "You are not authorized to receive the requested information.<br>"
				errMsg += "Please refer to Corporate Governance Controllership"
			end
			
		end
		
		string messageTxt
		
		if( messageData.ok && ( isUndefined( errMsg ) || errMsg == '' ) )
			messageTxt = messageData.data
		else
			messageTxt = errMsg
		end
		
		
		if( currentWF == "joc")
			$KPONOTIFICATIONS.Utils.sendMessage( prgCtx, \
				{field_from}, \
				{}, \
				"kpoWFProcessor@kpo.kz", \
				messageTxt, \
				"JOC Resolutions report" )
		elseif( currentWF == "conCom")
			$KPONOTIFICATIONS.Utils.sendMessage( prgCtx, \
				{field_from}, \
				{}, \
				"kpoWFProcessor@kpo.kz", \
				messageTxt, \
				"ConCom approvals report" )
		elseif( currentWF == "opCom")
			$KPONOTIFICATIONS.Utils.sendMessage( prgCtx, \
				{field_from}, \
				{}, \
				"kpoWFProcessor@kpo.kz", \
				messageTxt, \
				"OpCom approvals report" )
		end
		$SSCOMMON.Utils.AgentLog( str.format("----Successfuly finished----: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" )), .fLogFile )
		return assoc{ "ok":true, "proceed":proceed }
	end
	
	function assoc getMessage( Object prgCtx, string templatePath, assoc data )
		
		String templateFullPath = $Kernel.ModuleSubsystem.GetItem("kpojoc").HTMLPrefix() + 'eLinkTemplates\\' + templatePath
		if !File.Exists( templateFullPath )
			return assoc{"ok":false, "data":undefined, "errMsg":"File for comments template is not exist."}
		end
		
		string tempDir = $eLink.ConfigUtil.PREF_TEMPDIR
		assoc checkVal = $eLink.configUtil.GetTempPath( tempDir )
		
		if !( checkVal.ok)
			
			return assoc{"ok":false, "data":undefined, "errMsg":checkVal.errMsg}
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
end
