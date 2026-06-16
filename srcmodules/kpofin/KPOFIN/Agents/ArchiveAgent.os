package KPOFIN::Agents

public Object ArchiveAgent inherits LLAGENT::LLAgentObjects::Agents

	override	Integer	fAgentID = 9035
	override	Boolean	fEnabled = true
	public		String	fName = 'KPOFINMN_Archive_agent'
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		
		assoc		retval, moveSettings, checkVal
		Dynamic		result, rec, queryResult, recNode, destNode
		String		textSQL, query = ''
		List		subSourceFolderList = {}
		Object		llNode
		Object 		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object		dbConnect = prgCtx.fDBConnect
		
		.Log( .fName + " started" )
		result = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpofinmn', 'archiveAgentSettings' )
		
		if ( isError( result ) || !isDefined( result ) )
			if ( !isDefined( result ) )
				retval.errMsg = "kpofinmn.archiveAgentSettings not found in KINI"
			else
				retval.errMsg = result.errMsg
			end
			
			retval.ok = false
			.Log(.fName + " completed with error " + '"' + retval.errMsg  + '"')
			return retval
		end
		
		//constants
		Integer	sourceFolderID = Str.StringToInteger( result.sourceFolderID ), //Archived
				idCategoryCD = Str.StringToInteger( result.idCategoryCD ), //id category 'Finance Invoice'
				idCategoryBW = Str.StringToInteger( result.idCategoryBW ), //id category 'Finance invoice BW'
				idAttrStatus = Str.StringToInteger( result.idAttrStatus ), //id attribute 'Status'
				strAttrStatus = Str.StringToInteger( result.strAttrStatus ) //'Completed'
		Dynamic	attrs = Web.FromJson( result.attrs )
		Boolean	logEnabled = result.logEnabled, logErrorsOnly = result.logErrorsOnly
		
		if IsUndefined(attrs)
			retval.ok = false
			retval.errMsg = "attrs in settings not defined"
			if logEnabled
				.Log(.fName + " completed with error " + '"' + retval.errMsg  + '"')
			end
			return retval
		end
		
		retval.ok = true
		
		result = .getSubFolderList( prgCtx,sourceFolderID )
		
		if IsError(result)
			retval.ok = false
			retval.errMsg = result.errMsg
			if logEnabled
				.Log(.fName + " completed with error " + '"' + retval.errMsg  + '"')
			end
			return retval
		end
		
		subSourceFolderList = result.data
		if logEnabled && !logErrorsOnly
			.Log("subSourceFolderList: " + Str.ValueToString(subSourceFolderList))
		end
		
		if length( subSourceFolderList ) == 0
			retval.ok = false
			retval.errMsg = "Sub folders list of compounds is empty"
			if logEnabled
				.Log(.fName + " completed with error " + '"' + retval.errMsg  + '"')
			end
			return retval
		end
		
		textSQL = "select dtree.DataID from DTreeCore dtree" + \
				  " inner join LLAttrData attr on dtree.DataID = attr.ID " + \
				  " and attr.AttrID = %1 and attr.DefID = %2 and attr.ValInt = %3" + \
				  " and attr.DefVerN in (select max(DefVerN) from LLAttrData where ID = dtree.DataID and attr.DefID = %2 group by DefVerN)" + \
				  " where dtree.ParentID in %4 and dtree.Deleted = 0 and dtree.SubType = 136"
		
		textSQL = Str.Format( textSQL, idAttrStatus, idCategoryCD, strAttrStatus, Str.SQLString( subSourceFolderList ) )
		
		result = CAPI.Exec(dbConnect.fConnection, textSQL)
		
		if IsError(result)
			retval.ok = false
			retval.errMsg = Error.ErrorToString(result)
			if logEnabled
				.Log(.fName + " completed with error " + '"' + retval.errMsg  + '"')
			end
			return retval
		end	
		
		if logEnabled && !logErrorsOnly
			.Log("Compounds found: " + Str.String(Length(result)))
		end
		moveSettings.ForcePermInherit = true
		
		query = " select dtree.DataID from DTreeCore dtree" + \
				" where dtree.SubType = 848 and dtree.Deleted = 0" + \
				" and dtree.ParentID in " + Str.SQLString( subSourceFolderList )
		
		for rec in attrs
			if (IsFeature(rec, 'DictDataCD'))
				query += " and exists( select attr.ID from LLAttrData attr where attr.ID = dtree.DataID" + \
					" and attr.DefVerN = (select max(DefVerN) from LLAttrData where ID = attr.ID and DefID = " + Str.ValueToString(idCategoryBW) + " group by DefVerN)" + \
					" and attr.AttrID = " + rec.idAttrBW + " and attr." + rec.attrType + " =" + 
					" (select top 1 "
				if (rec.DictDataCD.dictValAttrType == "int")
					query += "dict." + rec.DictDataCD.dictValAttrName
				else
					query += "cast(dict." + rec.DictDataCD.dictValAttrName + " as INT)"
				end
				
				query += " from LLAttrData lla" +
					" inner join " + rec.DictDataCD.dictTableName + " dict" +
					" on lla.ValInt = dict." + rec.DictDataCD.dictIdAttrName +
					" where lla.DefID = " + Str.ValueToString(idCategoryCD) + \
					" and lla.ID = %1 and lla.AttrID = " + rec.idAttrCD + " order by lla.DefVerN)) "
			else 
				query += " and exists( select attr.ID from LLAttrData attr where attr.ID = dtree.DataID" + \
					" and attr.DefVerN = (select max(DefVerN) from LLAttrData where ID = attr.ID and DefID = " + Str.ValueToString(idCategoryBW) + " group by DefVerN)" + \
					" and attr.AttrID = " + rec.idAttrBW + " and attr." + rec.attrType + " = (select top 1 " + rec.attrType + " from LLAttrData where DefID = " + Str.ValueToString(idCategoryCD) + \
					" and ID = %1 and AttrID = " + rec.idAttrCD + " order by  DefVerN)) "	
			end
		end
		
		for rec in result
			queryResult = CAPI.Exec(dbConnect.fConnection, Str.Format( query, Str.ValueToString(rec.DataID) ))
			
			if IsError(queryResult)
				retval.ok = false
				retval.errMsg = Error.ErrorToString(queryResult)
				if logEnabled
					.Log(.fName + " completed with error " + '"' + retval.errMsg  + '"')
				end
				return retval
			end
			
			if (Length(queryResult) > 0)
				recNode = DAPI.getNodeById(prgCtx.DSession().fSession, rec.DataID)
				
				if isError(recNode)
					retval.ok = false
					retval.errMsg = Error.ErrorToString(recNode)
					if logEnabled
						.Log(.fName + " completed with error " + '"' + retval.errMsg  + '"')
					end
					return retval	
				end
				if logEnabled && !logErrorsOnly
					.Log(Str.Format("compound: %1 %2", recNode.pID, recNode.pName))
				end
				destNode = DAPI.getNodeById(prgCtx.DSession().fSession, queryResult[1].DataID)
				
				if isError(destNode)
					retval.ok = false
					retval.errMsg = Error.ErrorToString(destNode)
					if logEnabled
						.Log(.fName + " completed with error " + '"' + retval.errMsg  + '"')
					end
					return retval
				end
				if logEnabled && !logErrorsOnly
					.Log(Str.Format("workspace: %1 %2", destNode.pID, destNode.pName))
				end
				llNode = $LLIAPI.LLNodeSubsystem.GetItem(recNode.pSubType)
				
				checkVal = llNode.NodeMove(recNode, destNode, '', moveSettings)
				
				if not checkVal.ok
					retval.ok = false
					retval.errMsg = checkVal.errMsg
					retval.apiError = checkVal.apiError
					if logEnabled
						.Log(.fName + " completed with error " + '"' + retval.errMsg  + '"')
					end
					return retval
				end
				if logEnabled && !logErrorsOnly
					.Log("-")
				end
			end
		end
		
		.Log(.fName + " completed") 
		
		return retval
	end
	
	override function Void __Init()
		
		if ( .fEnabled && IsDefined( .fAgentID ) )
			
			$LLAgent.AgentSubsystem.RegisterItem( this, .fAgentID )
		end
	end
	
	public function Assoc getSubFolderList(Object prgCtx, Integer folderID, List folderList = {})
		
		Assoc	retval
		retval.ok = true
		
		String  textSQL
		Dynamic	result, rec, subResult
		Object	dbConnect = prgCtx.fDBConnect
		
		textSQL = "select DataID from DTreeCore where ParentID = %1 and SubType = 0 and Deleted = 0"
		result = CAPI.Exec(dbConnect.fConnection, Str.Format(textSQL, folderID))
		
		if IsError(result)
			retval.ok = false
			retval.errMsg = Error.ErrorToString(result)
			return retval
		end
		
		for rec in result
			folderList = List.SetAdd( folderList, rec.DataID )
			subResult = .getSubFolderList( prgCtx,rec.DataID,folderList )
			if IsError( subResult )
				retval.ok = false
				retval.errMsg = Error.ErrorToString( subResult )
				return retval
			end
			
			folderList = List.SetUnion( folderList,subResult.data ) 
		end
		
		retval.data = folderList
		return retval
	end
	
	public function test()
		.Execute()
	end
	
	override function Void log( String s )
		String	logFile = Str.Format( "C:\OPENTEXT\logs\agents\%1_%2.txt", .fAgentID, .fName )
		$SSCOMMON.Utils.AgentLog( s, logFile )
	end
	
/*
	override function Dynamic LoadConfiguration( CAPICONNECT cnct )

		Assoc   config
		Assoc   retVal
		Dynamic dbResult
		List    vals

		Boolean canBeEnabled = true
		String  stmt = 'SELECT SchedID, UserID, AgentID, Enabled, MonthMask, DayMask, HourMask, MinuteMask, ' + 
			'TimeZoneOffset, LastTime, NextTime, ParamInt1, ParamInt2, ParamStr3, ParamStr4, ReportID, ReportOptions, ' +

			'TransportID, MsgType, MsgAddress, AgentName FROM AgentSchedule WHERE AgentID = :A1'


		retval.ok = true

		if ( IsError( CAPI.StartTransaction( cnct ) ) )

			retval.ok = false
			retVal.errMsg = [LLAgent_ErrMsg.ErrorStartingTransaction]

		end

		if ( retval.ok )

			dbResult = CAPI.Exec( cnct, stmt, .fAgentID )

			if ( IsError( dbResult ) )

				retval.ok = false
				retVal.errMsg = Error.ErrorToString( dbResult )

			elseif ( ( Length( dbResult ) == 0 ) && .fSchedulable )

				// If we couldn't find a schedule, create a default one

				Dynamic MonthMask, DayMask, HourMask, MinuteMask 

				MonthMask = .MakeMask(12)
				DayMask = .MakeMask(7)
				HourMask = .MakeMask(24)
				MinuteMask = .MakeMask(12)

				vals = { Undefined,
						 1000,
						 .fAgentID,
						 0,
						 MonthMask, //0,
						 DayMask, //0,
						 HourMask, //0,
						 MinuteMask, //0,
						 0,
						 Undefined,
						 CAPI.Now( cnct ),
						 0,
						 Undefined,
						 Undefined,
						 Undefined,
						 Undefined,
						 Undefined,
						 Undefined,
						 Undefined,
						 Undefined,
						 Undefined }

				RecArray.AddRecord( dbResult, vals )

				canBeEnabled = false

				config = Assoc.FromRecord( dbResult[ 1 ] )
			else
				config = Assoc.FromRecord( dbResult[ 1 ] )
				config.MonthMask = .MakeMask(12, config.MonthMask)
				config.DayMask = .MakeMask(7, config.DayMask)
				config.HourMask = .MakeMask(24, config.HourMask)
				config.MinuteMask = .MakeMask(12, config.MinuteMask)
			end

		end

		if ( retval.ok )

			config.Schedulable = .fSchedulable
			config.Purgeable = .fPurgeable

			if ( canBeEnabled )

				config.Enabled = Str.StringtoValue( $Kernel.SystemPreferences.GetPref(
					"scheduleactivity",
					Str.ValuetoString( .fAgentID ),
					'true' ) )

			else

				config.Enabled = canBeEnabled

			end

			if ( config.Purgeable )

				retVal = .OutstandingEventsCount( cnct, true )

				if ( retval.ok )

					config.Outstanding = retVal.Outstanding

				end

			end

		end

		if ( retval.ok )

			retVal = .LoadConfigurationSubclass( cnct, config )

		end

		CAPI.EndTransaction( cnct, ( retval.ok ? CAPI.COMMIT : CAPI.ROLLBACK ) )

		if ( retval.ok )

			retVal.config = config

		end

		return retVal

	end


	public function Assoc MakeMask( Integer nMask, Integer mask = 0 )

		Integer n
		Assoc   outMask = Assoc.CreateAssoc( '' )

		for n = 0 to ( nMask - 1 )
			if ( mask & 1 ) != 0
				outMask.( n ) = 'CHECKED'
			else
				outMask.( n ) = ''
			end

			mask = mask >> 1
		end
		//for n = 0 to ( nMask - 1 )

			//outMask.( n ) = ''

		//end

		return outMask
	end


	override function Assoc UpdateConfiguration( CAPICONNECT cnct, Assoc config )

		Assoc   checkVal
		Assoc   retVal
		Dynamic apiError
		Object  eventPurger
		String  errMsg

		Object  systemPrefs = $Kernel.SystemPreferences
		Integer id = .fAgentID
		String  idStr = Str.String( id )
		Boolean curEnabled = systemPrefs.GetPrefBoolean( "scheduleactivity", idStr )
		Boolean restart = false
		Boolean ok = true


		if ( IsError( CAPI.StartTransaction( cnct ) ) )

			ok = false
			errMsg = [LLAgent_ErrMsg.ErrorStartingTransaction]

		end

		config.PreviouslyEnabled = curEnabled

		if ( ok )

			checkVal = .UpdateConfigurationSubclass( cnct, config )

			if ( !checkVal.ok )

				ok = false
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError

			end

		end

		if ( ok )

			//Set enablement

			if ( config.Enabled != curEnabled )

				if ( IsUndefined( systemPrefs.AddPref( "scheduleactivity", idStr, ( ( config.Enabled ) ? "1" : "0" ) ) ) )

					ok = false
					errMsg = [LLAGENT_ERRMSG.CouldNotUpdateOpentextIni]

				else

					restart = true

				end

			end

			if ( IsFeature( checkVal, "Restart" ) )

				restart = checkVal.Restart

			end

		end

		// purge, if requested

		if ( ok && config.purge && .fPurgeable )

			eventPurger = $LLAgent.AgentSubsystem.GetItem( 4001 ).New()

			eventPurger.fConnect = cnct
			eventPurger.fNow = CAPI.Now( cnct )

			checkVal = eventPurger.Execute( id )

			if ( !checkVal.ok )

				ok = false
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError

			end

		end

		if ( ok && .fSchedulable )

			// update the schedule, if requested

			checkVal = ._UpdateSchedule( cnct, id, config )

			if ( !checkVal.ok )

				ok = false
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError

			end

		end

		CAPI.EndTransaction( cnct, ( ok ? CAPI.COMMIT : CAPI.ROLLBACK ) )

		retVal = Assoc{ 'ok': ok, 'errMsg': errMsg, 'apiError': apiError, 'restart': restart }

		return retVal

	end


	override function Assoc _UpdateSchedule( CAPICONNECT cnct, Integer agentID, Assoc config )

		Assoc   retVal
		Dynamic apiError
		Dynamic dbResult
		Dynamic nextTime
		List    params
		List    stmtList
		String  dateVal
		String  errMsg
		String  seqCol
		String  seqVal

		Boolean ok = true
		String  stmt = "SELECT SchedID, UserID, AgentID, Enabled, MonthMask, DayMask, HourMask, MinuteMask, " + 
			"TimeZoneOffset, LastTime, NextTime, ParamInt1, ParamInt2, ParamStr3, ParamStr4, ReportID, ReportOptions, " +

			"TransportID, MsgType, MsgAddress, AgentName FROM AgentSchedule WHERE AgentID=:A1"


		retval.ok = true

		dbResult = CAPI.Exec( cnct, stmt, agentID )

		// If we got an error just looking for the schedule, something terrible has happened. Run! Run like the wind!

		if ( IsError( dbResult ) )

			ok = false
			errMsg = Error.ErrorToString( dbResult )
			apiError = dbResult

		else

			if ( !( config.DayMask && config.HourMask && config.MinuteMask ) )

				ok = false
				errMsg = [LLAGENT_ERRMSG.InvalidDateFormatError]

			end

		end

		if ( ok )

			if ( Length( dbResult ) == 0 )

				// If the agent isn't scheduled to ever run, don't insert a schedule row.

				if ( ( config.MonthMask != 0 ) || 
						( config.DayMask != 0 ) || 
						( config.HourMask != 0 ) || 
						( config.MinuteMask != 0 ) )

					// there was no existing schdule, we need to insert a new one.
					dateVal = CAPI.DBDateString ( cnct )

					if ( !cnct.SupportIdentity )

						seqVal = "AgentSequence.NEXTVAL, "
						seqCol = "SchedID, "

					end

					stmt = Str.Format(
							"INSERT INTO AgentSchedule ( %1 UserID, AgentID, Enabled, MonthMask, DayMask, HourMask, MinuteMask, TimeZoneOffset, NextTime, ParamInt1, AgentName ) VALUES ( %2 1000, :A1, :A2, :A3, :A4, :A5, :A6, 0, %3, 0, :A7 )",\
							seqCol,
							seqVal,
							dateVal )

					dbResult = CAPI.Exec(
								cnct,
								stmt,
								agentID,
						( config.Enabled ? 1 : 0 ),
								config.MonthMask,
								config.DayMask,
								config.HourMask,
								config.MinuteMask,
								config.AgentName )

					if ( IsError( dbResult ) )

						ok = false
						errMsg = Error.ErrorToString( dbResult )
						apiError = dbResult

					end

				end

			else

				// A schedule does exist, just update it

				nextTime = CAPI.Now(
							cnct ) - 305 //minus 5 mins and 5 seconds to make sure CS agent will pick up 5 mins objects when the agent starts run next time

				stmtList = 
					{ "UPDATE AgentSchedule SET MonthMask=:A1, DayMask=:A2, HourMask=:A3, MinuteMask=:A4, Enabled=:A5" }
				params = 
					{ config.MonthMask, config.DayMask, config.HourMask, config.MinuteMask, ( config.Enabled ? 1 : 0 ) }


				if ( ( config.MonthMask != 0 ) || 
						( config.DayMask != 0 ) || 
						( config.HourMask != 0 ) || 
						( config.MinuteMask != 0 ) )

					nextTime = Date.NextTime(
								nextTime,
								config.MinuteMask,
								config.HourMask,
								config.DayMask,
								config.MonthMask )

					if ( IsDefined( nextTime ) && IsNotError( nextTime ) )

						stmtList += { ", NextTime=:A6" }
						params += { nextTime }

					end

				end

				stmtList += { "WHERE AgentID=:B" }
				params += { agentID }

				stmt = Str.Join( stmtList, ' ' )

				dbResult = CAPI.Exec( cnct, stmt, params )

				if ( IsError( dbResult ) )

					ok = false
					errMsg = Error.ErrorToString( dbResult )
					apiError = dbResult

				end

			end

		end

		retVal = Assoc{ 'ok': ok, 'errMsg': errMsg, 'apiError': apiError }

		return retVal

	end
*/
end
