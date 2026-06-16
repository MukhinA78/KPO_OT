package KPOWFEXTENTION::WFEventScripts

public object SendMessageToPerformer inherits KPOWFEXTENTION::WFEventScripts::EventScripts
	public		String	fKPO_SendMessageToPerformer = 'KPO: Send Message To Performer + Add params'
	override	Boolean	fEnabled = true
	public 		String fAdditionalParams
	
	public Script KPO_SendMessageToPerformer
		function assoc KPO_SendMessageToPerformer( \ 
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession()
			//Object	dapiCtx	= prgCtx.DSession()
			//DAPISESSION dSession = prgCtx.DapiSess()
			
			//assoc taskInfo = $WFMain.WAPIPkg.LoadTaskInfo(  prgCtx, workID, subWorkID, taskID )
			
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
									WorkID, \
									SubWorkID, \
									TaskID )
			if length(taskInfo) < 1
				return assoc{"ok":false, "errMsg":Str.Format("Can't get taskInfo. KPO_SendMessageToPerformer: workID = %1, taskID = %2", workID, taskID)}
			end
			
			Assoc additionalParams
			String emailTemplate
			List cc = {}
			// check additionalParams and fill emailTemplate
			if IsDefined(.fAdditionalParams)
				if Type(Str.StringToValue(.fAdditionalParams)) == Assoc.AssocType
					additionalParams = Str.StringToValue(.fAdditionalParams)
					if IsFeature(additionalParams, "EmailTemplate")
						emailTemplate = additionalParams.EmailTemplate
						if IsFeature(additionalParams, 'cc') && Type(additionalParams.cc) == ListType
							cc = additionalParams.cc
						end
					else
						return assoc{"ok":false, "errMsg":Str.Format("Step '%1': Can't sent notification to performer. Not found email template. Additional params do not contain EmailTemplate.", taskInfo[1].SubWorkTask_Title)}
					end
				else
					return assoc{"ok":false, "errMsg": Str.Format("Step '%1': Can't sent notification to performer. Not found email template. Can't convert additional params.", taskInfo[1].SubWorkTask_Title) }
				end
			else
				return assoc{"ok":false, "errMsg": Str.Format("Step '%1': Can't sent notification to performer. Not found email template. Not defined additional params", taskInfo[1].SubWorkTask_Title) }
			end
			
			String sqlGetTemplateBody = 	"select Subject, Message from SSEmailTemplates WHERE TemplateID = :A1"
			Dynamic resTemplateBody = $SSCommon.Utils.execSQL(prgCtx, this, sqlGetTemplateBody, FALSE, {emailTemplate})
			String	messageSubject, messageBody
			
			if resTemplateBody.ok && length(resTemplateBody.data) > 0
				messageSubject = resTemplateBody.data[1].Subject
				messageBody = resTemplateBody.data[1].Message
			else 
				return assoc{"ok":false, "errMsg": Str.Format("Step '%1': Can't sent notification to performer. Not found email template %1", emailTemplate) }
			end
			
			Assoc repTags = assoc{}
			string url = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined ) 
			
			repTags.( 'TaskLink' ) = "<a href=""" + url + Str.Format("/OTCS/livelink.exe?func=work.EditTaskHeader&workid=%1&subworkid=%2&taskid=%3", WorkID, SubWorkID, TaskID) + "&nexturl=%2Fotcs%2Fcs%2Eexe%3Ffunc%3DPersonal%2EAssignments" + """>" + taskInfo[1].SubWorkTask_Title + "</a>"
			repTags.( 'WFComments' ) = ""
			recarray	WFCommentsData = RecArray.Create( { "Performer", "Comment", "StepName", "DateSaved" } )
			
			
			Integer _performerID = taskInfo[1].SubWorkTask_PerformerID
			RecArray _performerRec = UAPI.getByID( prgCtx.uSession().fSession, _performerID )
			assoc		resPrgCtx, packagesData
			Dynamic r, performerPrgCtx
			if( length( _performerRec ) <= 0 )
				return assoc{"ok":false, "errMsg":Str.Format("Can't find performer for step '%1'", taskInfo[1].SubWorkTask_Title)}
			end
			String performerName = _performerRec[ 1 ].Name
			resPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( performerName )
			if( resPrgCtx.ok )
				performerPrgCtx = resPrgCtx.pSession
			else
				return assoc{"ok":false, "errMsg":"Can't get performer session."}
			end
			packagesData = $KPOJOC.WFUtils.GetWorkPackages( performerPrgCtx, WorkID, SubWorkID, TaskID )
			if( !packagesData.ok ) 
				return assoc{"ok":false, "errMsg":Str.Format("Can't find work packages for step '%1'", taskInfo[1].SubWorkTask_Title)}
			end
			
			integer k =1
			for ( k = 1; k<=Length( packagesData.data ); k+=1 )
				r = packagesData.data[ k ]
				Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
				
				if ( IsDefined( dataType ) && dataType.OSName == 'WFComments' )
					recarray allComments = ( length( r.USERDATA ) > 1 ) ? r.USERDATA[2] : RecArray.Create( {} )
					dynamic c
					for c in allComments 
						RecArray.AddRecord( WFCommentsData, {c.USERNAME, c.COMMENTS, c.STEPNAME, c.DATESAVED } ) 
					end
				end
			end		
			
			
			if( length( WFCommentsData ) > 0 )
				RecArray.Sort(WFCommentsData, 'DateSaved')
				dynamic _c
				string commentsTbl ="</br><table cellpadding='0' cellspacing='0' border='0' width='100%' style='border-collapse: collapse;'>"
				for _c in WFCommentsData
					commentsTbl += "<tr style='border-bottom: 1px solid gray;'>"
					commentsTbl += "<td>"
					commentsTbl += Date.DateToString(_c.DateSaved, "%d.%m.%Y %H:%M:%S")
					commentsTbl += "</td>"
					commentsTbl += "<td>"
					commentsTbl += _c.StepName
					commentsTbl += "</td>"
					commentsTbl += "<td>"
					commentsTbl += _c.Performer
					commentsTbl += "</td>"
					commentsTbl += "<td>"
					commentsTbl += _c.Comment
					commentsTbl += "</td>"
					commentsTbl += "</tr>"
				end
				commentsTbl += "</table></br>"
				repTags.( 'WFComments' ) = commentsTbl
			end
			
			messageBody = $KPONOTIFICATIONS.Utils.ReplaceTags( messageBody, repTags )
			messageSubject = $KPONOTIFICATIONS.Utils.ReplaceTags( messageSubject, repTags )
			
			Assoc sendRes = Assoc{"ok":true}
			
			sendRes = $KPONOTIFICATIONS.Utils.sendMessage( \
									prgCtx, \
									{_performerRec[ 1 ].MailAddress}, \ // List	to
									cc, \				// List	cc
									"notifyAgent@kpo.kz", \//from
									messageBody, \
									messageSubject )
			
			return sendRes
		end
	endscript
end
