package SSCOMMON

public object Utils inherits SSCOMMON::SSCommonRoot
	private string serverName = undefined
	
	public function void _testLogger()
		Object logger = $sscommon.Logger
		logger.logInfo("Test info")
		logger.logWarning("Test warning")
		logger.logError("Test Error %nodeid%", assoc{'nodeid': 1234})
		echo("------------------------")
		
		Object logger2 = $sscommon.LoggerSubsystem.getLogger('kpofin')
		logger2.logError("Test Error %nodeid%", assoc{'nodeid': 1234})
			
	end
	
	public function string getServerName()
		if isDefined(.serverName)
			return .serverName
		end
		string res = $Kernel.SystemPreferences.GetPrefGeneral('Server')
		.serverName = res
		return .serverName
	end
	
	public function object getDBConnection()
		if isDefined($pSession) && IsFeature($pSession, 'fActive') && $pSession.fActive
			return $pSession.fDbConnect
		end

		object prgCtx=.getAdminPrgCtx()
		if isDefined(prgCtx)
			return prgCtx.fDbConnect
		end

		return undefined
	end
	
	public function object getAdminPrgCtx()
		string cnctName = $Kernel.SystemPreferences.GetPrefGeneral( 'DftConnection' )
		assoc res = $LLIApi.PrgSession.CreateNewNamed( cnctName, {'Admin', UNDEFINED, '' } )
		if !res.ok
			return undefined
		end
		return res.pSession
	end
	
	public function object getAdminPrgCtxProxy(object prgCtx)
		Integer UserID
		if IsUndefined(prgCtx)
			return .getAdminPrgCtx()
		end
		
		if ( IsFeature( prgCtx, "fUSession" ) )
			UserID = prgCtx.USession().fUserID
		elseif ( IsFeature( prgCtx, "fUserID" ) )
			UserID = prgCtx.fUserID
		else
			return .getAdminPrgCtx()
		end
		
		if UserID == 1000
			return prgCtx
		end
		
		Assoc checkVal = LLIAPI::AuthentPkg.GetProxyProgramSession( prgCtx )
		if ( checkVal.ok == TRUE )
			return checkVal.prgCtx
		else
			return .getAdminPrgCtx()
		end
	end
	
	public function boolean isEmpty(dynamic value, dynamic key = undefined)
		if isUndefined(value)
			return true
		end

		integer valueType = Type(value)

		if valueType == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return true
			end

			if isDefined(key)
				if !isFeature(value, key)
					return true
				end
				return .isEmpty(value.(key))
			else
				return length(Assoc.keys(value)) == 0
			end

		elseif valueType == RecArray.RecordType
			list values = RecArray.getRecord(value)
			if length(values) == 0
				return true
			end

			if isDefined(key)
				if !isFeature(value, key)
					return true
				end
				return .isEmpty(value.(key))
			end

			return false
		elseif .isList(value)
			if length(value) == 0
				return true
			end

			if length(value) == 1 and .isEmpty(value[1])
				return true
			end

			if isDefined(key)
				if length(value) < key
					return true
				end
				return .isEmpty(value[key])
			end

			return false
		elseif valueType == ObjectType || valueType==Frame.FrameType
			if length(value) == 0
				return true
			end

			if isDefined(key)
				if !isFeature(value, key)
					return true
				end
				return .isEmpty(value.(key))
			end

			return false
		end

		return value == '' or length(value) == 0
	end

	public function boolean isNotEmpty(dynamic value, dynamic key = undefined)
		return !.isEmpty(value, key)
	end
	
	public function boolean isString(dynamic value, string key = undefined)
		if isUndefined(value)
			return false
		end
		if isDefined(key) and Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if !isFeature(value, key)
				return false
			end
			return .isString(value.(key))
		end

		return Type(value) == StringType
	end

	public function boolean isInteger(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isInteger(value.(key))
				end
			end
		end

		return Type(value) == IntegerType
	end

	public function boolean isBoolean(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isBoolean(value.(key))
				end
			end
		end

		return Type(value) == BooleanType
	end

	public function boolean isDate(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isDate(value.(key))
				end
			end
		end

		return Type(value) == DateType
	end
	
	public function boolean isList(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if length(Assoc.keys(value)) == 0
				return false
			end

			if isDefined(key)
				if !isFeature(value, key)
					return false
				else
					return .isList(value.(key))
				end
			end
		end

		return Type(value) == ListType
	end
	
	public function boolean isAssoc(dynamic value, string key = undefined)
		if Type(value) == Assoc.AssocType
			if(.isEmpty(key))
				return true
			end

			if !isFeature(value, key)
				return false
			else
				return .isAssoc(value.(key))
			end
		elseif Type(value) == RecArray.RecordType
			if(.isEmpty(key))
				return false
			end
			if !isFeature(value, key)
				return false
			else
				return .isAssoc(value.(key))
			end
		end

		return false
	end
	
	function Assoc IsUserInGroup( \
		Object		prgCtx, \
		Integer		userID, \
		Integer		groupID )
		
		Assoc		retVal
		RecArray	arrayData
		Record		rec
		
		
		retVal.Found = False
		retVal.Ok = True
		
		arrayData = UAPI.RightsListByID( prgCtx.fUSession.fSession, userID )
		
		if IsError( arrayData )
			retVal.Ok = False
			retVal.apiError = arrayData
			retVal.ErrMsg = ""
		else
		
			for rec in arrayData
				
				if ( rec.ID == groupID ) 
					retVal.Found = True
					break
				end
			end
			
		end
		
		return retVal
	end
	
	function Assoc GetSAPDMParam(Object prgCtx, String paramName)
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		String stmt = "select ss.VALUE from SAPDM_SETTINGS ss where ss.[KEY] = (select sp.SYSTEM_ID from SAPDM_PARAMETERS sp where sp.PARAMNAME = '%1')"
		Assoc result = $SSCOMMON.Utils.execSQL( prgCtx, this, Str.Format(stmt, paramName), false)
				
		if result.ok && length(result.data) > 0 && length(result.data[1].value) > 0
			retVal.data = result.data[1].Value
		else	
			retVal.ok = false
			retVal.errMsg = Str.Format('Cannot get SAPDM settings "%1"', paramName)
		end
		return retVal
	end
	
	public function Boolean IsRecycled( Object prgCtx, Integer attachNodeID)
		string sqlStr = str.format( "select * from DTreeCore where DataID = %1 and Deleted = 1", attachNodeID )
		Assoc dbResults = $SSCommon.Utils.execSQL(prgCtx, this,sqlStr)
		if ( dbResults.ok && Length( dbResults.data ) > 0 ) 
			return true
		end
		return false
	end
	
	public function Assoc CallSAPRFCMultiParams(	Object prgCtx,
													String logSAPSystemName,
													String objName,
													String funcName,
													Assoc params,
													String returnParamName = undefined,
													List outputParams = {} )
		
		Assoc		result, retval
		String		cnctName
		Boolean		ok = true
		Dynamic		param, connection = undefined
		Object		rfcMethod = undefined;
		
		retval.ok = true
		retval.errMsg = ''
		
		if( !IsDefined( prgCtx ) )
			cnctName = $Kernel.SystemPreferences.GetPrefGeneral( 'DftConnection' )
			result = $LLIApi.PrgSession.CreateNewNamed( cnctName, {'Admin', UNDEFINED, '' } )
			prgCtx = result.pSession;
		end
		//result = $Otsapxecm.TransportUtils.ConnectToSapSystem( prgCtx, logSAPSystemName )
		result = $SAP.SapSystems.ConnectToDestination( prgCtx, logSAPSystemName )
		
		if result.OK
			connection = result.connection
		else
			retval.ok = false
			retval.errMsg = result.errMsg
			ok =false
		end
		
		if( ok )
			rfcMethod =  $SAP.RFC.New( connection, funcName )
			if IsUndefined( rfcMethod )
				retval.errMsg = "ERROR: can't create $SAP.RFC object for RFC method " + funcName + " - see thread log for more information"
				retval.ok = false
				ok = false
			end 
		end
		
		if( ok )
			for param in params
				if IsFeature( rfcMethod, param.name )
					rfcMethod.(param.name) = param.value 
				end
			end
			result = rfcMethod.Call()
			if ( result.ok == false )
				ok = false
				retval.ok = false
				retval.errMsg = ( result.message )?result.message:result.errMsg
				if IsFeature(result, "exception")
					retval.exception = result.exception
				end
			else
				if( IsDefined( returnParamName ) )
					if IsFeature(rfcMethod, returnParamName) && IsDefined( rfcMethod.(returnParamName) )
						retval.SAPreturn = rfcMethod.(returnParamName)
					end
				else
					dynamic oP
					retval.SAPreturn = Assoc.CreateAssoc()
					if( IsDefined( outputParams ) )
						for op in outputParams
							if( IsDefined( rfcMethod ) && 
								IsDefined( retval.SAPreturn ) && 
								op && 
								IsFeature( rfcMethod, op.value )  )
								
								retval.SAPreturn.( op.value ) = undefined
								Dynamic o = rfcMethod.( op.value )
								retval.SAPreturn.( op.value ) = o
							end
						end
					end
				end
			end 
		end
		
		if ( IsDefined( rfcMethod ) )
			$SAP.RFC.Delete( rfcMethod )
		end
		return retval
	end
	
	public function Assoc GetAttrsOfCategory( Object prgCtx, Integer CatID )
		
		Assoc	result
		Dynamic	AttrData, AttrDef, item, cItem
		List	RequiredChildren = {}
		
		result.OK = true
		AttrData = $LLIAPI.AttrUtil.AttrDefGet( prgCtx, CatID )
		if ( AttrData.OK )
			AttrDef = AttrData.Definition
			for item in AttrDef.Children
				if( isFeature( item, 'Children') )
					RequiredChildren = List.setAdd( RequiredChildren, item )
					for cItem in item.Children
						RequiredChildren = List.setAdd( RequiredChildren, cItem )
					end
				else
					RequiredChildren = List.setAdd( RequiredChildren, item )
				end
			end
			result.value = RequiredChildren
		else
			//result.OK = false
			//result.ErrMsg = AttrData.ErrMsg
			result.value = RequiredChildren
		end
		return result
	end
	
	public function Assoc GetCategoriesList( Object prgCtx )
		
		Assoc	result, dbResults
		String	sqlStr//, IgnoreRecycledStr = ''
		 
		//Integer				recycleBinVolume = -1
		//if ( IsDefined( $LLIAPI.DeletedItemsVolDataID ) )
			//recycleBinVolume = $LLIAPI.DeletedItemsVolDataID
		//end
		result.value = Undefined
		result.OK = true
				
		//if( recycleBinVolume > 0 )
			//IgnoreRecycledStr = " AND not OwnerID = " + Str.ValueToString( recycleBinVolume )
		//end
		sqlStr =	"Select DataID, Name from DTree where SubType=" + Str.ValueToString( $ApplTypeCategory ) + 
					//IgnoreRecycledStr + 
					" order by Name asc"
		dbResults = $SSCommon.Utils.execSQL(prgCtx, this,sqlStr)
		if ( dbResults.ok && Length( dbResults.data ) > 0 ) 
			result.value = dbResults.data
		else
			if IsError( dbResults )
				result.OK = false
				result.ErrMsg = [SSATTRIBUTES_HTML_LABEL.ERRCANNOTCATEGORYLIST];
			end
		end	
		return result
	end
	
	function List GetListSubNodes( Object prgCtx, Integer id)
		
		Object		dbConnect		=	prgCtx.fDbConnect
		List		ret				= 	{}
		Dynamic		dbResults, item, node
		String		query			=	"select DTree.DataID from DTree where DTree.ParentID = :A1"
			
		if ( dbConnect.StartTrans() )
			dbResults = CAPI.Exec( dbConnect.fConnection, query, id )
			dbConnect.EndTrans( IsNotError( dbResults ) )
		end
		
		if ( IsNotError( dbResults ) && Length( dbResults ) > 0 )
			for item in dbResults
				node = DAPI.GetNodeByID( prgCtx.fDSession.fSession, DAPI.BY_DATAID, item.DataID );
				if ( IsNotError( node ) && IsDefined( node ) )
					ret = {@ret, node}
				end
			end
		else
			ret = {}
		end
		
		return ret;
	end
	
	function List GetListAllSubNodes( Object prgCtx, Integer id)
		
		Object		dbConnect		=	prgCtx.fDbConnect
		CAPICONNECT	LLConnect		=	dbConnect.fConnection
		DAPISESSION	Ses				=	prgCtx.fDSession.fSession
		List 		ret				=	{}
		Dynamic		dbResults, item, node
		String		query			=	"select t.DataID from DTreeAncestors t where t.AncestorID = :A1 and t.DataID <> :A2 and t.DataID > 0"
		
		if ( dbConnect.StartTrans() )
			dbResults = CAPI.Exec( LLConnect, query, id, id )
			dbConnect.EndTrans( IsNotError( dbResults ) )
		end
			
		if ( IsNotError( dbResults ) && Length( dbResults ) > 0 )
			for item in dbResults
				node = DAPI.GetNodeByID( Ses, DAPI.BY_DATAID, item.DataID );
				if ( IsNotError( node ) && IsDefined( node ) )
					Ret = {@Ret, node}
				end
			end
		else
			Ret = {}
		end
		
		return Ret;
	end
	
	function Assoc execSQL(Dynamic context, Object obj, String SQLStr, Boolean Transaction = true, List param = Undefined)
		
		Assoc		ret
		Boolean		ok = true
		String		errMsg
		Integer		i, num
		Dynamic		dbConnect, dbResult, startTime, stopTime
		CAPIERR	 errHandler
		
		startTime = Date.Tick()
		
		if IsUnDefined(context) || IsError(context)
			
			ok = false
			errMsg = [SSCOMMON.ContextIsUdefined]
		else
			
			dbConnect = context.fDbConnect.fConnection
		end
		
		if (ok)
			
			errHandler = context.fDbConnect.fErrHndlr
			
			if ( Transaction )
			
				if (context.fDbConnect.StartTrans())
					
					if( isUndefined( SQLStr ) || SQLStr == "" )
						return assoc{ "ok" : false, "errMsg" : "SQL query is undefined" }
					end
					
					if IsDefined(param)
					
						dbResult = CAPI.Exec( dbConnect, SQLStr, param )
					else
						
						dbResult = CAPI.Exec( dbConnect, SQLStr )
					end
					
					if IsError(dbResult)
						
						ok = false
						
						num = CAPI.NumErrs( errHandler )
						
						for i = 1 to num
							
							errMsg += CAPI.GetDetailAt( errHandler, i )
						end
					end
					
					context.fDbConnect.EndTrans( ok )
				else
					
					ok = false
					errMsg = [SSCOMMON.CanNotStartTransaction]
				end
			else //Without trasaction
				
				if( isUndefined( SQLStr ) || SQLStr == "" )
					return assoc{ "ok" : false, "errMsg" : "SQL query is undefined" }
				end
				
				if IsDefined(param)
					
					dbResult = CAPI.Exec( dbConnect, SQLStr, param )
				else
					
					dbResult = CAPI.Exec( dbConnect, SQLStr )
				end
				
				if IsError(dbResult)
					
					ok = false
						
					num = CAPI.NumErrs(errHandler)
					
					for i = 1 to num
						
						errMsg += CAPI.GetDetailAt( errHandler, i )
					end
				end
			end
		end
		
		stopTime = ( Date.Tick() - startTime )/1000.0
		
		ret.ok = ok
		ret.time = stopTime
		ret.data = dbResult
		ret.errMsg = ( IsError( dbResult ) ) ? Error.ErrorToString( dbResult ) : errMsg
		
		return ret
	end
	
	public function Assoc execSQLN(Dynamic context, Object obj, String SQLStr, RecArray param, Boolean Transaction = true)
		
		Assoc		ret
		Boolean		ok = true
		String		errMsg
		Integer		i, num
		Dynamic		dbConnect, dbResult, startTime, stopTime
		CAPIERR		errHandler
		
		startTime = Date.Tick()
		
		if IsUnDefined(context) || IsError(context)
			
			ok = false
			errMsg = [SSCOMMON.ContextIsUdefined]
		else
			
			dbConnect = context.fDbConnect.fConnection
		end
		
		if ( ok )
			
			errHandler = context.fDbConnect.fErrHndlr
			
			if ( Transaction )
				
				if (context.fDbConnect.StartTrans())
					
					if( isUndefined( SQLStr ) || SQLStr == "" )
						return assoc{ "ok" : false, "errMsg" : "SQL query is undefined" }
					end
					
					dbResult = CAPI.ExecN(dbConnect, SQLStr, param)
					
					if IsError(dbResult)
						
						ok = false
						
						num = CAPI.NumErrs(errHandler)
						for i = 1 to num
						
							errMsg += CAPI.GetDetailAt(errHandler, i)
						end
					end
					
					context.fDbConnect.EndTrans(ok)
				else
					
					ok = false
					errMsg = [SSCOMMON.CanNotStartTransaction]
				end
			else //Without trasaction
				
				if( isUndefined( SQLStr ) || SQLStr == "" )
					return assoc{ "ok" : false, "errMsg" : "SQL query is undefined" }
				end
				
				dbResult = CAPI.ExecN( dbConnect, SQLStr, param )
				
				if IsError(dbResult)
					
					ok = false
						
					num = CAPI.NumErrs(errHandler)
					
					for i = 1 to num
						
						errMsg += CAPI.GetDetailAt( errHandler, i )
					end
				end
			end
		end
		
		stopTime = (Date.Tick() - startTime)/1000.0
		
		ret.ok = ok
		ret.time = stopTime
		ret.data = dbResult
		ret.errMsg = ( IsError( dbResult ) ) ? Error.ErrorToString( dbResult ) : errMsg
		
		return ret	
	end
	
	public function String formatErrMsg(Object thisObj, String st)
			
		String		resultStr = st
		resultStr = st + " (" + .iterateObject( thisObj, "**" ) + "**)"
		
		return resultStr;
	end
	
	public function getClassificationsList( prgCtx )
		Dynamic value
		Boolean ok = true
		String	errMsg
		string	sqlStr =   "select dtParent.[Name] + '::' + dtName.[Name] 'name', dtName.[DataID] 'value' from DTree dtName " +
						"left join DTree dtParent on dtName.ParentID = dtParent.DataID " +
						"WHERE dtName.SubType = 199 order by [name] asc"
		Assoc 	ret, \
				_class = $SSCommon.Utils.execSQL(prgCtx, this, sqlStr)
			
		if !( _class.ok )
			
			ok = false
			errMsg = _class.errMsg
		else
			
			//RecArray.InsertRecordAt( class.data, {"", Undefined}, 1 )
			value = _class.data
		end
		ret.ok = ok
		ret.errMsg = errMsg
		ret.value = value
		
		return ret
	end

	
	public function Assoc getDefaultSchedule( Integer userId = undefined, Integer agentId=undefined, String agentName=undefined )
		
		Record tmpRecord	= RecArray.CreateRecord ( { \
			"SchedID", \
			"UserID", \
			"AgentID", \
			"Enabled", \
			"MonthMask", \
			"DayMask", \
			"HourMask", \
			"MinuteMask", \
			"TimeZoneOffset", \
			"LastTime", \
			"NextTime", \
			"ParamInt1", \
			"ParamInt2", \
			"ParamStr3", \
			"ParamStr4", \
			"ReportID", \
			"ReportOptions", \
			"TransportID", \
			"MsgType", \
			"MsgAddress", \
			"AgentName" } );
		
		Assoc schedule			= Assoc.FromRecord( tmpRecord );	
		schedule.UserID			= userId			// user who owns the agent
		schedule.AgentID		= agentId			// the agents id
		schedule.MonthMask		= 0					// not used
		schedule.DayMask		= 127				// every day
		schedule.HourMask		= 8					// at 3 am
		schedule.MinuteMask		= 1					// 
		schedule.TimeZoneOffset = 0
		schedule.Enabled		= 0					// off by default
		schedule.ParamInt1		= 0
		schedule.AgentName		= agentName
		return schedule
	end
	
	// copied from WebNotify
	//
	// Looks in the args assoc for keys in the format 'd'|'h'|'m' + 'mask_' + Integer
	// that represent checkboxes passed in from the HTML page
	//
	// Converts the keys that are found to their corresponding position in the bitmask
	// and toggles them on
	//
	// Common usage is:
	//		sched.DayMask = ._CrackMask( a, 'd', 1 )
	//		sched.HourMask = ._CrackMask( a, 'h', 1 )
	//		sched.MinuteMask = ._CrackMask( a, 'm', 1 )
	//
	function Integer _CrackMask( Assoc a, String s, Integer n )
		
		Dynamic		x
		
		Integer		mask = 0
		String		maskName = s + 'mask' + Str.String( n ) + '_'
		Integer		maskLen = Length( maskName )
		Integer		maskOff = maskLen + 1
		
		for x in Assoc.Keys( a )
			if Str.Cmp( maskName, x, maskLen ) == 0
				mask = mask | ( 1 << Str.StringToValue( x[ maskOff: ] ) )
			end		
		end
		
		if mask == 0
			switch s
				case 'd'
					.fError = [WebNotify_ErrMsg.NoDaysSpecifiedInSchedule]
				end
				
				case 'h'
					.fError = [WebNotify_ErrMsg.NoHoursSpecifiedInSchedule]
				end
				
				case 'm'
					.fError = [WebNotify_ErrMsg.NoMinutesSpecifiedInSchedule]
				end
			end
		end
		
		return mask
	end

	// copied from webnotify
	//
	// Creates an Assoc that represents a mask used to enable/disable the
	// checkboxes in the HTML
	//
	// nMask = Number of bits in the mask (7=days, 24=hours, 12=minutes (on the fives)
	// mask =  bitmask representing the selection
	//
	// Common usage is:
	//		.fDMask = ._MakeMask( 7, sched.DayMask )
	//		.fHMask = ._MakeMask( 24, sched.HourMask )
	//		.fMMask = ._MakeMask( 12, sched.MinuteMask )
	//
	function Assoc _MakeMask( Integer nMask, Integer mask )
		
		Integer		n
		Assoc		outMask = Assoc.CreateAssoc( '' )
		
		for n = 0 to ( nMask - 1 )
			if ( mask & 1 ) != 0
				outMask.( n ) = 'CHECKED'
			end
			
			mask = mask >> 1
		end
		
		return outMask
	end
		
	public function Assoc getDocIDByBarcode(Object prgCtx = undefined, Dynamic barcode = undefined )
		
		if ( !Isdefined( prgCtx ) )
			prgCtx = $sscommon.Utils.GetAdminPrgCtx();
		end
		Assoc	ret;
		String	bc = ( Type( barcode ) == StringType )?barcode:Str.ValueToString( barcode );
		String	errMsg = "", \
				sqlStr = "Select * from SSBARCODE_DATA where BARCODEID = N'" + bc + "'";
		Boolean	ok = true;
		Integer	dataID = undefined;
		Dynamic	res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr );
		
		if ( res.OK && Length( res.data ) > 0 )
			ok = true;
			errMsg = "";
			dataID = res.data[1].DATAID;
		else
			if ( res.OK && Length( res.data ) <= 0 )
				errMsg = [SSCOMMON.DocumentByBarcodeNoFind];
			else
				errMsg = res.errMsg;
			end
			ok = false;
			dataID = undefined;
		end
		ret.OK = ok
		ret.errMsg = errMsg
		ret.dataID = dataID;
		return ret;
	end
	
	public function Boolean getInstallObjectStatus( Object prgCtx, Dynamic data )
		
		Boolean ret = true;
		String	sqlCheck
		Dynamic res
		if( data.DBObjectType == "table" )
			sqlCheck = "IF OBJECT_ID (N'" + data.DBObjectName + "', N'U') IS NOT NULL SELECT 1 AS res ELSE SELECT 0 AS res"
		end
		if( data.DBObjectType == "sp" )
			sqlCheck = "IF  EXISTS ( SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[" + data.DBObjectName + "]') AND type in (N'P', N'PC') ) SELECT 1 AS res ELSE SELECT 0 AS res"
		end
		if( data.DBObjectType == "view" )
			sqlCheck = "IF EXISTS ( SELECT * FROM sys.views WHERE object_id = OBJECT_ID(N'[" + data.DBObjectName + "]') ) SELECT 1 AS res ELSE SELECT 0 AS res"
		end
		if( data.DBObjectType == "index" )
			String oN = data.DBObjectName;
			List N = Str.Elements( oN, ':' );
			sqlCheck = "IF EXISTS ( SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[" + N[2] + "]')  AND name = N'" + N[1] + "' ) SELECT 1 AS res ELSE SELECT 0 AS res"
		end
		if( data.DBObjectType == "function" )
			sqlCheck = "IF  EXISTS ( SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[" + data.DBObjectName + "]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT') ) SELECT 1 AS res ELSE SELECT 0 AS res"
		end
		if( data.DBObjectType == "sequence" )
			sqlCheck = "IF  EXISTS ( SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[" + data.DBObjectName + "]') AND type = 'SO' ) SELECT 1 AS res ELSE SELECT 0 AS res"
		end
		res = $SSCommon.Utils.execSQL(prgCtx, this, sqlCheck, false )
		
		ret = res.data[1].res
		return ret
	end
	
	public function Assoc getNodeClassifications(Object prgCtx, Integer nodeID, Boolean needParentClassification = false)
		
		Assoc ret
		ret.OK = true
		ret.errMsg = Undefined
		ret.value = undefined
		
		Assoc exeRes
		
		String SQLstmt = ""
		
		if needParentClassification
			
			SQLstmt += " select DTree.ParentID CID from LLClassify LLClassify " 
			SQLstmt += " INNER JOIN DTree on DTree.DataID = LLClassify.CID "
			SQLstmt += " WHERE LLClassify.ID = " + Str.String(nodeID) 
			SQLstmt += " and LLClassify.UserClassified = 'true' and LLClassify.Status = 'accepted'"
		else
			
			SQLstmt += " select LLClassify.CID from LLClassify LLClassify WHERE LLClassify.ID = " + Str.String(nodeID) 
			SQLstmt += " and LLClassify.UserClassified = 'true' and LLClassify.Status = 'accepted'"
		end
		
		exeRes = $SSCommon.Utils.execSQL(prgCtx, this, SQLstmt)
		
		if !( exeRes.ok ) 
			
			ret.OK = false
			ret.errmsg = [SSCOMMON.ErrCanNotGetNodeClassifications] + " " + exeRes.errMsg
			ret.SQLstmt = SQLstmt
		else
			
			ret.value = {}
			Dynamic i
			
			for i in exeRes.data
			
				ret.value = {@ret.value, i.CID}
			end
		end	
		
		return ret
	end
	
	public function Assoc getParentNode( Object prgCtx, Dynamic node )
		Assoc ret;
		Dynamic	parentNode;
		Integer	parentId;
		ret.OK = true;
		ret.errMsg = "";
		if( IsNotError( node ) && IsDefined( node ) )
			parentId	=	node.pPARENTID;
			parentNode	=	DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID , parentId );
			if ( IsDefined( parentNode ) && IsNotError( parentNode ) )
				ret.value = parentNode;
			else
				ret.OK = false;
				ret.errMsg = $SSCOMMON.Utils.formatErrMsg( this, "Parent node is undefined" );
			end
		else
			ret.OK = false;
			ret.errMsg = $SSCOMMON.Utils.formatErrMsg( this, "Assigned node is undefined" );
		end
		return ret;
	end
	
	public function String getScriptFromFile(String fileName)
		
		String res = '', s
		File f = File.Open( fileName, File.ReadMode )
		
		if ( !IsError( f ) )
			for ( s = File.Read( f ); \
				s != File.E_Eof; \
				s = File.Read( f ) )
				
				res += s + ' '
			end		
			File.Close( f )
		end	
		
		return res
	end
	
	public function Assoc getSystemTypes(Integer ApplType = Undefined)
		
		Dynamic	llnode, WebNode, llNodes = $LLIApi.LLNodeSubsystem.GetItems()
		Assoc	assTypes
		Object	prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		for llnode in llNodes
			WebNode = $WebNode.WebNodes.GetItem(llnode.fSubType)
			if IsDefined(ApplType)
				if llnode.fApplTypes[1] == ApplType
					assTypes.(llnode.fSubType) = Assoc.CreateAssoc()
					assTypes.(llnode.fSubType).name = llnode.fName
					assTypes.(llnode.fSubType).subtype = llnode.fSubType
					assTypes.(llnode.fSubType).gif = WebNode.fGIF
					assTypes.(llnode.fSubType).RootNodeID = undefined
					String sqlStr = "select NodeID from  SSDocumentsCreatedSettings where SubType = " + Str.ValueToString( llnode.fSubType )
					Assoc	dat = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
					if( dat.OK && Length( dat.data ) > 0 )
						assTypes.(llnode.fSubType).RootNodeID = dat.data[1].NodeID
					end	
				end
			else
				assTypes.(llnode.fSubType) = Assoc.CreateAssoc()
				assTypes.(llnode.fSubType).name = llnode.fName
				assTypes.(llnode.fSubType).subtype = llnode.fSubType
				assTypes.(llnode.fSubType).gif = WebNode.fGIF
				assTypes.(llnode.fSubType).RootNodeID = undefined
			end
		end
		
		return assTypes
	end
	
	public function Assoc getUploadSettings(Object prgCtx)
		
		Assoc retValue = Assoc.CreateAssoc()
		retValue.ok = false
		retValue.errMsg = "Unable to get settings."
		
		Dynamic exeRes = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'uploadsettings', 'settings')
		
		if isUndefined( exeRes ) or isError( exeRes )
			return retValue
		end
		
		Assoc settings = Str.StringToValue( exeRes )
		
		if isError(settings)  or Type(settings)	!= Assoc.AssocType
			return retValue	
		end
		
		retValue.ok = true
		retValue.errMsg = Undefined
		retValue.settings = settings
		
		return retValue
	end
	
	public function String iterateObject(Object obj, String st)
		
		String		resultStr = st
		
		if IsFeature(obj, "OSParent")
			
			if isDefined(obj.OSName) && (obj.OSName != "")
				
				resultStr += obj.OSName
			end
			
			if IsFeature(obj, "OSParent") && IsDefined(obj.OSParent)
				
				resultStr += iterateObject(obj.OSParent, "->")
			end
		end
		
		return resultStr;
	end
	
	public function Assoc sendJSON(Dynamic context, Object obj, String JSONStr = "")
		
		Assoc		ret
		Boolean		ok = true
		String		headerString = "Pragma: no-cache" + Web.CRLF + \
					"Cache-Control: no-cache" + Web.CRLF + \
					"Content-Type: application/json; charset=utf-8" + ( Web.CRLF + Web.CRLF )
		
		if IsUndefined(context) || IsError(context)
			
			ok = false
		end
		
		if IsUndefined(obj) || IsError(obj)
			
			ok = false
		end
		
		if (ok)
			
			Web.Write( context, headerString + JSONStr + ( Web.CRLF + Web.CRLF ) )
			
			if ( Type( context ) == Socket.SocketType )
				
				Socket.Close( context )
				obj.fSocketClosed = true
			end
		end	
		
		ret.ok = ok
		ret.errMsg = Undefined
		ret.JSONStr = JSONStr //add 08.10.2019 voropm
		
		return ret
	end
	
	public function Assoc sendResponse(Dynamic context, Object obj, String responseText = "")
		
		Assoc		ret
		Boolean		ok = true
		String		headerString = "Pragma: no-cache" + Web.CRLF + \
								"Cache-Control: no-cache" + Web.CRLF + \
								"Content-Type: text/plain; charset=utf-8" + ( Web.CRLF + Web.CRLF )
		
		if IsUndefined( context ) || IsError( context )
			
			ok = false
		end
		
		if IsUndefined( obj ) || IsError( obj )
			
			ok = false
		end
		
		if (ok)
			
			Web.Write( context, headerString + responseText )
			
			if ( Type( context ) == Socket.SocketType )
				
				Socket.Close( context )
				obj.fSocketClosed = true
			end
		end	
		
		ret.ok = ok
		ret.errMsg = Undefined
		
		return ret	
	end

	script toJSON
		
		function String toJSON( Dynamic val , Boolean eraseNulls = false , Assoc lvals = Assoc.CreateAssoc()) 
			
			String retVal =""
			
			If Assoc.IsKey(lvals, val ) 
				
				return '"[' + DataTypeName( Type( val ) ) + ':?]"' 
			end
			
			switch Type( val )
				
				case RecArray.RecordType, Assoc.AssocType
					
					lvals.(val) = Undefined
					
					retVal += "{"
						
						String ValStr,KeyStr
						String comma = ""
						
						Dynamic Key
						for Key in getFields( val )
						
							KeyStr = Str.String( key )
							KeyStr = Str.ReplaceAll( KeyStr, '\', '\\' )
							KeyStr = Str.ReplaceAll( KeyStr, '"', '\"' )
							KeyStr = '"' + KeyStr + '"'
							
							ValStr = toJSON ( val.(key) , eraseNulls , lvals)
							
							If IsDefined( ValStr )
							
								retVal += comma + KeyStr + ":" + ValStr
								comma = ", "
							end
						end
					
					retVal += "}"
					Assoc.Delete( lvals, val )
				end
				
				case RecArray.RecArrayType, ListType
					
					retVal += "["
						
						String ValStr
						String comma = ""
						
						Dynamic e
						for e in val 
							
							ValStr = toJSON ( e , eraseNulls , lvals)
							If IsDefined( ValStr )
								
								retVal += comma +  ValStr
								comma = ", "
							end
						end
					
					retVal += "]"	
				end
				
				case StringType
					
					if (val[1] == "&")
						
						retVal = val[2:]
						
					else
						retVal = Str.ReplaceAll( val, '\', '\\' )
						retVal = Str.ReplaceAll( retVal, '"', '\"' )
						retVal = '"' +  retVal + '"'
					end
				end	
				
				case IntegerType, RealType, LongType, BooleanType
				
					retVal = Str.String( val )
				end
				
				case Core.DateType
				
					retVal = '"' + Date.DateToString( val, "%d%m%Y %H:%M" ) + '"'
				end
				
				case UndefinedType
				
					retVal = (eraseNulls)? Undefined : "null"
				end
				
				default //ErrorType
					
					retVal = '"' +  Str.String( val ) + '"'
				end	
			end
			
			return retVal
		end
		
		function List getFields(Dynamic FielduableValue )
			
			switch Type( FielduableValue )
				
				case Assoc.AssocType
					
					return Assoc.Keys( FielduableValue )
				end
				
				case RecArray.RecordType
					
					return RecArray.FieldNames( FielduableValue )
				end
			end
			
			return {}
		end
	endscript
	
	public function Assoc toLog(Object prgCtx, Object obj = Undefined, String moduleName = "Unknown", Integer level = 1, String msg = "")
		
		Boolean	ok = true
		Dynamic		dbConnect, dbResult
		String		objStr
		Assoc		ret
		
		if IsUnDefined( prgCtx ) || IsError( prgCtx )
			
			prgCtx = $DOCTEMPLATES.Util.GetAdminPrgCtx(Undefined)
			dbConnect = prgCtx.fDbConnect.fConnection
		else
			
			dbConnect = prgCtx.fDbConnect.fConnection
		end	
		
		if ( ok )
			
			if IsUnDefined( obj ) || IsError( obj )
				
				objStr = [SSCOMMON.Unknown]	
			else
				
				if IsFeature( obj, "fName" )
					
					objStr = obj.fName
				else
					
					objStr = [SSCOMMON.Unknown]	
				end
			end
			
			if ( prgCtx.fDbConnect.StartTrans() )
				
				dbResult = CAPI.Exec( dbConnect, "INSERT INTO SSCommonLogTable VALUES(:A1,:A2,:A3,:A4,:A5)", Date.Now(), Str.Upper(moduleName), objStr, level, msg )
				
				if IsError(dbResult)
					
					ok = false
				end
				
				prgCtx.fDbConnect.EndTrans( dbResult )
			end
		end
		
		ret.ok = ok
		ret.errMsg = Undefined
		
		return ret
	end
	
	function Assoc CreateCompoundDoc(Object prgCtx, Integer templateID, Integer ParentID, String newName)
		
		Assoc		retval
		DAPINODE	binderVolNode, templateNode
		Boolean		ok = true
		String		errMsg = ""
		retval.compoundNode = Undefined
		
		Assoc		templateClassification,	templateCategories, createInfo, status
		Dynamic		classf
		DAPISESSION	dSession = prgCtx.Dsession().fSession
		Object llNodeTemplate
		
		binderVolNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, ParentID )
		
		if !IsError( binderVolNode )
			
			templateNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, templateID )
			
			if IsNotError( templateNode ) 
				
				llNodeTemplate = $LLIAPI.LLNodeSubsystem.GetItem( templateNode.pSubType )
				
				templateClassification = $DOCTEMPLATES.Util.GetClassifications( prgCtx, templateNode, true )
				
				if !templateClassification.ok
					errMsg = 'CreateCompoundDoc: ' + templateClassification.ErrMsg
					ok = false
				end
				
				templateCategories = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, templateNode, true )
				
				if !templateCategories.ok
					errMsg = 'CreateCompoundDoc: ' + templateCategories.ErrMsg
					ok = false
				end
				
				if ok
					
					if Length( Str.Trim(newname ) ) == 0
						newname = templateNode.pName
					end
					
					status = llNodeTemplate.NodeAlloc( binderVolNode, newName )
					
					if !( status.ok )
						errMsg = 'CreateCompoundDoc: ' + status.ErrMsg
						ok = false
					else
						// add additional option to node
						status.Node.pExtendedData = templateNode.pExtendedData
						createInfo.AttrDataObj = templateCategories.AttrData
						
						status = llNodeTemplate.NodeCreate( status.Node, binderVolNode, createInfo, false, Undefined )
						
						if ( status.ok )
							
							for classf in templateClassification.data
								
								$DOCTEMPLATES.Util.SetClassification( prgCtx, status.node, classf, false )
							end
							
							retval.node = status.node
							retval.nodeId = status.node.pID
						else
							
							errMsg = 'CreateCompoundDoc: ' + status.ErrMsg
							ok = false
						end
					end
				end	
			else
				errMsg = 'CreateCompoundDoc: template node not found'
				ok = false
			end
		else
			ok = false
			errMsg = 'CreateCompoundDoc: parent node not found'
		end
		
		retval.ok = ok
		retval.errMsg = errMsg
		
		return retval
	end
	
	function Assoc checkingSettingsAttribute(Assoc settings, String attr)
		
		Assoc retval
		Boolean ok = true
		String errMsg = ""
		
		if !isFeature(settings, attr)
			ok = false
			errMsg = 'Specified field is missing in the settings: '+ attr
		end
		if !IsDefined(settings.attr) && Length(settings.attr) == 0
			ok = false
			errMsg = 'no value specified for the attribute: '+ attr
		end
		
		retval.ok = ok
		retval.errMsg = errMsg
		
		return retval
	end
	
	function List GetAttributeValueFromCategory(Dynamic attrData, Integer catId, Integer attrId)
		
		Dynamic	cat, attr, attrDef,
				attrDefData = attrData.fDefinitions,
				defineDocCategories = attrData.AttrGroupList()
		
		for cat in defineDocCategories
			for attr in attrData.fData.( cat ).values[ 1 ]
				for attrDef in attrDefData.( cat ).Children
					
					if ( attrDef.ID == attr.ID )
						if ( cat[ 1 ] == catId && attr.ID == attrId )
							return attr.Values
						end
					end
				end
			end
		end
		
		return {}
	end
	
	function Dynamic SetAttributeValueFromCategory(Dynamic attrData, Integer catId, Integer attrId, List vals)
		
		Dynamic	cat, attr, attrDef,
				attrDefData = attrData.fDefinitions,
				defineDocCategories = attrData.AttrGroupList()
		
		for cat in defineDocCategories
			for attr in attrData.fData.( cat ).values[ 1 ]
				for attrDef in attrDefData.( cat ).Children
					
					if ( attrDef.ID == attr.ID )
						if ( cat[ 1 ] == catId && attr.ID == attrId )
							
							attr.Values = vals
							return attrData
						end
					end
				end
			end
		end
		
		return undefined
	end
	
	
	function Assoc GetAttrValues(Dynamic attrData, Integer categoryID)
		Assoc retVal = Assoc.CreateAssoc()
		
		Dynamic		catDefList, attrValueToSet
		//Loop over node categories
		for catDefList in Assoc.Keys( attrData.fDefinitions )
			
			// Check if category is right category to update
			if ( categoryID in catDefList)
				
				// Loop over category attributes
				for attrValueToSet in attrData.fData.( catDefList ).Values[ 1 ]
					retVal.(attrValueToSet.ID) = attrValueToSet.Values
				end
			end
		end
		return retVal
	end
	
	function Assoc GetAttrDefAndValues(Dynamic attrData, Integer categoryID)
		Assoc retVal = Assoc.CreateAssoc()
		
		Dynamic		catDefList, attrValueToSet
		//Loop over node categories
		for catDefList in Assoc.Keys( attrData.fDefinitions )
			
			// Check if category is right category to update
			if ( categoryID in catDefList)
				
				// Loop over category attributes
				for attrValueToSet in attrData.fDefinitions.( catDefList ).Children
					if( !isDefined( attrValueToSet ) )
						continue
					end
					if( isDefined( attrValueToSet ) && isFeature( attrValueToSet, "ID") )
						retVal.(attrValueToSet.ID) = attrValueToSet
					end
					if( isFeature( attrData.fData, catDefList ) )
						retVal.(attrValueToSet.ID).values = attrData.fData.( catDefList ).Values[1].(attrValueToSet.ID).Values
					end
				end
			end
		end
		return retVal
	end
	
	function Assoc SetAttrValue(Dynamic attrData, Integer categoryID, Integer attrID, Dynamic attrValue)
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		Dynamic		catDefList, attrValueToSet
		//Loop over node categories
		for catDefList in Assoc.Keys( attrData.fDefinitions )
			
			// Check if category is right category to update
			if ( categoryID in catDefList)
				Assoc AttrDefAndValues = .GetAttrDefAndValues(attrData, categoryID)
				// Loop over category attributes
				if( !isFeature ( attrData.fData, catDefList ) )
					continue
				end
				for attrValueToSet in attrData.fData.( catDefList ).Values[ 1 ]
					
					// if found right attribute
					if (attrValueToSet.ID == attrID)
						Record newRecord = RecArray.CreateRecord(RecArray.FieldNames(attrData.fValueChanges))
						newRecord.Key = Str.Format("%1[%2].%3[%4]", 
								attrData.fDefinitions.(catDefList).DisplayName,
								attrData.fDefinitions.(catDefList).NumRows,
								AttrDefAndValues.(attrID).DisplayName,
								AttrDefAndValues.(attrID).NumRows )
						newRecord.Old = attrValueToSet.Values[1]
						newRecord.New = attrValue
						newRecord.CatID = categoryID
						newRecord.AttrID = attrID
						
						RecArray.AddRecord(attrData.fValueChanges, 	RecArray.GetRecord(newRecord))
							
						attrValueToSet.Values = { attrValue }
						
					end
				end
			end
		end
		
		retVal.ok = true
		return retVal
	end
	
	//write log file with timestamp
	function void AgentLog( Dynamic errMsg, String logFileName, integer level = 1 )
		// level = 0 - no loging
		if( level > 0 )
			File		logFile
			Dynamic		result
			String		writeStr
			String		logDir = File.GetPath(logFileName)
			if !(Type(errMsg) == StringType)
				errMsg = Str.ValueToString(errMsg)
			end
			// check wether the dir exists
			if !File.Exists( logDir )
				File.Create( logDir )
			end
			
			// check wether the file exists
			if ( File.Exists( logFileName ) )
				logFile = File.OpenStream( logFileName, File.AppendMode )
			else
				if ( File.Create( logFileName ) )
					logFile  = File.OpenStream( logFileName, File.WriteMode)
				end	
			end
			
			writeStr = Date.DateToString(Date.Now(), "%d.%m.%Y %H:%M:%S ") + Str.Tab() + errMsg + Str.EOL()
			
			// write to log file
			if IsDefined( logFile ) && !IsError( logFile )
				result = File.Write( logFile, writeStr )
				if !IsError( result )
					if !( File.Close( logFile ) )
						echo( Str.Format( [DbWizAPI_ErrMsg.ErrorClosingLogFile1] , logFileName ) )
					end
				else
					File.Close( logFile )
					echo( Str.Format( [DbWizAPI_ErrMsg.ErrorWritingToLogFile1], logFileName ) )
					echo(result)
				end
			else
				echo(Str.Format( [DbWizAPI_ErrMsg.ErrorWritingToTheLogFileUnableToOpenFile1], logFileName ) )
				echo( logFile )
			end
		end
	end
	
	override script GetDocumentTypes //16.10
		function List GetDocumentTypes( \
			Object	prgCtx, \
			List	rootIds, \
			List	subTypes,\
			\ //OVERRIDE BEGIN PAWDPATCHES ( ADDED )
			Dynamic createParentID = Undefined \
			\ //OVERRIDE BEGIN PAWDPATCHES
			)
			// OVERRIDE IN MODULE PAWDPATCHES ( ADDED )
			
			Integer	rootId
			Integer	subType
			Assoc	filter
			Assoc	vol
			Assoc	retTemplates
			Assoc	retClass, retAvailebleClass
			Object	item
			Object	dbConnect
			String	stStr
			String	volStr 
			List	tempVolume//, avClass = {}
			
			List	resultAll = {}
			List	volumes = {}
			List	avResult={}, resultAv={}, result = {}
			Dynamic	av
		
			//OVERRIDE BEGIN PAWDPATCHES ( ADDED )
	
			dbConnect	=	prgCtx.fDbConnect
			
			CAPICONNECT			LLConnect	=	dbConnect.fConnection
			
			Dynamic 			exeRes
			String				getRootNodesSql =  " DECLARE @sqlfrom NVARCHAR(MAX);"
								getRootNodesSql += " DECLARE @sql NVARCHAR(MAX);"
								getRootNodesSql += " DECLARE @pID NVARCHAR(12);"	
								getRootNodesSql += " SET @pID = '%1';"//371963
								getRootNodesSql += " SET @sqlfrom = 'from DTree where DataID in ( select LLClassify.CID from LLClassify LLClassify"
								getRootNodesSql += " WHERE LLClassify.ID = ' + @pID + ' and LLClassify.UserClassified = ''true'')';"
								getRootNodesSql += " SET @sql = 'select DataID ' + @sqlfrom +' and DataID not in ( select ParentID ' + @sqlfrom + ' )';"
								getRootNodesSql += " EXEC sp_executesql @sql;"
			Boolean				RootIdsIsFind = False
			
			getRootNodesSql = Str.Format( getRootNodesSql, Math.Abs( createParentID ) )
			exeRes = CAPI.Exec( LLConnect, getRootNodesSql )
			
			if ( subTypes[1] <> 136 )
			
				if( IsDefined( exeRes ) && IsNotError( exeRes ) && Length( exeRes ) > 0 )
				
					rootIds = { exeRes[1].DataID }
					RootIdsIsFind = True
				end
			else
				
				Dynamic cl
				
				if( IsDefined( exeRes ) && IsNotError( exeRes ) && Length( exeRes ) > 0 )
					
					for cl in exeRes
					
						rootIds = List.SetAdd( rootIds, cl.DataID )
					end
					RootIdsIsFind = True
				end
			end
			
			//OVERRIDE END PAWDPATCHES ( ADDED )
			
			// In CLM the root Binder is a volume. We must also include objects witch are stored inside these volumes
			
			for subType in subTypes
			
				item = $DocTemplates.DoctemplatesSubsystem.GetItem( subType )
				
				if ( IsDefined ( item ) ) 
					
					tempVolume = item.GetTemplatesVolumes( prgCtx, subType )
					
					if IsDefined( tempVolume )
						
						volumes = { @volumes, @tempVolume }
					end
				end
			end
		
			if ( Length( volumes ) < 1 )
				
				vol = $Doctemplates.Util.GetDocumentTemplateVol ( prgCtx )
				
				if ( vol.ok )
					
					volumes = { vol.docTemplateVol.pId, -vol.docTemplateVol.pId }
				end
			end
			filter.docVols = volumes
			filter.SubTypes = subTypes
			dbConnect = prgCtx.fDbConnect	
						
			for rootId in rootIds
					
				// Get all ( Classified by rootId ) Obj from TemplVol 
		
				stStr = Str.Catenate( subTypes, "," )
				stStr = stStr[:-2]
				volStr = Str.Catenate( volumes, "," )
				volStr = volStr[:-2]
				retTemplates = $LLIAPI.NodeUtil.ListNodes( prgCtx, \
								Str.Format( "d.OwnerID in ( %1 ) and d.SubType in ( %2 ) and c.ID=d.DataID AND lower( c.Status ) = 'accepted' and a.DataID=c.CID AND ( a.AncestorID = :A3 )", volStr, stStr ), \
								{ rootId }, \
								Str.Format( 'WebNodes d, LLClassify c, (select DataID, AncestorID from DTreeAncestors where AncestorID = %1 )', rootId ), \
								{ "d.DataID", "d.PermID", "d.Name", "d.SubType", "c.CID", "d.DComment", "d.GIF", "d.MimeType", "d.Major" } )
				
				if ( retTemplates.ok == TRUE && Length( retTemplates.Contents ) > 0 && ( $TypeDocument in subTypes ) )
				
					retTemplates = $Doctemplates.Util._FilterAdvancedVersionWithoutMajor( retTemplates.contents )
				end
				
				if ( ( retTemplates.ok ) && Length( retTemplates.Contents ) > 0 )		
						
					// Get used Classifications for the templates and check the permissions
					// Get All Classifications under Root
					
					//OVERRIDE BEGIN PAWDPATCHES ( ADDED )
			
					if( !RootIdsIsFind )
						// NEW REQUEST RESTRICTED RootNodes
						retClass = $LLIAPI.NodeUtil.ListNodes( prgCtx, \
									"d.DataID = a.DataID AND ( a.AncestorID = :A1 ) AND d.SubType in ( 1,196,199 )", \
									{  rootId }, \
									Str.Format( 'DTree d, (select DataID, AncestorID from DTreeAncestors where AncestorID = %1 )', rootId ), \
									{ "d.DataID", "d.PermID", "d.ParentID", "d.Name" } )
								
						//retAvailebleClass	
						retAvailebleClass = $LLIAPI.NodeUtil.ListNodes( prgCtx, \
									"d.DataID = a.DataID AND ( a.AncestorID = :A1 ) AND d.SubType in ( 1,196,199 )" + \
									" and d.DataID in ( select d.ParentID from DTree d, (select DataID, AncestorID from DTreeAncestors " + \
									" where AncestorID = " + Str.ValueToString( rootId ) + " ) a where d.DataID = a.DataID AND " + \
									"( a.AncestorID = " + Str.ValueToString( rootId ) + " ) AND d.SubType in ( 1,196,199 ) )", \
									\
									{  rootId }, \
									Str.Format( 'DTree d, (select DataID, AncestorID from DTreeAncestors where AncestorID = %1 )', rootId ), \
									{ "d.DataID", "d.PermID", "d.ParentID", "d.Name" } )
					else
					
						// OLD REQUEST 
						retClass = $LLIAPI.NodeUtil.ListNodes( prgCtx, \
									"d.DataID = a.DataID AND ( a.AncestorID = :A1 ) AND d.SubType in ( 1,196,199 )", \
									{  rootId }, \
									Str.Format( 'DTree d, (select DataID, AncestorID from DTreeAncestors where AncestorID = %1 )', rootId ), \
									{ "d.DataID", "d.PermID", "d.ParentID", "d.Name" } )
					end
					
					//OVERRIDE END PAWDPATCHES ( ADDED )
	
					//OVERRIDE BEGIN PAWDPATCHES ( COMMENTED )
					
					//retClass = $LLIAPI.NodeUtil.ListNodes( prgCtx, \
					//				"d.DataID = a.DataID AND ( a.AncestorID = :A1 ) AND d.SubType in ( 1,196,199 )", \
					//				{  rootId }, \
					//				Str.Format( 'DTree d, (select DataID, AncestorID from DTreeAncestors where AncestorID = %1 )', rootId ), \
					//				{ "d.DataID", "d.PermID", "d.ParentID", "d.Name" } )
					
					//OVERRIDE END PAWDPATCHES ( COMMENTED )
					
					if ( retClass.ok )
					
						result = BuildTrees( retTemplates.Contents, retClass.Contents, rootId )								
						resultAv = BuildTrees( retTemplates.Contents, retAvailebleClass.Contents, rootId );
						
						for av in resultAv
							avResult = List.setAdd( avResult, av.id );
						end
						
					end
				end			
				
				//OVERRIDE BEGIN PAWDPATCHES ( ADDED )
			
				Boolean CheckDeepMoreOne = false;
				Integer ii = 1;
				for( ii = 1; ii<=Length( result ); ii+=1 )
					Dynamic	cel = result[ii];
					if( cel.deep > 0) 
						CheckDeepMoreOne = true;
						break;
					end
				end

				List tmpList = {};
				for( ii = 1; ii<=Length( result ); ii+=1 )
					
					Dynamic	el = result[ii];
					if( CheckDeepMoreOne )
						if( el.deep == 1 ) // && el.childCount > 0
							
							if( !RootIdsIsFind  )
								if( el.id in avResult )
								else
									result[ii].childCount = 0;
									//result[ii].name = "(No templates) " + result[ii].name;
								end
							end
							tmpList = { @tmpList, result[ii] }
						end
					else
						tmpList = { @tmpList, result[ii] }
					end
				end
				
				List tT = {};
				Dynamic t
				
				//Assoc FirstAssoc = Assoc.CreateAssoc();
				//FirstAssoc.id = undefined;
				//FirstAssoc.name = '';
				//FirstAssoc.childCount = 0;
				//tT = List.SetAdd( tT, FirstAssoc );
				
				 
				for t in tmpList
					if( t.childCount > 0 )
						tT = List.SetAdd( tT, t );
					end
				end
				for t in tmpList
					if( t.childCount == 0 )
						tT = List.SetAdd( tT, t );
					end
				end
				
				result = tT//tmpList
				
				//OVERRIDE END PAWDPATCHES ( ADDED )
				
				resultAll = { @resultAll, @result }
			end
			
			_BindDocumentTypesMultilingualValue( prgCtx, resultAll )
			
			return resultAll
		end
		 
		function Void _BindDocumentTypesMultilingualValue(\
			Object		prgCtx,\
			List		docTypes )

			String		echoThisName = "DocTemplates.Util._BindDocumentTypesMultilingualValue"
	
			Dynamic		checkVal
			Assoc		thisDocType
			Assoc		thisTemplate
	
			Dynamic		classificationNode
			Dynamic		templateNode
	
	
			for thisDocType in docTypes
	
				if ( IsFeature( thisDocType, "nodeRec" ) && IsDefined( thisDocType.nodeRec ) )
	
					//
					// Get the pMultilingual value
					//
					classificationNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, thisDocType.nodeRec.DATAID )
	
					if ( IsNotError( classificationNode ) )
	
						//
						// Extract names
						//
						checkVal = $LLIAPI.LanguagePkg.ExtractNamesFromNode( prgCtx, classificationNode )
	
						//
						// Get preferred value for name, and modify thisDocType.name, nodeRec.NAME
						//			
	
						if ( checkVal.ok )
	
							checkVal = $Doctemplates.Util.GetMultilingualValue( prgCtx, checkVal.names )
	
							if ( checkVal.ok && Length( checkVal.mlValue ) > 0 )
	
								thisDocType.name = checkVal.mlValue
								thisDocType.nodeRec.NAME = checkVal.mlValue
								echoDebug( 
									Str.Format( "DEBUG: %1 binding multilingual name to classification object. id=[%2] mlValue=[%3]", 
							echoThisName, 
							thisDocType.nodeRec.DATAID, 
							checkVal.mlValue ) )
	
	
							end
	
						end
	
						//
						// Extract comments
						//
						checkVal = $LLIAPI.LanguagePkg.ExtractCommentsFromNode( prgCtx, classificationNode )
	
						//
						// Get preferred value for comment, and modify thisDocType.comment
						//
	
						if ( checkVal.ok )
	
							checkVal = $Doctemplates.Util.GetMultilingualValue( prgCtx, checkVal.comments )
	
							if ( checkVal.ok )
	
								thisDocType.comment = checkVal.mlValue
								echoDebug( 
									Str.Format( "DEBUG: %1 binding multilingual comment to classification object. Id=[%2] mlValue=[%3]", 
							echoThisName, 
							thisDocType.nodeRec.DATAID, 
							checkVal.mlValue ) )
	
	
							end
	
						end
	
					else
	
						echoError( 
							Str.Format( "ERROR: %1 cannot get multilingual value for classification object. [%2]", 
							echoThisName, 
							Error.ErrorToString( classificationNode ) ) )
	
						echoDebug( Str.ValueToString( thisDocType ) )
	
					end
	
					//
					// loop through each template object and do the same multilingual lookup and binding
					//
	
					for thisTemplate in thisDocType.Templates
	
						if ( IsFeature( thisTemplate, "nodeRec" ) && IsDefined( thisTemplate.nodeRec ) )
	
							templateNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, thisTemplate.nodeRec.DATAID )
	
							if ( IsNotError( templateNode ) )
	
								//
								// Extract names
								//
								checkVal = $LLIAPI.LanguagePkg.ExtractNamesFromNode( prgCtx, templateNode )
	
								//
								// Get preferred value for name, and modify thisTemplate.name, thisTemplate.nodeRec.NAME
								//
	
								if ( checkVal.ok )
	
									checkVal = $Doctemplates.Util.GetMultilingualValue( prgCtx, checkVal.names )
	
									if ( checkVal.ok && Length( checkVal.mlValue ) > 0 )
	
										thisTemplate.name = checkVal.mlValue
										thisTemplate.nodeRec.NAME = checkVal.mlValue
										echoDebug( 
											Str.Format( "DEBUG: %1 binding multilingual name to template object. id=[%2] mlValue=[%3]", 
								echoThisName, 
								thisDocType.nodeRec.DATAID, 
								checkVal.mlValue ) )
	
	
									end
	
								end
	
								//
								// Extract comments
								//
								checkVal = $LLIAPI.LanguagePkg.ExtractCommentsFromNode( prgCtx, templateNode )
	
								//
								// Get preferred value for comment, and modify thisTemplate.comment, thisTemplate.nodeRec.DCOMMENT
								//		
	
								if ( checkVal.ok )
	
									checkVal = $Doctemplates.Util.GetMultilingualValue( prgCtx, checkVal.comments )
	
									if ( checkVal.ok )
	
										thisTemplate.comment = checkVal.mlValue
										thisTemplate.nodeRec.DCOMMENT = checkVal.mlValue
										echoDebug( 
											Str.Format( "DEBUG: %1 binding multilingual comment to template object. id=[%2] mlValue=[%3]", 
								echoThisName, 
								thisDocType.nodeRec.DATAID, 
								checkVal.mlValue ) )
	
	
									end
	
								end
	
							else
	
								echoError( 
									Str.Format( "ERROR: %1 cannot get multilingual value for template object. [%2]", 
							echoThisName, 
							Error.ErrorToString( templateNode ) ) )
	
								echoDebug( Str.ValueToString( thisTemplate ) )
	
							end
	
						end
	
					end
	
				end
	
			end
	
		end
		
		function BuildTrees ( \
			RecArray	templates, \
			RecArray	classes, \
			Integer		rootId )
		
			// OVERRIDE IN MODULE PAWDPATCHES
			
			Record	rec
			Record	root
			Assoc	cparents
			Assoc	cnodes
			Assoc	tmpl
			List	returnTrees = {}	
			
			cparents = Assoc.CreateAssoc ()
			
			for rec in classes
				
				if ( rec.DataId == rootId )
					
					root = rec
				else
					
					if ( IsFeature ( cparents, rec.ParentId ) )
						
						cparents.( rec.ParentId ) = { @cparents.( rec.ParentId ), rec }
					else
						cparents.( rec.ParentId ) = { rec }
					end
				end
			end
			
			cnodes = Assoc.CreateAssoc ()
			
			for rec in classes
				
				if ( IsFeature ( cnodes, rec.dataId  ) )
					
					cnodes.(  rec.DataId ) = { @cnodes.( rec.DataId ), rec }
				else
					cnodes.( rec.DataId ) = { rec }
				end
			end
			tmpl = Assoc.CreateAssoc ()
		
			for rec in templates
				
				if ( IsFeature ( tmpl, rec.cid ) )
				
						tmpl.( rec.cid ) = { @tmpl.( rec.cid ), rec }
					else
						tmpl.( rec.cid ) = { rec }
					end
			end
		
			if ( IsDefined( root ) && IsNotError( root ) )
			
				returnTrees = makeTree( root, cparents, cnodes, tmpl, 0 )
			end
			
			return returnTrees		
		end
		
		function MakeTree( \
			Record	root, \
			Assoc	parents, \
			Assoc	nodes, \
			Assoc	tmpl, \
			Integer	deep )
			
			// OVERRIDE IN MODULE PAWDPATCHES
			
			Record 	child
			List 	childs
			List 	result 
			
			childs = parents.( root.DATAID )
			childs = $Doctemplates.Util.SortList ( childs, "NAME" )
			result = { GetClass ( root, tmpl, deep ) }
				
			for child in Childs
				
				result = { @result, @MakeTree ( child, parents, nodes, tmpl, deep + 1 ) }
			end
			
			return result
		end
		
		
		function Assoc GetClass ( \
			Record 	r, \
			Assoc 	tmpl, \
			Integer deep )
			
			// OVERRIDE IN MODULE PAWDPATCHES
			
			Assoc	classA = Assoc.CreateAssoc ()
				
			classA.nodeRec = r
			classA.deep = deep
			classA.id = r.DataId
			classA.name = r.Name
			classA.comment = r.comment
			// Append the Templates "in" this classification
		
			Dynamic t
			classA.Templates = {}
			
			for t in tmpl.(r.DataID)
			
				classA.Templates = {@classA.Templates, GetTmpl(t)}
			end
			classA.childCount = Length (classA.Templates)
		
			return classA
		end
		
		function Assoc GetTmpl( Record r )
			
			Assoc	classA = Assoc.CreateAssoc ()
				
			classA.nodeRec = r
			classA.id = r.DataId
			classA.subType = r.SubType
			classA.cid = r.cId
			classA.name = r.Name
			classA.comment = r.comment
			
			return classA
		end
	endscript
end
