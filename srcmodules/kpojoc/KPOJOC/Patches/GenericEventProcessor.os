package KPOJOC::Patches

public object GenericEventProcessor inherits ELINK::eLinkObjects::EventProcessor::GenericEventProcessor

	/*protected*/

	override function Assoc _HTMLBody( Record event, Dynamic obj, Assoc data )

		Assoc		retVal	
		Dynamic		apiError
		Dynamic		result	
		String		errMsg	
		String		filespec

		Boolean		ok		 = TRUE
		
		//**** KPOJOC Patch start
		boolean		patchOk = false
		integer		workid, subworkid, taskid
		dynamic		messageTemplateID, attrDef
		if( isFeature( obj, 'taskStatus' ) && isDefined( obj.taskStatus ) &&
			isDefined( obj.taskStatus.subwork_subworkid ) &&
			isDefined( obj.taskStatus.subworktask_taskid ) &&
			isDefined( obj.taskStatus.work_workid )
		)
			workid = obj.taskStatus.SubWorkTask_WorkID
			subworkid = obj.taskStatus.SubWorkTask_SubWorkID
			taskid = obj.taskStatus.SubWorkTask_TaskID
			string performerName = ( isFeature(obj, 'Performer') )?obj.Performer.Name:''
			object performerPrgCtx
			if( performerName )
				assoc resPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( performerName )
				if( resPrgCtx.ok )
					performerPrgCtx = resPrgCtx.pSession
					assoc packagesData = $KPOJOC.WFUtils.GetWorkPackages( performerPrgCtx, workid, subworkid, taskid )
					if( packagesData.ok ) 
						dynamic r, values, child
						boolean attrsPacckageIsFind = false
						integer i =1
						for ( i = 1; i<=Length( packagesData.data ); i+=1 )
							r = packagesData.data[ i ]
							Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
							if ( IsDefined( dataType ) && dataType.OSName == 'WFAttributes' )
								attrsPacckageIsFind = true
								break
							end 
						end
						if( attrsPacckageIsFind )
							dynamic uData = r.USERDATA
							values = uData.Content.RootSet.ValueTemplate.Values[ 1 ]
							for child in uData.Content.RootSet.Children
								if ( child.Type == 600 && child.Name == "Message_template" )
									messageTemplateID = values.( child.ID ).Values[1]
									attrDef = child
									patchOk = true
									break
								end
							end
						end
					end
				end
			end
		end
		string templatePatchedPath = ""
		if( patchOk )
			string pk = attrDef.CurrentPrimaryKey
			string tableName = attrDef.DictionaryTableName
			string sqlStr = str.format( "select [Attr_TemplatePath] from  [%1] where [%2] = %3", tableName, pk, messageTemplateID )
			assoc dbRes = $SSCOMMON.Utils.execSQL( .fPrgCtx, this, sqlStr )
			if( dbRes.ok && length( dbRes.data ) > 0)
				templatePatchedPath = dbRes.data[1].Attr_TemplatePath
			else
				patchOk = false
			end
		end
		
		String templatePath = ._HTMLTemplate() // default
		
		if( patchOk && templatePatchedPath )
			.fTemplateHTML = templatePatchedPath
		end
		
		String kpojocTemplate = $Kernel.ModuleSubsystem.GetItem("kpojoc").HTMLPrefix() + 'eLinkTemplates\\' + .fTemplateHTML
		
		if File.Exists(kpojocTemplate)
			templatePath = kpojocTemplate
		end
		
		// Format the filepath.
		fileSpec = Str.Format( "%1%2-%3.html", .fTempPath, System.ThreadID(), Date.Tick() )
		
		//	Generate the HTML file.
		result = .fWebScript.RunFileWithArglist( templatePath, filespec, this, { event, obj, data } )
		
		//**** KPOJOC Patch end
		//	Success?
		
		if ( IsNotError( result ) )
		
			retVal.html = Str.FileToString( filespec )
		
			File.Delete( filespec )
		
		else
		
			ok = FALSE
			apiError = result
		
		end
		
		if ( IsUndefined( retVal.ok ) )
		
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
		
		end

		return retVal

	end
	
	script _CreateeMailMessage
		function Assoc _CreateeMailMessage( \
			Record		event,		\
			RecArray	Subscribers,	\
			Dynamic		obj,		\
			Assoc		data )
			
			Dynamic	apiError
			String	errMsg
			Dynamic	result
			Assoc	retVal
			
			Boolean	ok = TRUE
						
							
			result = ._HTMLBody( event, obj, data )
			
			if ( result.ok )
				
				String	html = result.html
				
		
				result = ._TextBody( event, obj, data )
				
				if ( result.ok )
					
					Assoc	message
					Record	subscriber
					
					RecArray.AddField( subscribers, 'replyTo' )
					
					
					for subscriber in subscribers
						
						subscriber.replyTo = ._ReplyTo( event, obj, data, subscriber )
					end
					
					message.subscribers = subscribers
					message.charset = ._Charset( event, obj, data )							
					message.from = ._From( event, obj, data )
					message.sender = ._Sender( event, obj, data )
					message.subject = ._Subject( event, obj, data )
					message.bodyHTML = html
					message.bodyText = result.text
					message.attachmentsFile = obj.attachments
					message.priority = ._Priority( event, obj, data )
					message.showEmailAddressesInToField = ._ShowEmailAddressesInToField()
					
					//**** KPOJOC Patch
					// add cc field
					message.cc = _getCC( event, obj, data )
					
					
					retVal.message = message
				else
					retVal = result
				end
			else
				retVal = result
			end
		
			
			if ( IsUndefined( retVal.ok ) )
				
				retVal.ok = ok
				retVal.apiError = apiError
				retVal.errMsg = errMsg
			end
			
			return retVal
			
		end
		
		function List _getCC(Record event, Dynamic obj, Assoc data)
			
			integer		workid, subworkid, taskid
			String 		ccRaw = Undefined
			
			if( isFeature( obj, 'taskStatus' ) && isDefined( obj.taskStatus ) &&
				isDefined( obj.taskStatus.subwork_subworkid ) &&
				isDefined( obj.taskStatus.subworktask_taskid ) &&
				isDefined( obj.taskStatus.work_workid )
			)
				workid = obj.taskStatus.SubWorkTask_WorkID
				subworkid = obj.taskStatus.SubWorkTask_SubWorkID
				taskid = obj.taskStatus.SubWorkTask_TaskID
				string performerName = ( isFeature(obj, 'Performer') )?obj.Performer.Name:''
				object performerPrgCtx
				if( performerName )
					assoc resPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( performerName )
					if( resPrgCtx.ok )
						performerPrgCtx = resPrgCtx.pSession
						assoc packagesData = $KPOJOC.WFUtils.GetWorkPackages( performerPrgCtx, workid, subworkid, taskid )
						if( packagesData.ok ) 
							dynamic r, values, child
							boolean attrsPacckageIsFind = false
							integer i =1
							for ( i = 1; i<=Length( packagesData.data ); i+=1 )
								r = packagesData.data[ i ]
								Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
								if ( IsDefined( dataType ) && dataType.OSName == 'WFAttributes' )
									attrsPacckageIsFind = true
									break
								end 
							end
							if( attrsPacckageIsFind )
								dynamic uData = r.USERDATA
								values = uData.Content.RootSet.ValueTemplate.Values[ 1 ]
								for child in uData.Content.RootSet.Children
									if ( child.Type == 11 && child.Name == "CC" )
										ccRaw = values.( child.ID ).Values[1]
										break
									end
								end
							end
						end
					end
				end
			end
			
			if IsDefined(ccRaw)
				// input format may be: "Blom, Edwin <BlomE@kpo.kz>; Voropaev, Mikhail <voropm@kpo.kz>; ..."
				List splitBySemicolon = Str.Elements(Str.Trim(ccRaw), ';')
				String dirtyEmail
				List retVal = {}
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
					retVal = {@retVal, email}
				end
				return retVal 
			else	
				return {}
			end
			
		end
	endscript

end

