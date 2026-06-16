package KPOFIN::HomeLLRequestHandlers

public Object OriginalDocumentsTracker inherits HOME::HomeRequestHandler::HomeTabRequestHandler::Personal::ManageTabs::Assignments
	override	Boolean	fEnabled = TRUE
	override	String	fHomeLabel = "Original Documents Assignments"
	override	Integer	fHomeOrder = 9104
	override	String	fHTMLFile = 'origDocTracker_tab.html'
	Integer fTotalAss = 0
	Integer fFilteredAss = 0

	
	override function Void HomeHeader()
		
		Assoc	a
		String	supportPrefix = .Module( 'home' ).SupportPrefix()
		
		a.HTMLFile = .Module( 'home' ).HTMLPrefix() + 'homeheader.html'
		
		a.ImageURL = supportPrefix + '28assignments.gif'
		a.ImageAlt = [Home_Label.PersonalAssignmentsAlt]
		
		a.Title1 = 'Original Documents Tracker'
		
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
		title.SetTitle1( "Original Documents Assignments" )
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
		
		Boolean		retval = false
		Dynamic	tab = .fTabs.( .fArgs.Tab )
		Object	prgCtx = .PrgSession()
		
		if ( IsDefined( tab ) )
			
			assoc	cs = $KPOFIN.Utils.getSettings( prgCtx )	
			dynamic	ts = $KPOFIN.Utils.getFCOrigDocTrackSettings( prgCtx )
			
			String query = 
				" ;with maxVer as ( " + \
				" select ID, MAX(VerNum) VerNum from LLAttrData where DefID = :A1 group by ID " + \
				" ) " + \
				" select x.*, dDep.Attr_Code as DeptCode, dDep.Attr_Department as DeptName, isnull(t.Name,'') as InitDocName, isnull(t.SubType,-1) as InitDocSubType " + \
				" from ( " + \
				"	select v.*, m.Map_InitiateCb, sw.SubWork_CustomData, " + \ 
				"		case PATINDEX('%''docid''=%', LOWER(sw.SubWork_CustomData)) " + \ 
				"			when 0 then 0 " + \ 
				"			else " + \ 
				"				CAST(SUBSTRING(sw.SubWork_CustomData, PATINDEX('%''docid''=%', LOWER(sw.SubWork_CustomData)) + 8, " + \ 
				"					PATINDEX('%[^0-9]%', SUBSTRING(sw.SubWork_CustomData, PATINDEX('%''docid''=%', LOWER(sw.SubWork_CustomData)) + 8, 500)) - 1 " + \
				"				) as int) " + \ 
				"		end as InitDocId " + \
				"	from Todo v " + \ 
				"	join (	select distinct t.Work_WorkID, t.SubWork_SubWorkID, t.SubWorkTask_TaskID " + \ 
				"			from Todo t " + \ 
				"			join KUAFRightsListNew k on t.SubWorkTask_PerformerID = k.RLRightID " + \ 
				"			where k.RLID=:A2 ) j " + \
				"		on v.Work_WorkID = j.Work_WorkID and v.SubWork_SubWorkID = j.SubWork_SubWorkID and v.SubWorkTask_TaskID = j.SubWorkTask_TaskID " + \
				"	join WSubWork sw on sw.SubWork_SubWorkID = v.SubWork_SubWorkID " + \
				"	join WMap m on m.Map_MapID = sw.SubWork_MapID " + \
				"	where m.Map_MapObjID = :A3 " + \
				"		and case isnull( :A4 ,'') when '' then 1 else case when LOWER(SubWorkTask_Title) like LOWER( :A5 ) then 1 else 0 end end = 1 " + \
				" ) x " + \
				" left join maxVer mv on mv.ID = x.InitDocId " + \
				" left join LLAttrData aDep on aDep.ID=mv.ID and aDep.VerNum = mv.VerNum and aDep.DefID = :A6 and aDep.AttrID = :A7 " + \
				" left join KPO_FIN_InvoiceDepartments dDep on dDep.Attr_RecordID = aDep.ValInt " + \
				" left join DTreeCore t on t.DataID = InitDocId and t.Deleted = 0 " + \
				" where case isnull( :A8 ,'') when '' then 1 else case when LOWER(dDep.Attr_Code) like LOWER( :A9 ) then 1 else 0 end end = 1 " + \
				" and case isnull( :A10 ,'') when '' then 1 else case when LOWER(dDep.Attr_Department) like LOWER( :A11 ) then 1 else 0 end end = 1 " + \
				" and case isnull( :A12 ,'') when '' then 1 else case when LOWER(t.Name) like LOWER( :A13 ) then 1 else 0 end end = 1 " + \
				" and case isnull( :A14 ,'') when '' then 1 else case when LOWER(Map_InitiateCb) like LOWER( :A15 ) then 1 else 0 end end = 1 "
			 		
			string filterName = "", filterDeptCode = "", filterDeptName = "", filterLocation = "", filterDocs = ""
			
			if IsFeature(.fArgs, "FilterName")
				filterName = str.Format("%%%1%%", .fArgs.FilterName)
			end
			
			if IsFeature(.fArgs, "FilterDeptCode")
				filterDeptCode = str.Format("%%%1%%", .fArgs.FilterDeptCode)
			end
			
			if IsFeature(.fArgs, "FilterDeptName")
				filterDeptName = str.Format("%%%1%%", .fArgs.FilterDeptName)
			end	
			
			if IsFeature(.fArgs, "FilterLocation")
				filterLocation = str.Format("%%%1%%", .fArgs.FilterLocation)
			end	
			
			if IsFeature(.fArgs, "FilterDocuments")
				filterDocs = str.Format("%%%1%%", .fArgs.FilterDocuments)
			end
			
			List params = {
				cs.FinanceInvoicesCategoryID, 	// invoice category id 
				prgCtx.fUserID,					// user id
				ts.FCOrigDocTrackMapID,			// tracker map id	
				filterName,						// filter name
				filterName,						// filter name
				cs.FinanceInvoicesCategoryID, 	// invoice category id 
				cs.DepartmentCodeAttributeID,	// dept attr id
				filterDeptCode,					// filter dept code
				filterDeptCode,					// filter dept code
				filterDeptName,					// filter dept name
				filterDeptName,					// filter dept code
				filterLocation,					// filter location
				filterLocation,					// filter location
				filterDocs,						// filter docs
				filterDocs						// filter docs
				}
				
			Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false, params )
			
			if ( IsError( res ) || IsUndefined( res ))
				return false
			end
				
			RecArray tasksODT = RecArray.Create({@RecArray.FieldNames(res.data),"Permissions", "Subtype", "DateAssigned","DateDue_color", "CreatedBy", "_CreatedBy_Name", "KeySig", "Name",  "OpenInSmartUI", "initDoc","documents", "GIF"})
			
			Record rec
			Object		wapiPkg = $WFMain.WAPIPkg
			RecArray 	rightsRecords = $WFMain.WAPIPkg.GetRightsOfCurrentLoggedinUserRecArray(prgCtx, CAPI.PROXY_WAPI )
			List		rightsList = RecArray.ColumnToList( rightsRecords, "ID" )
			Integer permissions, subtype, createdBy
			Date dateAssigned
			String dateDue_color, createdBy_Name, name
			
			// Assoc customData
			List initCb, keySig
			// DAPINODE initNode
			String docs		
			Dynamic i1, i2
			Boolean openInSmartUI = FALSE
			
			for rec in res.data
				
				Assoc initDoc
				
				.fTotalAss+=1
				
				permissions 	= wapiPkg.GetWFPermissions( prgCtx, rec, rightsList )
				subtype 		= $TypeWFInbox
				dateAssigned 	= rec.SubWorkTask_DateReady
				dateDue_color 	= "#000000"
				createdBy 		= rec.Work_Owner
				createdBy_Name 	= $LLIAPI.UsersPkg.UserDisplayNameGet( .fPrgCtx, rec.Work_OwnerID )
				keySig 			= { rec.Work_WorkID, rec.SubWork_SubWorkID, rec.SubWorkTask_TaskID }
				name 			= rec.SUBWORKTASK_TITLE
												
				initDoc.SubType = rec.InitDocSubType
				initDoc.Name = rec.InitDocName
				initDoc.dataID = rec.InitDocId
				
				if IsFeature(.fArgs, "FilterUser") && IsUndefined(Str.LocateI(createdBy_Name, .fArgs.FilterUser))
					continue
				end
				
				// Location
				/*customData = Str.StringToValue( rec.SubWork_CustomData )
				initNode =  DAPI.GetNodeByID( prgCtx.DSession().fSession, customData.wfinitiation.DocId)
				if !IsError(initNode)
					initDoc = $WebNode.WebNodeUtils.NodeToWebNode( initNode )
				end
				
				if IsDefined(initDoc) && IsFeature(.fArgs, "FilterLocation") && IsUndefined(Str.LocateI(initDoc.Name, .fArgs.FilterLocation))
					continue
				end*/
					
				
				docs = ""
				// Documents
				
				initCb  = Str.StringToValue( rec.Map_InitiateCb )
				
				for i1 in initCb[1][2][2]
					if i1.subtype == 3
						Integer docAttrID
						for i2 in i1.USERDATA.Content.RootSet.Children
							if i2.DisplayName == 'Documents'
								docAttrID = i2.ID
							end
						end
						
						docs = i1.USERDATA.Content.RootSet.ValueTemplate.Values[1].(docAttrID).Values[1]
					end
				end
				
				if IsFeature(.fArgs, "FilterDocuments") && IsUndefined(Str.LocateI(docs, .fArgs.FilterDocuments))
					continue
				end
				
				RecArray.AddRecord( tasksODT, {	@RecArray.GetRecord(rec),
												permissions,
												subtype,
												dateAssigned,
												dateDue_color,
												createdBy,
												createdBy_Name,
												keySig,
												name,
												openInSmartUI,
												initDoc,
												docs,
												UNDEFINED
												
												} )
				
			end
			
			.fFilteredAss = length(tasksODT)
			.fContents = tasksODT
			
			.ManageUpdateContents()
		else
			.fError = [HOME_ERRMSG.SpecifiedTabDoesNotExi]
		end
		
		return retval
	end
end
