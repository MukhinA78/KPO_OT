package KPOPOSTPREAWARD::WFEventScripts

public object SetReleaseDateAttribute inherits KPOPOSTPREAWARD::WFEventScripts::EventScript
	public		String	fKPO_SetReleaseDateAttribute = 'KPO : MIVQ : Set Release Date attribute.'
	override	Boolean	fEnabled = true
	public		String  fAdditionalParams
	
	public Script KPO_SetReleaseDateAttribute
		function assoc KPO_SetReleaseDateAttributeExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession()
			//.fAdditionalParams
			dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
			if( !isDefined( cs ) )
				return assoc{ "ok" : false, "errMsg" : "Module KPOPostPreAward is't configured." }
			end
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
								
			if IsError( currentTaskInfo )
				return assoc{ "ok" : false, "errMsg" : Str.String( currentTaskInfo ) }
			end
			
			integer	mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			object	dapiCtx	= prgCtx.DSession()
			dapinode mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if isUndefined( mainDoc ) or isError ( mainDoc )
				
				return assoc{ "ok" : false, "errMsg" : "Cant get mainDoc node: " + Str.String( mainDoc ) }
			end
			assoc mainNodeCatData = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, mainDoc, TRUE )
			if !mainNodeCatData.ok
				return assoc{ "ok" : false, "errMsg" : "Cant get categories for node " + mainDoc.pName + ": " + Str.String( mainNodeCatData.errMsg ) }
			end
			
			dynamic attrData = mainNodeCatData.AttrData
			if( isUndefined( .fAdditionalParams ) )
				return assoc{ "ok" : false, "errMsg" : "Step is't configured for set Realise Date." }
			end
			dynamic attrID = cs.( .fAdditionalParams )
			$SSCOMMON.Utils.SetAttrValue( attrData, cs.FeedBackCategoryID, attrID, Date.Now() )
			
			object llNode = $LLIAPI.LLNodeSubSystem.getItem( mainDoc.pSubType )
			assoc res = llNode.NodeCategoriesUpdate( mainDoc, attrData )
			
			if !res.ok
				return assoc{ "ok" : false, "errMsg" : "Cant update categories for node " + mainDoc.pName + ": " + Str.String( res.errMsg ) }
			end
			
			return assoc{"ok":true,"errMsg":""}
		end
		
	endscript
end