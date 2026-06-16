package KPONOTIFICATIONS::RestAPIs

public object KPONotificationsRules inherits RESTIMPL::RestAPIs
	
	override string fResource = 'kponotificationsrules'
	override boolean fEnabled = true
	
	List	fPrototypeDeleteUserFromExclusionList = {
		{ 'ruleID', IntegerType, 'ruleID', false },
		{ 'userID', IntegerType, 'userID', false }
	}
	function Assoc deleteUserFromExclusionList(
		Object		prgCtx, 
		Record		r ) 
		assoc	res = $KPONOTIFICATIONS.Utils.deleteUnsubscribeUser( prgCtx, r.ruleID, r.userID )
		if( !res.ok )
			return assoc{"ok":true, "statusCode" : 200, "data" : Assoc{ "ok" : false, "errMsg":res.errMsg } }
		end
		return assoc{"ok":true, "statusCode" : 200, "data" : Assoc{ "ok":true } }
	end
	
	List	fPrototypeUpdateExclusionList = {
		{ 'ruleID', IntegerType, 'ruleID', false },
		{ 'userID', IntegerType, 'userID', false }
	}
	function Assoc UpdateExclusionList(
		Object		prgCtx, 
		Record		r ) 
		assoc	res = $KPONOTIFICATIONS.Utils.updateUnsubscribeList( prgCtx, r.ruleID, r.userID )
		if( !res.ok )
			return assoc{"ok":true, "statusCode" : 200, "data" : Assoc{ "ok" : false, "errMsg":res.errMsg } }
		end
		return assoc{"ok":true, "statusCode" : 200, "data" : Assoc{ "ok":true } }
	end
	
	List	fPrototypeGetExclusionUsersForRule = {
		{ 'ruleID', IntegerType, 'ruleID', false }
	}
	function Assoc GetExclusionUsersForRule(
		Object		prgCtx, 
		Record		r ) 
		assoc	res = $KPONOTIFICATIONS.Utils.getExclusionUsersForRule( prgCtx, r.ruleID )
		if( !res.ok )
			return Assoc{"ok":true, "statusCode" : 200, "data" :  Assoc{ "ok" : false, "errMsg":res.errMsg } }
		end
		return Assoc{"ok":true, "statusCode" : 200, "data" : Assoc{"ok":true, "data":res.data} }
	end
	
	List	fPrototypeGetServicesHeaders = {
	}
	function Assoc GetServicesHeaders(
		Object		prgCtx, 
		Record		r ) 
		list res = $KPONOTIFICATIONS.Utils.getServicesHeaders()
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":true, "data":res} }
	end
	List	fPrototypeGetActionsHeaders = {
	}
	function Assoc GetActionsHeaders(
		Object		prgCtx, 
		Record		r ) 
		list res = $KPONOTIFICATIONS.Utils.getActionsHeaders()
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":true, "data":res} }
	end
	
	List	fPrototypeGetSchedule = { 
		{ 'agentID', IntegerType, 'agentID', false },
		{ 'userID', IntegerType, 'userID', false },
		{ 'agentName', StringType, 'agentName', false }
	}
	
	function Assoc GetSchedule(
		Object		prgCtx, 
		Record		r )
		
		Assoc 		schedule 	= $sscommon.Utils.getDefaultSchedule( r.userID, r.agentID, r.agentName )
		Object		uSession 	= prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		Dynamic results = $AgentUtils.ScheduleGet(capiSession, r.userID,r.agentID )
		if IsDefined( results ) and Length( results ) > 0
			schedule = Assoc.FromRecord( results[1] )
		end
		schedule.ok = true
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": schedule }
	end
	// 
	// Receive all the rules for sending notifications
	//
	List fPrototypeGetRulesHeaders = {
	}
	function Assoc GetRulesHeaders(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		Assoc	res	= $KPONOTIFICATIONS.Utils.getAllRulesHeaders( prgCtx )
		dynamic additionalParameters = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kponotifications', 'additionalParamsSettings' )
		if( res.ok )
			RecArray.AddField( res.data, "additionalParameters" )
			RecArray.AddField( res.data, "SQLQuery" )
			integer i = 1
			for( i = 1; i <= length( res.data ); i += 1 )
				if( res.data[ i ].type == 5 )
					assoc ch = $KPONOTIFICATIONS.Utils.getSQLForRules( prgctx,  res.data[ i ].ID )
					res.data[ i ].SQLQuery = ( ch.ok && length( ch.data) > 0 ) ? ch.data[1].('SQL') : ""
				end
				if( isDefined( additionalParameters ) && isFeature( additionalParameters, res.data[ i ].ID ) )
					res.data[ i ].additionalParameters = additionalParameters.( res.data[ i ].ID )
				else
					res.data[ i ].additionalParameters = undefined 
				end
			end
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": res }
	end
	// 
	// Get all log data
	//
	List fPrototypeGetLogPageData = {
		{ 'currentPage', IntegerType, 'currentPage', true },
		{ 'countRecordOnPage', IntegerType, 'countRecordOnPage', true },
		{ 'date', StringType, 'Date', true },
		{ 'status', StringType, 'status', true },
		{ 'agent', IntegerType, 'agent', true }
	}
	function Assoc GetLogPageData(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		integer	countRecordOnPage = ( r.countRecordOnPage ) ? r.countRecordOnPage : 20
		integer startRow = 1, endRow = countRecordOnPage		
		endRow = (r.currentPage) ? r.currentPage * countRecordOnPage : 20
		startRow = ( r.countRecordOnPage ) ? endRow - countRecordOnPage : 1 
		
		string	sqlStrTotal = "select count(*) from [KPONotificationsLog] where ( 1 = 1 ) ",
		
				sqlStr = "with AllRecords as "
				sqlStr += "( "
				sqlStr += "	select row_number() over(order by ID desc) as RowNumber, * from [KPONotificationsLog]"
				sqlStr += "where ( 1=1 ) " 
					
				if( r.date )
					sqlStr += " and CONVERT( date, [DTime] ) = '%3' "
					sqlStrTotal += " and CONVERT( date, [DTime] ) = '%1' "
				end	
				if( r.status )
					sqlStr += " and [Status] = '%4' "
					sqlStrTotal += " and [Status] = '%2' "
				end	
				if( r.agent )
					sqlStr += " and [Message] like '%%%5%%%' " 
					sqlStrTotal += " and [Message] like '%%%3%%%' "
				end
				sqlStr += ") " 
				sqlStr += "select * from AllRecords " 
				sqlStr += "where RowNumber BETWEEN %1 and %2 order by [ID] asc"
				
				sqlStr = str.format( sqlStr, startRow, endRow, r.date, r.status, r.agent )
				sqlStrTotal = str.format( sqlStrTotal, r.date, r.status, r.agent )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true ), 
				resCount = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStrTotal, true ) 
				
		integer totalCount = ( resCount.ok )?resCount.data[1][1]:0
		integer	countRecords = ( res.ok )?Length( res.data ):0
		integer round = Math.Round( ( totalCount - 1 ) / countRecordOnPage )
		
		if ( Round * countRecordOnPage < ( totalCount ) )
			Round = Round + 1
		end
		
		integer pageCount = (Round)?Round:1
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{  "ok":( res.ok && resCount.ok )?true:false, 
																			"rowData": res.data, 
																			"totalCount": totalCount, 
																			"pageCount":pageCount,
																			"currentPage":( r.currentPage )?r.currentPage:1,
																			"countRecords":countRecords,
																			"errMsg":res.errMsg+"/"+resCount.errMsg } }
	end
	// 
	// Get all attributes aliaces
	//
	List fPrototypeGetAllAttrAliaces = {
		{ 'currentPage', IntegerType, 'currentPage', true },
		{ 'countRecordOnPage', IntegerType, 'countRecordOnPage', true }	
	}
	function Assoc GetAllAttrAliaces(
		Object		prgCtx,
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		integer	countRecordOnPage = ( r.countRecordOnPage ) ? r.countRecordOnPage : 20
		integer startRow = 1, endRow = countRecordOnPage
		endRow = (r.currentPage) ? r.currentPage * countRecordOnPage : 20
		startRow = ( r.countRecordOnPage ) ? endRow - countRecordOnPage : 1
		
		string	sqlStrTotal = "select count(*) from [KPONotificationsAttrsMap]",
				sqlStr = "with AllRecords as " +
							"( " +
							"	select row_number() over(order by ID desc) as RowNumber, * from [KPONotificationsAttrsMap] " +
							") " +
							"select * from AllRecords " +
							"where RowNumber BETWEEN %1 and %2 "
				sqlStr = str.format( sqlStr, startRow, endRow )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true ),
				resCount = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStrTotal, true ) 
				
		integer totalCount = ( resCount.ok )?resCount.data[1][1]:0
		integer	countRecords = ( res.ok )?Length( res.data ):0
		integer round = Math.Round( ( totalCount - 1 ) / countRecordOnPage )
		
		if ( Round * countRecordOnPage < ( totalCount ) ) 
			Round = Round + 1
		end
		
		integer pageCount = (Round)?Round:1
		return Assoc{	"ok":true,
						"errMsg":"",
						"statusCode":200,
						"data": Assoc{ "ok":( res.ok && resCount.ok ) ? true : false,
							"rowData": res.data,
							"totalCount": totalCount,
							"pageCount":pageCount,
							"currentPage":( r.currentPage )?r.currentPage:1,
							"countRecords":countRecords,
							"errMsg":res.errMsg + "/" + resCount.errMsg
						} }
	end	
	// 
	// Get all email templates from module ssemailsupport
	//
	List fPrototypeGetAllEMailTemplates = {
	}
	function Assoc GetAllEMailTemplates(
		Object		prgCtx,
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{ "ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges] } } 
		end
		
		string	sqlStr = "select ID, TemplateID, Subject, Name from [SSEmailTemplates]"
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": res }
	end	
	// 
	// Get all exist categories
	//
	List fPrototypeGetAllExistCategories = {
	}
	function Assoc GetAllExistCategories(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		string	sqlStr = "select DataID, Name from DTree where SubType=" + Str.ValueToString( $ApplTypeCategory ) +	" order by Name asc"
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": res }
	end
	// 
	// Get all aliaces services
	//
	List fPrototypeGetAvailableAliacesServices = {
	}
	function Assoc GetAvailableAliacesServices(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		List	res	= $KPONOTIFICATIONS.Utils.getAliaceServicesHeaders()
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":true, "data":res } }
	end
	// 
	// Get all objects types
	//
	List fPrototypeGetAllObjectTypes = {
	}
	function Assoc GetAllObjectTypes(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		Assoc		ret = Assoc.CreateAssoc()
					//,checkVal = $DocTemplates.UIAdapter.GetUIDataForConfigureSubTypesPage()
		Dynamic		item
		
		RecArray	allObjectSubtypes = $WebReports.WebReportsUtils.GetSubtypes()
		
		RecArray returnData = RecArray.Create( { "Img", "ID", "Name" } )
		if ( length( allObjectSubtypes ) > 0 ) 
			Dynamic	STData = allObjectSubtypes
			for item in STData
				dynamic wN = $WEBNODE.Webnodes.GetItem( item.subtype )
				string gfPath = wN.GIF()
				RecArray.AddRecord( returnData, { ( gfPath ) ? gfPath : '/img/transport/icon_warehouse.gif', wN.fSubtype, item.Name } )
			end
			ret.ok = TRUE
			ret.data = returnData
		else
			ret.ok = false
			ret.data = undefined
			ret.errMsg = "SubTypes can't be find."
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": ret }
	end 
	// 
	// Get all exist categories
	//
	List fPrototypeGetAllExistClassifications = {
	}
	function Assoc GetAllExistClassifications(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		Assoc	ret	= $SSCOMMON.Utils.getClassificationsList( prgCtx )	
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":ret.ok, "data":ret.value } }
	end 
	// 
	// Get all email templates from module ssemailsupport
	//
	List fPrototypeGetDictionaryFields = {
		{ 'dictID', IntegerType, 'dictID', false }
	}
	function Assoc GetDictionaryFields(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		Assoc ret = $KPODICTIONARIES.Utils.GetDictionaryFields( prgCtx, r.dictID )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":ret.ok, "data":ret } }
	end	
	// 
	// Get attributes of category
	//
	List fPrototypeGetAttrsOfCategories = {
		{ 'categoryID', IntegerType, 'categoryID', false }
	}
	function Assoc GetAttrsOfCategories(
		Object		prgCtx,
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		Assoc		ret = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, r.categoryID )
		
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":ret.ok, "data":ret } }
	end
	// 
	// Get attributes for WF map
	//
	List fPrototypeGetWFAttributes = {
		{ 'mapID', IntegerType, 'mapID', false }
	}
	function Assoc GetWFAttributes(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		Assoc	res = $kpowfextention.WFUtils.getWFAttributesByMapID( prgCtx, r.mapID )
		return Assoc{ "ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Get all steps by MapID
	//
	List fPrototypeGetStepsForWF = {
		{ 'mapID', IntegerType, 'mapID', false }
	}
	function Assoc GetStepsForWF(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		Assoc	res = $kpowfextention.WFUtils.getWFStepsHeadersByMapID( prgCtx, r.mapID )
		return Assoc{ "ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Get all condition for specified WF
	//
	List fPrototypeGetConditionsForWFRule = {
		{ 'ruleID', IntegerType, 'ruleID', false }
	}
	function Assoc GetConditionsForWFRule(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		Assoc	res	= $KPONOTIFICATIONS.Utils.GetConditionsForWFRule( prgCtx, r.ruleID )
		return Assoc{ "ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Get all condition for specified role
	//
	List fPrototypeGetConditionsForRule = {
		{ 'ruleID', IntegerType, 'ruleID', false }
	}
	function Assoc GetConditionsForRule(
		Object		prgCtx,
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		Assoc	res	= $KPONOTIFICATIONS.Utils.GetConditionsForRule( prgCtx, r.ruleID )
		return Assoc{ "ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Get all Actions for specified role
	//
	List fPrototypeGeActionsForRule = {
		{ 'ruleID', IntegerType, 'ruleID', false }
	}
	function Assoc GeActionsForRule(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		string	sqlStr	=	"select RuleID, ActionID as ID, ActionType as type from [KPONotificationsActionsMap] where [RuleID]=%1 order by [ID]"
		sqlStr = str.format( sqlStr, r.ruleID ) 
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )	
		
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Get all recipients for specified role
	//
	List fPrototypeGetRecepientsForRule = {
		{ 'ruleID', IntegerType, 'ruleID', false }
	}
	function Assoc GetRecepientsForRule(
		Object		prgCtx,
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		string	sqlStr	=	"select * from [KPONotificationsRecipientsMap] where [RuleID]=%1 order by [ID]"
		sqlStr = str.format( sqlStr, r.ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )	
		
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	//
	// Get all cc for specified role
	//
	List fPrototypeGetCcForRule = {
		{ 'ruleID', IntegerType, 'ruleID', false }
	}
	function Assoc GetCcForRule(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		string	sqlStr	=	"select * from [KPONotificationsCcMap] where [RuleID]=%1 order by [ID]"
		sqlStr = str.format( sqlStr, r.ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	//
	// Edit Rule header
	//
	List fPrototypeeditRuleHeader = {
		{ 'ruleId', IntegerType, 'ruleId', false },
		{ 'name', StringType, 'name', false },
		{ 'description', StringType, 'description', false },
		{ 'singleSend', IntegerType, 'singleSend', false },
		{ 'isActive', IntegerType, 'isActive', false },
		{ 'isUnsubscrible', IntegerType, 'isUnsubscrible', false },
		{ 'messageTemplate', StringType, 'messageTemplate', false },
		{ 'unsubscribleTemplate', StringType, 'unsubscribleTemplate', false },
		{ 'fieldFrom', StringType, 'fieldFrom', false },
		{ 'isRecipientsNull', StringType, 'isRecipientsNull', false },
		{ 'EnableSend', StringType, 'EnableSend', false },
		{ 'aliaces', StringType, 'Aliaces', false },
		{ 'repeatInterval', StringType, 'repeatInterval', true },
		{ 'DayMask', IntegerType, 'DayMask', false },
		{ 'HourMask', IntegerType, 'HourMask', false },
		{ 'MinuteMask', IntegerType, 'MinuteMask', false },
		{ 'additionalParameters', StringType, 'additionalParameters', true }
	}
	function Assoc editRuleHeader(
		Object		prgCtx,
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{ "ok" : false, "errMsg" : [KPONOTIFICATIONS_XLATE.notAdministratorPrivileges] } }
		end
		
		dynamic additionalParamsSettings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kponotifications', 'additionalParamsSettings' )
		
		if( isDefined( r.additionalParameters ) && r.additionalParameters != "" )
			if( isUnDefined( additionalParamsSettings ) )
				additionalParamsSettings = Assoc.CreateAssoc()
			end
			if( isFeature( r, "additionalParameters" ) && isDefined( r.additionalParameters ) )
				additionalParamsSettings.( r.ruleId ) = Web.FromJSON( r.additionalParameters )
			else
				additionalParamsSettings.( r.ruleId ) = ""
			end
		end
		
		CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kponotifications', 'additionalParamsSettings', additionalParamsSettings )
		
		string	sqlStr = "update [KPONotificationsMap] set [Name] = N'%1', [Description] = N'%2', " +
						 " [SingleSend] = %3, [MessageTemplateID] = N'%4', " +
						 " [Aliaces] = %6, " +
						 " [From] = N'%7', " +
						 " [IsActive] = %8, " +
						 " [IsUnsubscribe] = %9, " +
						 " [UsubscribeTemplateID] = N'%(10)', " +
						 " [IsRecipientsNull] = N'%(11)', " +
						 " [EnableSend] = %(12), " +
						 " [RepeatInterval] = %(13)," +
						 " [DayMask] = %(14), " +
						 " [HourMask] = %(15), " +
						 " [MinuteMask] = %(16) " +
						 " where ID = %5 "
		sqlStr = str.format( sqlStr,	r.name,
										r.description,
										r.singleSend,
										r.messageTemplate,
										r.ruleId,
										( r.aliaces ) ? 'N''' + r.aliaces + '''' : 'NULL',
										r.fieldFrom,
										r.isActive,
										r.isUnsubscrible,
										r.unsubscribleTemplate,
										r.isRecipientsNull,
										r.EnableSend,
										( r.repeatInterval ) ? r.repeatInterval : 1,
										r.DayMask,
										r.HourMask,
										r.MinuteMask )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": res }
	end
	//
	// Create new Rule header
	//
	List fPrototypeAddRuleHeader = {
		{ 'name', StringType, 'name', false },
		{ 'type', IntegerType, 'type', true },
		{ 'mapID', integerType, 'type', true },
		{ 'description', StringType, 'description', false },
		{ 'singleSend', IntegerType, 'singleSend', true },
		{ 'isActive', IntegerType, 'isActive', true },
		{ 'isUnsubscrible', IntegerType, 'isUnsubscrible', true },
		{ 'messageTemplate', StringType, 'messageTemplate', true },
		{ 'unsubscribleTemplate', StringType, 'unsubscribleTemplate', true },
		{ 'fieldFrom', StringType, 'fieldFrom', true },
		{ 'isRecipientsNull', StringType, 'isRecipientsNull', true },
		{ 'EnableSend', StringType, 'EnableSend', true },
		{ 'aliaces', StringType, 'Aliaces', true },
		{ 'repeatInterval', IntegerType, 'repeatInterval', true },
		{ 'DayMask', IntegerType, 'DayMask', false },
		{ 'HourMask', IntegerType, 'HourMask', false },
		{ 'MinuteMask', IntegerType, 'MinuteMask', false }
	}
	function Assoc AddRuleHeader(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		string	sqlStr = "insert into [KPONotificationsMap] ( [Name], [Description], [SingleSend], [MessageTemplateID], [Aliaces], [From], [IsActive], [IsUnsubscribe], [UsubscribeTemplateID], [IsRecipientsNull], [EnableSend], [RepeatInterval], [RuleType], [WFMapID], [DayMask], [HourMask], [MinuteMask] ) values ( N'%1', N'%2', %3, N'%4', %5, N'%6', %7, %8, N'%9', N'%(10)', %(11), %(12), %(13), %(14), %(15), %(16), %(17) );SELECT @@IDENTITY AS 'Identity';"
		sqlStr = str.format(	sqlStr,
								r.name,
								r.description,
								r.singleSend,
								(r.messageTemplate)?r.messageTemplate:'',
								(r.aliaces)?'N''' +r.aliaces + '''':'',
								(r.fieldFrom)?r.fieldFrom:'',
								r.isActive,
								r.isUnsubscrible,
								(r.unsubscribleTemplate)?r.unsubscribleTemplate:'',
								(r.isRecipientsNull)?r.isRecipientsNull:'',
								r.EnableSend,
								( r.repeatInterval ) ? r.repeatInterval : 1,
								( r.type ) ? r.type : 1,
								( r.mapID ) ? r.mapID : 'NULL',
								r.DayMask,
								r.HourMask,
								r.MinuteMask )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok ) 
			sqlStr = str.format( "select [ID], [Name], [Description], [SingleSend], [MessageTemplateID], [Aliaces], [From], [IsActive], [IsUnsubscribe], [UsubscribeTemplateID], [IsRecipientsNull] as isRecipientsNull, [EnableSend], [RepeatInterval] as repeatInterval, [RuleType] as type, [WFMapID] as mapID, [DayMask], [HourMask], [MinuteMask] from [KPONotificationsMap] where ID=%1", res.data[2][1].Identity )
			res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":res.ok, "errMsg":res.errMsg, "data":res.data } }
		else
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": res }
		end
	end
	//
	// Delete selected rule
	//
	List fPrototypeDelSelectedRule = {
		{ 'id', IntegerType, 'id', false }
	}
	function Assoc DelSelectedRule(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		string	sqlStr = "delete from [KPONotificationsMap] where [ID] = %1"
		sqlStr = str.format( sqlStr, r.id )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			sqlStr = "delete from [KPONotificationsConditions] where [RuleID] = %1"
			sqlStr = str.format( sqlStr, r.id )
			res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			if( res.ok )
				sqlStr = "delete from [KPONotificationsRecipientsMap] where [RuleID] = %1"
				sqlStr = str.format( sqlStr, r.id )
				res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			end
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	
	List fPrototypeStartAgent = {
		{ 'agentID', IntegerType, 'agentID', false },
		{ 'ruleID', IntegerType, 'ruleID', true }
	}
	function Assoc StartAgent(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		Assoc	res
		switch ( r.agentID )
			case 9025 //send
				res = $KPONOTIFICATIONS.sendFromQueue.Execute( r.ruleID )
			end
			case 9026 //write
				res = $KPONOTIFICATIONS.writeToQueue.Execute( r.ruleID )
			end
		end
		
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	//
	// Delete all action row for specified rule
	//
	List fPrototypeDeleteActionRows = {
		{ "ruleID", IntegerType, 'ruleID', false }
	}
	function Assoc DeleteActionRows(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "delete from [KPONotificationsActionsMap] where [RuleID] = %1"
		sqlStr	=	str.format( sqlStr, r.ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	//
	// Delete all recipients rows for specified rule
	//
	List fPrototypeDeleteRecipientRows = {
		{ "ruleID", IntegerType, 'ruleID', false }
	}
	function Assoc DeleteRecipientRows(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "delete from [KPONotificationsRecipientsMap] where [RuleID] = %1"
		sqlStr	=	str.format( sqlStr, r.ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	//
	// Delete all cc rows for specified rule
	//
	List fPrototypeDeleteCcRows = {
		{ "ruleID", IntegerType, 'ruleID', false }
	}
	function Assoc DeleteCcRows(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "delete from [KPONotificationsCcMap] where [RuleID] = %1"
		sqlStr	=	str.format( sqlStr, r.ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete Recipient row
	// 
	List fPrototypeDelRecepient = {
		{ "RuleID", IntegerType, 'RuleID', false },
		{ "RecipientID", IntegerType, 'RecipientID', false }
	}	
	function Assoc DelRecepient(
		Object		prgCtx, 
		Record		r )
				
		string		sqlStr = "delete from [KPONotificationsRecipientsMap] where [RuleID] = %1 and ID = %2" 
		sqlStr	=	str.format( sqlStr, r.RuleID, r.RecipientID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete cc row
	// 
	List fPrototypeDelcc = {
		{ "RuleID", IntegerType, 'RuleID', false },
		{ "RecipientID", IntegerType, 'RecipientID', false }
	}	
	function Assoc DelCc(
		Object		prgCtx, 
		Record		r )
				
		string		sqlStr = "delete from [KPONotificationsCcMap] where [RuleID] = %1 and ID = %2" 
		sqlStr	=	str.format( sqlStr, r.RuleID, r.RecipientID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete all condition row for specified WF rule
	//
	List fPrototypeDeleteWFConditionRows = {
		{ "ruleID", IntegerType, 'ruleID', false }
	}
	function Assoc DeleteWFConditionRows(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "delete from [KPONotificationsWFConditions] where [RuleID] = %1"
		sqlStr	=	str.format( sqlStr, r.ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete all condition row for specified Nodes rule
	//
	List fPrototypeDeleteConditionRows = {
		{ "ruleID", IntegerType, 'ruleID', false }
	}
	function Assoc DeleteConditionRows(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "delete from [KPONotificationsConditions] where [RuleID] = %1"
		sqlStr	=	str.format( sqlStr, r.ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete all condition row for specified Nodes rule
	//
	List fPrototypeDeleteSJConditionRows = {
		{ "ruleID", IntegerType, 'ruleID', false }
	}
	function Assoc DeleteSJConditionRows(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "delete from [KPONotificationsConditions] where [RuleID] = %1"
		sqlStr	=	str.format( sqlStr, r.ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete condition row
	//
	List fPrototypeDeleteConditionGroupRow = {
		{ "RuleID", IntegerType, 'RuleID', false },
		{ "OrderNum", IntegerType, 'OrderNum', false }
	}
	function Assoc DeleteConditionGroupRow(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "delete from [KPONotificationsConditions] where [RuleID] = %1 and OrderNum = %2"
		sqlStr	=	str.format( sqlStr, r.RuleID, r.OrderNum )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			// Full reordering
			integer		i
			dynamic		data
			string	checkSql	= "select * from [KPONotificationsConditions] where [RuleID] = %1 order by OrderNum, GroupOrderNum asc"
					checkSql	= str.format( checkSql, r.RuleID )
			Assoc	resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
			if( resCheck.ok )
				data = resCheck.data
				integer		isGroup, currentNum = 0, orderNum, oldOrderNum 
				
				for( i = 1; i<=Length(data); i+=1 )
					orderNum = data[i].OrderNum
					isGroup = data[i].IsGroup
					if( orderNum != oldOrderNum )
						currentNum += 1
					end 
					if( currentNum == 1 && isGroup != 1 )
						checkSql	= "update [KPONotificationsConditions] set OrderNum = %2, Operand = '' where [ID] = %1"
					else
						checkSql	= "update [KPONotificationsConditions] set OrderNum = %2 where [ID] = %1"
					end
					checkSql	= str.format( checkSql, data[i].ID, currentNum )
					resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
					oldOrderNum = orderNum
				end
			end
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete WFcondition row
	//
	List fPrototypeDeleteWFConditionGroupRow = {
		{ "RuleID", IntegerType, 'RuleID', false },
		{ "OrderNum", IntegerType, 'OrderNum', false }
	}
	function Assoc DeleteWFConditionGroupRow(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "delete from [KPONotificationsWFConditions] where [RuleID] = %1 and OrderNum = %2"
		sqlStr	=	str.format( sqlStr, r.RuleID, r.OrderNum )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			// Full reordering
			integer		i
			dynamic		data
			string	checkSql 	= "select * from [KPONotificationsWFConditions] where [RuleID] = %1 order by OrderNum, GroupOrderNum asc"
					checkSql	=	str.format( checkSql, r.RuleID )
			Assoc	resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
			if( resCheck.ok )
				data = resCheck.data
				integer		isGroup, currentNum = 0, orderNum, oldOrderNum 
				
				for( i = 1; i<=Length(data); i+=1 )
					orderNum = data[i].OrderNum
					isGroup = data[i].IsGroup
					if( orderNum != oldOrderNum )
						currentNum += 1
					end 
					if( currentNum == 1 && isGroup != 1 )
						checkSql	= "update [KPONotificationsWFConditions] set OrderNum = %2, Operand = '' where [ID] = %1"
					else
						checkSql	= "update [KPONotificationsWFConditions] set OrderNum = %2 where [ID] = %1"
					end
					checkSql	= str.format( checkSql, data[i].ID, currentNum )
					resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
					oldOrderNum = orderNum
				end
			end
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete condition row
	//
	List fPrototypeDeleteConditionRow = {
		{ "RuleID", IntegerType, 'RuleID', false },
		{ "ConditionID", IntegerType, 'ConditionID', false }
	}
	function Assoc DeleteConditionRow(
		Object		prgCtx, 
		Record		r )
		
		integer 	i
		dynamic		data
		string		checkSql = "select * from [KPONotificationsConditions] where [RuleID] = %1 and ID = %2"
		checkSql	=	str.format( checkSql, r.RuleID, r.ConditionID )
		Assoc		resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
		
		string		sqlStr = "delete from [KPONotificationsConditions] where [RuleID] = %1 and ID = %2"
		sqlStr	=	str.format( sqlStr, r.RuleID, r.ConditionID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			if( resCheck.ok && resCheck.data[1].IsGroup == 1 )
				integer orderNum = resCheck.data[1].OrderNum
				checkSql	= "select * from [KPONotificationsConditions] where [RuleID] = %1 and IsGroup=1 and OrderNum = %2 order by OrderNum, GroupOrderNum asc"
				checkSql	=	str.format( checkSql, r.RuleID, orderNum )
				resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
				if( resCheck.ok )
					data = resCheck.data
					for( i = 1; i<=Length(data); i+=1 )
						if( i == 1 )
							checkSql	= "update [KPONotificationsConditions] set GroupOrderNum = %2, Operand = '' where [ID] = %1"
						else
							checkSql	= "update [KPONotificationsConditions] set GroupOrderNum = %2 where [ID] = %1"
						end
						checkSql	= str.format( checkSql, data[i].ID, i )
						resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
					end
				end
			end
			// Full reordering
			checkSql	= "select * from [KPONotificationsConditions] where [RuleID] = %1 order by OrderNum, GroupOrderNum asc"
			checkSql	= str.format( checkSql, r.RuleID )
			resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
			if( resCheck.ok )
				data = resCheck.data
				integer		isGroup, currentNum = 0, orderNum, oldOrderNum 
				
				for( i = 1; i<=Length(data); i+=1 )
					orderNum = data[i].OrderNum
					isGroup = data[i].IsGroup
					if( orderNum != oldOrderNum )
						currentNum += 1
					end
					if( currentNum == 1 && isGroup != 1 )
						checkSql	= "update [KPONotificationsConditions] set OrderNum = %2, Operand = '' where [ID] = %1"
					else
						checkSql	= "update [KPONotificationsConditions] set OrderNum = %2 where [ID] = %1"
					end
					checkSql	= str.format( checkSql, data[i].ID, currentNum )
					resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
					oldOrderNum = orderNum
				end
			end
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete SJ condition row
	//
	List fPrototypeDeleteSJConditionRow = {
		{ "RuleID", IntegerType, 'RuleID', false },
		{ "ConditionID", IntegerType, 'ConditionID', false }
	}
	function Assoc DeleteSJConditionRow(
		Object		prgCtx, 
		Record		r )
		
		integer 	i
		dynamic		data
		string		checkSql = "select * from [KPONotificationsConditions] where [RuleID] = %1 and ID = %2"
		checkSql	=	str.format( checkSql, r.RuleID, r.ConditionID )
		Assoc		resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
		
		string		sqlStr = "delete from [KPONotificationsConditions] where [RuleID] = %1 and ID = %2"
		sqlStr	=	str.format( sqlStr, r.RuleID, r.ConditionID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			if( resCheck.ok && resCheck.data[1].IsGroup == 1 )
				integer orderNum = resCheck.data[1].OrderNum
				checkSql	= "select * from [KPONotificationsConditions] where [RuleID] = %1 and IsGroup=1 and OrderNum = %2 order by OrderNum, GroupOrderNum asc"
				checkSql	=	str.format( checkSql, r.RuleID, orderNum )
				resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
				if( resCheck.ok )
					data = resCheck.data
					for( i = 1; i<=Length(data); i+=1 )
						if( i == 1 )
							checkSql	= "update [KPONotificationsConditions] set GroupOrderNum = %2, Operand = '' where [ID] = %1"
						else
							checkSql	= "update [KPONotificationsConditions] set GroupOrderNum = %2 where [ID] = %1"
						end
						checkSql	= str.format( checkSql, data[i].ID, i )
						resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
					end
				end
			end
			// Full reordering
			checkSql 	= "select * from [KPONotificationsConditions] where [RuleID] = %1 order by OrderNum, GroupOrderNum asc"
			checkSql	=	str.format( checkSql, r.RuleID )
			resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
			if( resCheck.ok )
				data = resCheck.data
				integer		isGroup, currentNum = 0, orderNum, oldOrderNum 
				
				for( i = 1; i<=Length(data); i+=1 )
					orderNum = data[i].OrderNum
					isGroup = data[i].IsGroup
					if( orderNum != oldOrderNum )
						currentNum += 1
					end
					if( currentNum == 1 && isGroup != 1 )
						checkSql	= "update [KPONotificationsConditions] set OrderNum = %2, Operand = '' where [ID] = %1"
					else
						checkSql	= "update [KPONotificationsConditions] set OrderNum = %2 where [ID] = %1"
					end
					checkSql	= str.format( checkSql, data[i].ID, currentNum )
					resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
					oldOrderNum = orderNum
				end
			end
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete condition row
	//
	List fPrototypeDeleteWFConditionRow = {
		{ "RuleID", IntegerType, 'RuleID', false },
		{ "ConditionID", IntegerType, 'ConditionID', false }
	}
	function Assoc DeleteWFConditionRow(
		Object		prgCtx,
		Record		r )
		
		integer		i
		dynamic		data
		string		checkSql = "select * from [KPONotificationsWFConditions] where [RuleID] = %1 and ID = %2"
		checkSql	=	str.format( checkSql, r.RuleID, r.ConditionID )
		Assoc		resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
		
		string		sqlStr = "delete from [KPONotificationsWFConditions] where [RuleID] = %1 and ID = %2"
		sqlStr	=	str.format( sqlStr, r.RuleID, r.ConditionID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			if( resCheck.ok && resCheck.data[1].IsGroup == 1 )
				integer orderNum = resCheck.data[1].OrderNum
				checkSql 	= "select * from [KPONotificationsWFConditions] where [RuleID] = %1 and IsGroup=1 and OrderNum = %2 order by OrderNum, GroupOrderNum asc"
				checkSql	=	str.format( checkSql, r.RuleID, orderNum )
				resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
				if( resCheck.ok )
					data = resCheck.data
					for( i = 1; i<=Length(data); i+=1 )
						if( i == 1 )
							checkSql	= "update [KPONotificationsWFConditions] set GroupOrderNum = %2, Operand = '' where [ID] = %1"
						else
							checkSql	= "update [KPONotificationsWFConditions] set GroupOrderNum = %2 where [ID] = %1"
						end
						checkSql	= str.format( checkSql, data[i].ID, i )
						resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
					end
				end
			end
			// Full reordering
			checkSql	= "select * from [KPONotificationsWFConditions] where [RuleID] = %1 order by OrderNum, GroupOrderNum asc"
			checkSql	=	str.format( checkSql, r.RuleID )
			resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
			if( resCheck.ok )
				data = resCheck.data
				integer		isGroup, currentNum = 0, orderNum, oldOrderNum 
				
				for( i = 1; i<=Length(data); i+=1 )
					orderNum = data[i].OrderNum
					isGroup = data[i].IsGroup
					if( orderNum != oldOrderNum )
						currentNum += 1
					end 
					if( currentNum == 1 && isGroup != 1 )
						checkSql	= "update [KPONotificationsWFConditions] set OrderNum = %2, Operand = '' where [ID] = %1"
					else
						checkSql	= "update [KPONotificationsWFConditions] set OrderNum = %2 where [ID] = %1"
					end
					checkSql	= str.format( checkSql, data[i].ID, currentNum )
					resCheck	= $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, true )
					oldOrderNum = orderNum
				end
			end
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Delete Aliace row 
	//
	List fPrototypeDeleteAliace = {
		{ "ID", IntegerType, 'ID', false }
	}
	function Assoc DeleteAliace(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "delete from [KPONotificationsAttrsMap] where [ID] = %1"
		sqlStr	=	str.format( sqlStr, r.ID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Save one condotion row
	//
	List fPrototypeSaveAliaceRow= {		
		{ "ID", IntegerType, "catID", true },
		{ "MapID", IntegerType, "mapID", true },
		{ "CatID", IntegerType, "catID", true },
		{ "AttrID", IntegerType, "attrID", true },
		{ "NickName", StringType, "attrID", true },
		{ "ServiceID", StringType, "ServiceID", true },
		{ "AliaceType", StringType, "AliaceType", true }
	}
	function Assoc SaveAliaceRow(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr =	"merge [KPONotificationsAttrsMap] as target " + \
								"USING (select %1 as ID ) as source " + \
								"ON (target.ID = source.ID) " + \
								"WHEN MATCHED THEN UPDATE SET	[CatID]=%2, " + \
								"								[AttrID]=%3, " + \
								"								[AttrType]=%5, " + \
								"								[NickName]=N'%4', " + \
								"								[ServiceID]=%6, " + \
								"								[AliaceType]=N'%7', " + \
								"								[MapID]=%8 " + \
								"WHEN NOT MATCHED THEN INSERT ( [CatID], [AttrID], [AttrType], [NickName], [ServiceID], [AliaceType], [MapID] ) VALUES ( %2, %3, %5, N'%4', %6, N'%7', %8 );"
		sqlStr = str.format( sqlStr,(r.ID) ? r.ID : 'NULL',					//1
									(r.CatID) ? r.CatID : 'NULL',			//2
									(r.AttrID) ? r.AttrID : 'NULL',			//3
									(r.NickName) ? r.NickName : '',			//4
									(r.AttrType) ? r.AttrType : 'NULL',		//5
									(r.ServiceID) ? r.ServiceID : 'NULL',	//6
									(r.AliaceType) ? r.AliaceType : '',		//7
									(r.MapID) ? r.MapID : 'NULL'			//8
							)
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Save actions data
	//
	List fPrototypeSaveActions= {
		{ "RuleID", IntegerType, "RuleID", true },
		{ "ActionsData", StringType, "Actions", true }
	}
	function Assoc SaveActions(
		Object		prgCtx, 
		Record		r )
		
		if( isFeature( r, 'Actions' ) )
			string actionStr = Web.Unescape( r.ActionsData )
			List actions = web.fromJSON( actionStr ) 
			integer i, len = Length( actions )
			string		sqlStr
			Assoc res = Assoc{"ok":true,"data": {} }
			sqlStr =	"delete [KPONotificationsActionsMap] where [RuleID]= %1"
			sqlStr = Str.Format( sqlStr, r.RuleID )
			res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			for( i = 1; i <= len; i+=1 )
				dynamic a = actions[i]
				sqlStr =	"insert into [KPONotificationsActionsMap] ( [RuleID], [ActionID], [ActionType] ) VALUES ( %1, %2, N'%3' );"
				sqlStr = Str.Format( sqlStr, r.RuleID, a.id, a.type )
				res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			end
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
		else 
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{'ok':true} }
		end
	end
	
	// 
	// Save actions data
	//
	List fPrototypeSaveSQL= {
		{ "RuleID", IntegerType, "RuleID", true },
		{ "SqlStr", StringType, "SQL query", true }
	}
	function Assoc SaveSQL(
		Object		prgCtx, 
		Record		r )
		
		if( isFeature( r, 'RuleID' ) && isFeature( r, 'SqlStr' ) )
			
			string sqlStm, sqlStr = Web.Unescape( r.SqlStr )
			Assoc res = Assoc{"ok":true,"data": {} }
			sqlStr = Str.ReplaceAll( sqlStr, "'", "''" )
			
			sqlStm =	"delete [KPONotificationsSQL] where [RuleID]= %1"
			sqlStm = Str.Format( sqlStm, r.RuleID )
			res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStm, true )
			
			sqlStm =	"insert into [KPONotificationsSQL] ( [RuleID], [SQL] ) VALUES ( %1, N'%2' );"
			sqlStm = Str.Format( sqlStm, r.RuleID, sqlStr )
			res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStm, true )
			
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
		else 
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{'ok':true} }
		end
	end
	
	List	fPrototypeSaveAgent = {
		{ 'AgentID', IntegerType, 'agentID', false },
		{ 'Enabled', IntegerType, 'enabled', false },
		{ 'UserID', IntegerType, 'userID', false },
		{ 'AgentName', StringType, 'agentName', false },
		{ 'DayMask', IntegerType, 'dayMask', false },
		{ 'HourMask', IntegerType, 'hourMask', false },
		{ 'MinuteMask', IntegerType, 'minuteMask', false }
	}
	
	function Dynamic SaveAgent(
		Dynamic		prgCtx,
		Record		r )
		
		Object		uSession 	= prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		Dynamic		retVal, sched, results
		String		errMsg = ""
		Boolean		ok = true
		// check to see if a schedule already exists
		results = $AgentUtils.ScheduleGet( \
								capiSession, \
								r.userID, \
								r.agentID )
								
		sched = $SSCOMMON.Utils.getDefaultSchedule( r.userID, r.agentID, r.agentName )
	
		if IsDefined( results ) && Length( results )
			sched = Assoc.FromRecord( results[1] )
		else
			sched = $SSCOMMON.Utils.getDefaultSchedule( r.userID, r.agentID, r.agentName )
		end
		
		// retrieve the updates from the user
		sched.Enabled	=	r.enabled
		sched.DayMask = (r.dayMask)?r.dayMask:127
		sched.HourMask = (r.hourMask)?r.hourMask:16777215
		sched.MinuteMask = (r.minuteMask)?r.minuteMask:65
		
		// perform add if there is not an existing schedule id
		if IsUndefined( sched.SchedID ) 
			retVal = $AgentUtils.ScheduleAdd( capiSession, Assoc.ToRecord(sched) )
			if IsError( retVal )
				ok = false
				errMsg = [WebNotify_ErrMsg.ErrorAddingSchedule]
			end
		// perform update
		else	
			retVal = $AgentUtils.ScheduleUpdate( capiSession, Assoc.ToRecord(sched) )
			if IsError( retVal )
				ok	= false
				errMsg = [WebNotify_ErrMsg.ErrorUpdatingSchedule]
			end
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":ok,"errMsg":errMsg} }
	end
	// 
	// Get searchig query for specified rule
	//
	List fPrototypeGetFindSQL = {
		{ "ruleID", IntegerType, 'RuleID', true }
	}
	function Assoc GetFindSQL(
		Object		prgCtx,
		Record		r )
		
		Assoc	sqlStrData = $KPONOTIFICATIONS.Utils.getSearchingSql( prgCtx, r.RuleID )
		if( sqlStrData.ok )
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":true, "sqlData":sqlStrData.data} }
		else
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": sqlStrData }
		end
	end
	// 
	// Get searchig query for specified WF rule
	//
	List fPrototypeGetFindWFSQL = {
		{ "ruleID", IntegerType, 'RuleID', true }
	}
	function Assoc GetFindWFSQL(
		Object		prgCtx, 
		Record		r )
		
		Assoc	sqlStrData = $KPONOTIFICATIONS.Utils.getSearchingWFSql( prgCtx, r.RuleID )
		if( sqlStrData.ok )
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":true, "sqlData":sqlStrData.data} }
		else
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": sqlStrData }
		end
	end
	// 
	// Get searchig query for specified rule
	//
	List fPrototypeGetFindSJSQL = {
		{ "ruleID", IntegerType, 'RuleID', true }
	}
	function Assoc GetFindSJSQL(
		Object		prgCtx,
		Record		r )
		
		Assoc	sqlStrData = $KPONOTIFICATIONS.Utils.getSearchingSql( prgCtx, r.RuleID )
		if( sqlStrData.ok )
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":true, "sqlData":sqlStrData.data} }
		else
			return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": sqlStrData }
		end
	end
	// 
	// Save one recipient row
	//
	List fPrototypeSaveRecipientRow = {
		{ "RuleID", IntegerType, 'RuleID', true },
		{ "Type", StringType, 'Type', true },
		{ "CatID", IntegerType, "CatID", true },
		{ "MapID", IntegerType, "MapID", true },
		{ "StepID", IntegerType, "StepID", true },
		{ "AttrID", IntegerType, "AttrID", true },
		{ "UserID", IntegerType, "UserID", true },
		{ "GroupID", IntegerType, "GroupID", true },
		{ "UGName", StringType, "UGName", true },
		{ "AttrSource", StringType, "AttrSource", true },
		{ "ServiceID", StringType, "ServiceID", true },
		{ "eMail", StringType, "eMail", true }
	}
	function Assoc SaveRecipientRow(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "insert into [KPONotificationsRecipientsMap]( " +\
								"[RuleID],[Type],[CatID], " +\ //1,2,3
								"[AttrID],[UserID],[GroupID],[UGName], " +\ //4,5,6,7
								"[eMail], [AttrSource], [ServiceID], " + //8,9,10
								"[MapID], [StepID] ) " +\ //11,12
								"values( %1, N'%2', %3, %4, %5, %6, N'%7', N'%8', N'%9', %(10), %(11), %(12) )"
		sqlStr = str.format( sqlStr,
									r.RuleID,										//1
									(r.Type)?r.Type:'',								//2
									(r.CatID)?r.CatID:'NULL',						//3
									(r.AttrID)?r.AttrID:'NULL',						//4
									(r.UserID)?r.UserID:'NULL',						//5
									(r.GroupID)?r.GroupID:'NULL',					//6
									(r.UGName)?r.UGName:'',							//7
									(r.eMail)?r.eMail:'',							//8
									(r.AttrSource)?r.AttrSource:'',					//9
									(r.ServiceID)?r.ServiceID:'NULL',				//10
									(r.MapID)?r.MapID:'NULL',						//11
									(r.StepID)?r.StepID:'NULL'						//12
							)
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Save one recipient row
	//
	List fPrototypeSaveCcRow = {
		{ "RuleID", IntegerType, 'RuleID', true },
		{ "Type", StringType, 'Type', true },
		{ "CatID", IntegerType, "CatID", true },
		{ "MapID", IntegerType, "MapID", true },
		{ "StepID", IntegerType, "StepID", true },
		{ "AttrID", IntegerType, "AttrID", true },
		{ "UserID", IntegerType, "UserID", true },
		{ "GroupID", IntegerType, "GroupID", true },
		{ "UGName", StringType, "UGName", true },
		{ "AttrSource", StringType, "AttrSource", true },
		{ "ServiceID", StringType, "ServiceID", true },
		{ "eMail", StringType, "eMail", true }
	}
	function Assoc SaveCcRow(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "insert into [KPONotificationsCcMap]( " +\
								"[RuleID],[Type],[CatID], " +\ //1,2,3
								"[AttrID],[UserID],[GroupID],[UGName], " +\ //4,5,6,7
								"[eMail], [AttrSource], [ServiceID], " + //8,9,10
								"[MapID], [StepID] ) " +\ //11,12
								"values( %1, N'%2', %3, %4, %5, %6, N'%7', N'%8', N'%9', %(10), %(11), %(12) )"
		sqlStr = str.format( sqlStr,
									r.RuleID,										//1
									(r.Type)?r.Type:'',								//2
									(r.CatID)?r.CatID:'NULL',						//3
									(r.AttrID)?r.AttrID:'NULL',						//4
									(r.UserID)?r.UserID:'NULL',						//5
									(r.GroupID)?r.GroupID:'NULL',					//6
									(r.UGName)?r.UGName:'',							//7
									(r.eMail)?r.eMail:'',							//8
									(r.AttrSource)?r.AttrSource:'',					//9
									(r.ServiceID)?r.ServiceID:'NULL',				//10
									(r.MapID)?r.MapID:'NULL',						//11
									(r.StepID)?r.StepID:'NULL'						//12
							)
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true ) 
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Save one condotion nodes row
	//
	List fPrototypeSaveConditionRow = {
		{ "id", IntegerType, 'ID', true },
		{ "ruleID", IntegerType, 'ruleID', true },
		{ "type", StringType, 'type', true },
		{ "isGroup", IntegerType, "isGroup", true },
		{ "condition", StringType, "condition", true },
		{ "operand", StringType, "groupOperand", true },
		{ "groupOperand", StringType, 'id', true },
		{ "orderNum", IntegerType, "orderNum", true },
		{ "groupOrderNum", IntegerType, "groupOrderNum", true },
		{ "catID", IntegerType, "catID", true },
		{ "attrID", IntegerType, "attrID", true },
		{ "attrType", IntegerType, "attrType", true },
		{ "attrSource", StringType, "attrSource", true },
		{ "subtype", IntegerType, "subtype", true },
		{ "dictID", IntegerType, "dictID", true },
		{ "dictField", IntegerType, "dictField", true },
		{ "parentID", IntegerType, "parentID", true },
		{ "parentName", StringType, "parentName", true },
		{ "classificationID", IntegerType, "classificationID", true },
		{ "checkValue", StringType, "checkValue", true },
		{ "fromSql", StringType, "fromSql", true }
	}
	function Assoc SaveConditionRow(
		Object		prgCtx, 
		Record		r )
		string	sqlStr
		sqlStr =	"merge [KPONotificationsConditions] as target " + \
						"USING (select %(22) as ID, isnull( %(20), -1 ) as GroupID, %1 as RuleID ) as source " + \
						"ON (target.ID = source.ID and isnull( target.GroupID, '-1' ) = source.GroupID and target.RuleID = source.RuleID ) " + \
						"WHEN MATCHED THEN UPDATE SET	" + \ 
							"[RuleID] = %1" + \
							" ,[IsGroup] = %2" + \
							" ,[GroupID] = %(20)" + \
							" ,[ConditionType] = N'%3'" + \//1,2,20, 3
							" ,[CatID] = %4" + \
							" ,[AttrID] = %5" + \
							" ,[AttrType] = %6" + 
							" ,[ParentID] = %7" +\ //4,5,6,7
							" ,[ParentName] = N'%8'" + \
							" ,[DictID] = %9" + \
							" ,[DictField] = %(10) " +\ //8,9,10
							" ,[ClassificationID] = %(11)" + \
							" ,[Condition] = N'%(12)'" +\ //11,12,
							" ,[Operand] = N'%(13)'" + \
							" ,[GroupOperand] = N'%(14)'" + \
							" ,[OrderNum] = %(15)" + \ //13,14,15,
							" ,[GroupOrderNum] = %(16) " + \
							" ,[CheckValue] = N'%(17)'" + \
							", [AttrSource] = N'%(18)'" + \
							", [SubType] = %(19) " + \
							", [fromSQL] = N'%(21)'" + \ //16,17,18,19,21
						"WHEN NOT MATCHED THEN INSERT ( " +\
							"[RuleID],[IsGroup],[GroupID],[ConditionType], " +\ //1,2,20, 3
							"[CatID],[AttrID],[AttrType],[ParentID], " +\ //4,5,6,7
							"[ParentName],[DictID],[DictField], " +\ //8,9,10
							"[ClassificationID],[Condition], " +\ //11,12,
							"[Operand],[GroupOperand],[OrderNum], " +\ //13,14,15,
							"[GroupOrderNum],[CheckValue], [AttrSource], [SubType], [fromSQL] ) " +\ //16,17,18,19
							"VALUES( %1, %2, %(20), N'%3', %4, %5, %6, %7, N'%8', %9, %(10), %(11), N'%(12)', N'%(13)', N'%(14)', %(15), %(16), N'%(17)', N'%(18)', %(19), N'%(21)' );"
		/*
		sqlStr = "insert into [KPONotificationsConditions]( " +\
					"[RuleID],[IsGroup],[GroupID],[ConditionType], " +\ //1,2,20, 3
					"[CatID],[AttrID],[AttrType],[ParentID], " +\ //4,5,6,7
					"[ParentName],[DictID],[DictField], " +\ //8,9,10
					"[ClassificationID],[Condition], " +\ //11,12,
					"[Operand],[GroupOperand],[OrderNum], " +\ //13,14,15,
					"[GroupOrderNum],[CheckValue], [AttrSource], [SubType], [fromSQL] ) " +\ //16,17,18,19
					"values( %1, %2, %(20), N'%3', %4, %5, %6, %7, N'%8', %9, %(10), %(11), N'%(12)', N'%(13)', N'%(14)', %(15), %(16), N'%(17)', N'%(18)', %(19), N'%(21)' )"
		
		*/ 
		sqlStr = str.format( sqlStr,
									r.ruleID,												//1
									(r.isGroup)?r.isGroup:'NULL',							//2
									(r.type)?r.type:'',										//3
									(r.catID)?r.catID:'NULL',								//4
									(r.attrID)?r.attrID:'NULL',								//5
									(r.attrType)?r.attrType:'NULL',							//6
									(r.parentID)?r.parentID:'NULL',							//7
									(r.parentName)?r.parentName:'',							//8
									(r.dictID)?r.dictID:'NULL',								//9
									(r.dictField)?r.dictField:'NULL',						//10
									(r.classificationID)?r.classificationID:'NULL',			//11
									(r.condition)?r.condition:'',							//12
									(r.operand)?r.operand:'',								//13
									(r.groupOperand)?r.groupOperand:'',						//14
									(r.orderNum)?r.orderNum:'NULL',							//15
									(r.groupOrderNum)?r.groupOrderNum:'NULL',				//16
									(r.checkValue)?r.checkValue:'',							//17
									(r.attrSource)?r.attrSource:'',							//18
									(r.subtype == 0) ? 0:( ( r.subtype ) ? r .subtype : 'NULL' ),	//19
									(r.isGroup)?r.isGroup:'NULL',							//20
									(r.fromSql)?r.fromSql:'',								//21
									(r.id)?r.id:'NULL'										//22
							)
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Save one condotion WF row
	//
	List fPrototypeSaveWFConditionRow = {
		{ "ruleID", IntegerType, 'ruleID', true },
		{ "type", StringType, 'type', true },
		{ "isGroup", IntegerType, "isGroup", true },
		{ "condition", StringType, "condition", true },
		{ "operand", StringType, "groupOperand", true },
		{ "groupOperand", StringType, 'id', true },
		{ "orderNum", IntegerType, "orderNum", true },
		{ "groupOrderNum", IntegerType, "groupOrderNum", true },
		{ "attrID", IntegerType, "attrID", true },
		{ "attrType", IntegerType, "attrType", true },
		{ "attrSource", StringType, "attrSource", true },
		{ "subtype", IntegerType, "subtype", true },
		{ "dictID", IntegerType, "dictID", true },
		{ "dictField", IntegerType, "dictField", true },
		{ "parentID", IntegerType, "parentID", true },
		{ "parentName", StringType, "parentName", true },
		{ "classificationID", IntegerType, "classificationID", true },
		{ "checkValue", StringType, "checkValue", true },
		{ "fromSql", StringType, "fromSql", true }
	}
	function Assoc SaveWFConditionRow(
		Object		prgCtx, 
		Record		r )
		
		assoc res
		string		sqlStr = "insert into [KPONotificationsWFConditions]( " +\
								"[RuleID],[IsGroup],[GroupID],[ConditionType], " +\ //1,2,20, 3
								"[StepID],[AttrID],[AttrType], " +\ //4,5,6
								"[DictID],[DictField], " +\ //7,8
								"[Condition], " +\ //9
								"[Operand],[GroupOperand],[OrderNum], " +\ //10,11,12,
								"[GroupOrderNum],[CheckValue],[fromSQL] ) " +\ //13,14,15
								"values( %1, %2, %(15), N'%3', %4, %5, %6, %7, %8, N'%9', N'%(10)', N'%(11)', %(12), %(13), N'%(14)', N'%(16)' )"
		string sqlDelStr = "delete from [KPONotificationsWFConditions] where [ID] = %1"
		
		if( isFeature( r, 'id' ) && isDefined( r.id ) && r.id != '' )
			sqlDelStr = str.format( sqlDelStr, r.id )
			res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlDelStr, true )
		end
		
		sqlStr = str.format( sqlStr,
									r.ruleID,										//1
									(r.isGroup)?r.isGroup:'NULL',					//2
									(r.type)?r.type:'',								//3
									(r.stepID)?r.stepID:'NULL',						//4
									(r.attrID)?r.attrID:'NULL',						//5
									(r.attrType)?r.attrType:'NULL',					//6
									(r.dictID)?r.dictID:'NULL',						//7
									(r.dictField)?r.dictField:'NULL',				//8
									(r.condition)?r.condition:'',					//9
									(r.operand)?r.operand:'',						//10
									(r.groupOperand)?r.groupOperand:'',				//11
									(r.orderNum)?r.orderNum:'NULL',					//12
									(r.groupOrderNum)?r.groupOrderNum:'NULL',		//13
									(r.checkValue)?r.checkValue:'',					//14
									(r.orderNum && r.isGroup)?r.orderNum:'NULL',	//15
									(r.fromSql)?r.fromSql:''						//16
							)
		res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Change "single send" flag
	//
	List fPrototypeCahngeSingleSend = {
		{ "value", IntegerType, 'Value', false },
		{ "ruleID", IntegerType, 'RuleID', false }
	}
	function Assoc CahngeSingleSend(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "update [KPONotificationsSent] " + \
								" set [SingleSend] = %1 " + \
							 " where [RuleID] = %2"
		sqlStr = str.format( sqlStr, ( r.value == 0)?'NULL':1 , r.ruleID	)
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Get all aliaces
	//
	List fPrototypeGetAllAliaces = {
	}
	function Assoc GetAllAliaces(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "select * from [KPONotificationsAttrsMap]"
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
	// 
	// Clear detailed log
	//
	List fPrototypeClearDetailedLog = {
	}
	function Assoc ClearDetailedLog(
		Object		prgCtx, 
		Record		r )
		
		string		sqlStr = "delete from [KPONotificationsLog]"
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": res }
	end
end
