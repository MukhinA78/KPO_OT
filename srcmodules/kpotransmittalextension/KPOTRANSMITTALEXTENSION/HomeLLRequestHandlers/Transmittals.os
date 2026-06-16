package KPOTRANSMITTALEXTENSION::HomeLLRequestHandlers

public object Transmittals inherits HOME::HomeRequestHandler::HomeTabRequestHandler::Personal::ManageTabs::Assignments
	override	Boolean	fEnabled = TRUE
	override	String	fHomeLabel = [TRANSMITTALEXTENSION_HTMLLABEL.Transmittals]
	override	Integer	fHomeOrder = 9103
	override	String	fHTMLFile = 'transmittal_tab.html'
	
	override function Void HomeHeader()
		
		Assoc	a
		String	supportPrefix = .Module( 'home' ).SupportPrefix()
		
		a.HTMLFile = .Module( 'home' ).HTMLPrefix() + 'homeheader.html'
		
		a.ImageURL = supportPrefix + '28assignments.gif'
		a.ImageAlt = [Home_Label.PersonalAssignmentsAlt]
		
		a.Title1 = 'My transmittals'
		
		a.bgImage = supportPrefix + "assignmentheader.gif"
		
		a.noTicker = TRUE
		
		a.search = Assoc.CreateAssoc()
		a.search.fromHere = FALSE
		
		a.Tabs = $Home.HomeUtils.Get( .URL(), .fHomeArea, .fHomeLabel )
		
		.fHomeHeader = a
	end
	
	override function SubclassExecuteComponents()
		Object	title = .fGUIComponents.title
		Object	pageManager = .GetPageManager()
		Object	livelink = .fGUIComponents.livelink
		String	supportPrefix = .Module( 'transmittal' ).SupportPrefix()
		
			
		title.SetPictogram(  supportPrefix + '16transmittallist_large.gif' )
		title.SetPictogramAlt( [Home_Label.PersonalHomeAltImage] )
		title.SetTitle1( [TRANSMITTALEXTENSION_HTMLLABEL.MyTransmittals] )
		//title.SetBGImage( supportPrefix + "assignmentheader.gif"  )
		
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		
		pageManager.SetContentComponents( { livelink } )
		pageManager.SetTitleString( Str.Format( [Home_HTMLLabel.Manage1], [Home_Label.Tasks] ) )
		
		if RecArray.IsColumn( .fArgs, "refreshButtonBar" )
			pageManager.SetOnLoadScript( "refreshButtonBar();" )
		else
			pageManager.SetOnLoadScript( "resetPopup();" )
		end
	end
	
	override function Boolean ManageSelect()

		Dynamic		tab = .fTabs.( .fArgs.Tab )
		Boolean		retval = TRUE
		Assoc		retStatus
		
		if ( IsDefined( tab ) )
			
			retStatus = $Home.TabsUtil.ManageTasks( .fPrgCtx, tab )
			
			if retStatus.OK
				Record rec
				RecArray transmittalsOnly = RecArray.Create({@RecArray.FieldNames(retStatus.Result),"transmittaldocuments"})
				RecArray transmittaldocuments
				for rec in retStatus.Result
					transmittaldocuments = Undefined
					if rec.SUBTYPE == 31402
						transmittaldocuments = .getTransmittalDocuments(.fPrgCtx, rec)
						RecArray.AddRecord( transmittalsOnly, {@RecArray.GetRecord(rec), transmittaldocuments} )
					end
				end
				
				//.fContents = retStatus.Result
				.fContents = transmittalsOnly
				
				// justify and update the contents	
				.ManageUpdateContents()
			else
				
				.fError = retStatus.ErrMsg
			end
		else
			
			.fError = [HOME_ERRMSG.SpecifiedTabDoesNotExist]
		end
		
		return retval
	end
	
	function RecArray getTransmittalDocuments(Object prgCtx, Record taskRec)
		Dynamic settings = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
		if !IsFeature(settings, "Descriptions") || length(settings.Descriptions) < 2
			return Undefined
		end
		Dynamic descriptionsSettings = Str.StringToValue(settings.Descriptions)
		if Type(descriptionsSettings) != Assoc.AssocType
			return Undefined
		end
		DAPINODE taskNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, taskRec.DataID )
		if IsError(taskNode)
			return Undefined
		end
		List reviewDocs = {}
		Assoc reviewDoc
		for reviewDoc in taskNode.pExtendedData.reviewDocs
			reviewDocs = {@reviewDocs, reviewDoc.Name}
		end
		
		String query = 'generation.ParentID=:A1 AND generation.SubType=:A2 AND a.DataID = generation.OriginDataID'
		List args = { taskNode.pExtendedData.FolderID, $TypeGeneration }
		String tableName = 'DTree generation, DTree'
		List columnNames = { 'a.DataID', \
						'a.SubType', \
						'a.PermID', \
						'a.ModifyDate', \
						'a.Name', \
						'generation.DataID generationID', \
						'generation.ExAtt1', \
						'generation.VersionNum', \
						'generation.Major', \
						'generation.Minor' }
						
		Dynamic status = $LLIAPI.NodeUtil.ListNodes( prgCtx, query, args, tableName, columnNames )
		
		if IsError(status) || !status.ok
			return Undefined
			//[Task_ErrMsg.CouldNotAccessTaskSubTasksOrAttachmentsItems]
		end
		
		RecArray transmittaldocuments = status.Contents
			
		if length(transmittaldocuments) > 0
			DAPINODE docNode
			RecArray.AddField( transmittalDocuments, { 'MimeType', 'DisplayVersion', 'DataSize', 'forReview', 'Description' } )
			Record rec
			for rec in transmittaldocuments
				
				// Workaround for major/minor documents
				if ( IsUndefined( rec.Major ) )
					rec.Major = 0
				end
				
				Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( rec.SubType )
				status = DAPI.GetNodeByID( prgCtx.DSession().fSession, rec.DataID )
				if IsError(status)
					break
				end
				docNode = status
				if docNode.pName in reviewDocs
					rec.forReview = true
				else
					rec.forReview = false
				end
				Object	documentType = $Transmittal.DocumentTypeSubsystem.GetItemBySubType( docNode.pSubType )
				status = documentType.GetDisplayVersion( docNode, rec )
				if ( status.OK )
					rec.DisplayVersion = status.DisplayVersion
				end
				
				status = llnode.NodeCategoriesGet(docNode)
				if ( status.OK && isDefined( status.AttrData.fData ) && Type( status.AttrData.fData ) == Assoc.AssocType && length( assoc.keys( status.AttrData.fData ) ) > 0 )
					Integer category = Assoc.Keys(status.AttrData.fData)[1][1]
					List titleAttrs = Undefined
					titleAttrs = descriptionsSettings.(category)
					if IsUndefined(titleAttrs) or length(titleAttrs) == 0
						rec.Description = Str.Format("Cannot get Descriptions settings for category %1", category)
						continue
					end
					Assoc catValues = $SSCOMMON.Utils.GetAttrValues(status.AttrData, category)
					String titleEng
					String titleRus
					if length(titleAttrs) > 0
						titleEng = catValues.(titleAttrs[1])[1]
					end
					if length(titleAttrs) > 1
						titleRus = catValues.(titleAttrs[2])[1]
					end
					
					rec.Description = ''
					if IsDefined(titleEng)
						rec.Description =  titleEng
						if IsDefined(titleRus) && titleRus != ''
							rec.Description += " / " + titleRus
						end
					else
						if IsDefined(titleRus)
							rec.Description = titleRus
						end
					end
				else
					rec.Description = Str.Format("Cannot get category of node %1", docNode.pID)
				end
				
			end
		end
		return transmittaldocuments
	end
end
