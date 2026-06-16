package KPOPOSTPREAWARD::WFEventScripts

public object ChangeWFHistory inherits KPOPOSTPREAWARD::WFEventScripts::EventScript
	public		String	fKPO_ChangeWFHistory = 'KPO : MIVQ : Change WF History Data.'
	override	Boolean	fEnabled = true
	public		String  fAdditionalParams
	
	public Script KPO_ChangeWFHistory
		function assoc KPO_ChangeWFHistoryExecute( \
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
				return assoc{ "ok" : false, "errMsg" : "Step is't configured for update WF history." }
			end
			dynamic cnAattrID = cs.ContractNumberAttributeID
			assoc mainNodeAttrValues = $SSCOMMON.Utils.GetAttrValues( attrData, cs.AttributesCategoryID )
			
			if!(isFeature(mainNodeAttrValues, cnAattrID ) )
				return assoc{ "ok" : false, "errMsg" : "Сontract number attribute isn't found into categories of document." }
			end
			
			dynamic cnAattrValue = mainNodeAttrValues.( cnAattrID )[ 1 ]
			if( isUndefined( cnAattrValue ) )
				return assoc{ "ok" : false, "errMsg" : "Сontract number attribute isn't filled." }
			end
			assoc res
			string	sqlStr
			cnAattrValue = Str.Trim( cnAattrValue )
			if( .fAdditionalParams == "init" )
				string	sqlStrCheck = "select * from [KPO_PPA_WFHistory] where [ContractNumber]= N'%1' and [ComletionDate] is null"
				sqlStrCheck = str.format( sqlStrCheck, cnAattrValue )
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStrCheck, true )
				if( !res.ok )
					return assoc{ "ok" : false, "errMsg" : "SQL Error in process check duplicates by Contract Number: " + cnAattrValue }
				end
				if( length( res.data ) > 0 )
					return assoc{ "ok" : false, "errMsg" : str.format( "For this contract [%1] exists not completed workflows.", cnAattrValue ) }
				end
			end
			if( .fAdditionalParams == "init" )
				sqlStr = "insert into [KPO_PPA_WFHistory]( NodeID, WorkID, ContractNumber, InitiatorID) values ( %1, %2, N'%3', %4 )"
				sqlStr = str.format( sqlStr, mainDocID, WorkID, cnAattrValue, prgCtx.fUSession.fUserId )
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
				if( !res.ok )
					return assoc{ "ok" : false, "errMsg" : "SQL Error in process insert data to [KPO_PPA_WFHistory]" }
				end
			end
			
			if( .fAdditionalParams == "finish" )
				sqlStr = "update [KPO_PPA_WFHistory] set [ComletionDate] = :A1 where [NodeID]=%1 and [WorkID] = %2 and [ContractNumber]=N'%3'"
				sqlStr = str.format( sqlStr, mainDocID, WorkID, cnAattrValue )
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true, { Date.Now() } )
				if( !res.ok )
					return assoc{ "ok" : false, "errMsg" : "SQL Error in process update data to [KPO_PPA_WFHistory]" }
				end
			end
			
			return assoc{"ok":true,"errMsg":""}
		end
		
	endscript
end