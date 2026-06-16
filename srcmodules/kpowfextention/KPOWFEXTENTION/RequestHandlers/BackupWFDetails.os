package KPOWFEXTENTION::RequestHandlers

public Object BackupWFDetails inherits KPOWFEXTENTION::RequestHandlers::RequestHandler
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { \
		{ 'workID', IntegerType, 'workID', FALSE }
	}
	override	Dynamic	fHTMLFile = "BackupWFDetails.html"
	public 		Dynamic fData
	
	/*
	 * This is the method subclasses implement to provide their functionality.
	 *
	 * @param {Dynamic} ctxIn 
	 * @param {Dynamic} ctxOut 
	 * @param {Record} request 
	 *
	 * @return {Dynamic} Undefined 
	 */
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		Object		prgCtx		 = .PrgSession()
		
		string query = Str.Format("select wwork.Work_WorkID as WorkID, wwork.Work_DateInitiated as DateInitiated, init.UserID as initiatedUserID, " +
				" kInitUser.FirstName + ' ' + kInitUser.LastName as initiatedUserName, init.NodeID, subw.SubWork_Title as Title, " +
				" init.DeletedDate, init.DeletedUserID, kDeletedUser.FirstName + ' ' + kDeletedUser.LastName as deletedUserName, " +
				" LastStatus = CASE wwork.Work_Status " +
				" WHEN -3 THEN 'archived' " +
				" WHEN -2 THEN 'stopped' " +
				" WHEN -1 THEN 'done (All steps completed)' " +
				" WHEN 1 THEN 'suspended (Workflow has been suspended by a user)' " +
				" WHEN 2 THEN 'executing (Workflow is in progress)' " +
				" end, " +
				" init.AdditionalInfo " +
				" from KPO_WWork wwork " +
				" inner join KPO_InitiateWF_Data init on init.WorkID = wwork.Work_WorkID and init.DeletedDate is not null " +
				" inner join KPO_WSubWork subw on subw.SubWork_WorkID = wwork.Work_WorkID " +
				" left join KUAF kInitUser on kInitUser.ID = init.UserID " +
				" left join KUAF kDeletedUser on kDeletedUser.ID = init.DeletedUserID " +
				" where init.WorkID = %1", .fArgs.workID)
		
		Dynamic dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !dbRes.ok )
			.fError = dbRes.errMsg
			return undefined
		end
		
		if length( dbRes.data ) == 0 
			.fError = Str.Format("No data with WorkID = %1", .fArgs.workID)
			return undefined
		end
		.fData = Assoc.FromRecord(dbRes.data[1])
		
		// steps
		query = Str.Format("select swt.SubWorkTask_Title as Title, swt.SubWorkTask_DateReady as DateReady, swt.SubWorkTask_DateDone as DateDone,  " +
				" Performer = case k.Type " +
				" WHEN 1 THEN k.Name " +
				" else k.FirstName + ' ' + k.LastName " +
				" end, " +
				" wc.comments, " + 
				" dp.WF_Value as Disposition " + 
				" from KPO_WSubWorkTask swt " +
				" inner join KUAF k on k.ID = swt.SubWorkTask_PerformerID " +
				" left join (select WF_WorkflowID, WF_TaskID, STRING_AGG(WF_Value, '; <br>') as comments from KPO_WFComments " + 
				" group by KPO_WFComments.WF_WorkflowID, KPO_WFComments.WF_TaskID) wc " + 
				" on wc.WF_WorkflowID = swt.SubWorkTask_SubWorkID and wc.WF_TaskID = swt.SubWorkTask_TaskID " + 
				" left join KPO_WFDispositions dp on dp.WF_WorkflowID = swt.SubWorkTask_WorkID and dp.WF_TaskID = swt.SubWorkTask_TaskID " + 
				" where swt.SubWorkTask_WorkID = %1 and  " +
				" swt.SubWorkTask_PerformerID is not NULL " +
				" and swt.SubWorkTask_PerformerID > 0 " +
				" order by swt.SubWorkTask_DateReady desc, swt.SubWorkTask_DateDone desc, swt.SubWorkTask_TaskID ", .fArgs.workID)
	
		dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !dbRes.ok )
			.fError = dbRes.errMsg
			return undefined
		end
		
		if length( dbRes.data ) == 0 
			.fError = Str.Format("No SubWorkTask data with WorkID = %1", .fArgs.workID)
			return undefined
		end
		
		.fData.SubWorkTask = dbRes.data
		
		// attributes
		query = Str.Format("select wd.Data_UserData from KPO_WData wd where wd.Data_WorkID = %1 and wd.Data_SubType = 3", .fArgs.workID)
		
		dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !dbRes.ok )
			.fError = dbRes.errMsg
			return undefined
		end
		
		if length( dbRes.data ) == 0 
			.fError = Str.Format("No WData data with WorkID = %1", .fArgs.workID)
			return undefined
		end
		
		Assoc wdata = Str.StringToValue(dbRes.data[1].Data_UserData)
		
		if IsUnDefined(wdata)
			.fError = Str.Format("Error converting wdata with WorkID = %1", .fArgs.workID)
			return undefined
		end
		
		query = Str.Format("select * from KPO_WFAttrData wa where wa.WF_ID = %1", .fArgs.workID)
		
		dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !dbRes.ok )
			.fError = dbRes.errMsg
			return undefined
		end
		
		if length( dbRes.data ) == 0 
			.fError = Str.Format("No WFAttrData data with WorkID = %1", .fArgs.workID)
			return undefined
		end
		
		RecArray attributes = ._prepareForDisplay(prgCtx, dbRes.data, wdata)
		
		.fData.attributes = attributes

		return Undefined

	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .ModStylesPrefix() + 'images/List-32.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( "Workflow Details")
		
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString("Workflow Details")
		pageManager.SetContentComponents( { livelink } )
	end
	
	function _prepareForDisplay(Object prgCtx, RecArray data, Assoc def)
		RecArray.AddField(data, {"AttrName", "DisplayValue"})
		Record dataRec
		Assoc defRec
		for dataRec in data
			for defRec in def.Content.RootSet.Children
				if defRec.ID == dataRec.WF_AttrID and defRec.Type == dataRec.WF_AttrType
					dataRec.AttrName = defRec.DisplayName
					if defRec.Type == 5 //boolean
						dataRec.DisplayValue = (dataRec.WF_ValInt == 1)
					elseif defRec.Type == 601 //dictionary
						Assoc res = $KPODICTIONARIES.Utils.GetAttrDisplayValue( prgCtx, defRec.DictionaryID, dataRec.WF_ValInt, defRec.DictionaryTableName, defRec.CurrentPrimaryKey, Undefined )
						if res.ok
							dataRec.DisplayValue = res.Value
						end
						
					end
				end
			end
		end
		return data
	end
end
