package PAWDATTRIBUTES::Utils

public object AgentUtils inherits PAWDATTRIBUTES::PAWDAttributesRoot

	function Assoc runProcurementContractsProfileCatAgent( Object prgCtx, Integer agentID )
		Assoc ret = Assoc{ "ok":true, "errMsg": "" }
		Dynamic	item
		String	sqlStr = " select * from [PAWDStatesUpdateProcurtmentContractsProfile] where [ChildrenState] != 1 and ( [CountAgentIter] = 0 or [CountAgentIter] is null )",
				sqlUpdate = "update [PAWDStatesUpdateProcurtmentContractsProfile] set [CountAgentIter] = 1 where [BWSID] = %1 and [ChildID] = %2"
		Assoc	res	=	$SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			for item in res.data
				res = $PAWDATTRIBUTES.Utils.updateProcurmentContractsProfileRow( prgCtx, item )
				sqlUpdate = Str.Format(sqlUpdate, item.BWSID, item.ChildID )
				res	=	$SSCommon.Utils.execSQL( prgCtx, this, sqlUpdate )
			end
		else
			ret = Assoc{ "ok":false, "errMsg": res.errMsg }
		end
		return ret
	end
	
	public function Dynamic getProcurmentContractProfileMailContractLogData(
		Object prgCtx, Integer startRow, Integer endRow, 
		String typeFilter, String messageFilter, 
		String dateFrom, String dateTo )
		String		typeFilterFilterSql = " and upper( l.[Type] ) like upper(N'%" + typeFilter + "%') "
		String		messageFilterSql = " and upper( l.[Message] ) like upper(N'%" + messageFilter + "%') "
		String		dateFilterSql = " and l.[LogDate] >= '" + dateFrom + "' and l.[LogDate] <='" + dateTo + "' "
		String		sqlStr =	"with AllRecords as " 
					sqlStr +=	"( "
					sqlStr +=	"select row_number() over( order by LogDate desc ) as RowNumber "
					sqlStr +=	",l.[Type] "
					sqlStr +=	",l.[Message] "
					sqlStr +=	",l.[LogDate] "
					sqlStr +=	"from [PAWDMailContractLog] as l "
					sqlStr +=	"where (1 = 1) "
					if( typeFilter )
						sqlStr += typeFilterFilterSql
					end
					if( messageFilter )
						sqlStr += messageFilterSql
					end
					if( dateFrom && dateTo )
						sqlStr += dateFilterSql
					end
					
					sqlStr +=	") "
					sqlStr +=	"select * from AllRecords "
					sqlStr +=	"where RowNumber BETWEEN " + Str.String( startRow ) + " AND " + Str.String( endRow ) + " "
					
					sqlStr +=	"order by LogDate desc "
		String		sqlCount = "select count(*) as totalCount from [PAWDMailContractLog] as l "
					sqlCount += "where ( 1 = 1 ) "
					if( typeFilter )
						sqlCount += typeFilterFilterSql
					end
					if( messageFilter )
						sqlCount += messageFilterSql
					end
					if( dateFrom && dateTo )
						sqlCount += dateFilterSql
					end
		Assoc		recordsData	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false ), \
					totalCountData	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlCount, false )
		return Assoc{ 
			"recordsData": recordsData,
			"totalCountData": totalCountData
		}
	end
	
	public function Dynamic getProcurmentContractProfileLogData(	Object prgCtx, Integer startRow, Integer endRow, 
																	String documentFilter, String bwsFilter, Integer statusFilter, 
																	String dateFrom, String dateTo )
		String		documentFilterFilterSql = " and upper( l.[ChildName] ) like upper(N'%" + documentFilter + "%') "
		String		bwsFilterSql = " and upper( l.[BWSName] ) like upper(N'%" + bwsFilter + "%') "
		String		statusFilterSql = " and upper( l.[ChildrenState] ) = " +Str.String( statusFilter ) + " "
		String		dateFilterSql = " and l.[LogDate] >= '" + dateFrom + "' and l.[LogDate] <='" + dateTo + "' "
		String		sqlStr =	"with AllRecords as " 
					sqlStr +=	"( "
					sqlStr +=	"select row_number() over( order by LogDate asc ) as RowNumber "
					sqlStr +=	",l.[BWSID] "
					sqlStr +=	",l.[BWSName] "
					sqlStr +=	",l.[ChildID] "
					sqlStr +=	",l.[ChildName] "
					sqlStr +=	",l.[ChildrenState] "
					sqlStr +=	",l.[FullState] "
					sqlStr +=	",l.[ExistChangeAttr] "
					sqlStr +=	",l.[ChangedAttrName] "
					sqlStr +=	",l.[ChangedAttrValue] "
					sqlStr +=	",l.[CountAgentIter] "
					sqlStr +=	",l.[LogDate] "
					sqlStr +=	"from [PAWDStatesUpdateProcurtmentContractsProfile] as l "
					sqlStr +=	"where (1 = 1) "
					if( documentFilter )
						sqlStr += documentFilterFilterSql
					end
					if( bwsFilter )
						sqlStr += bwsFilterSql
					end
					if( statusFilter )
						sqlStr += statusFilterSql
					end
					if( dateFrom && dateTo )
						sqlStr += dateFilterSql
					end
					
					sqlStr +=	") "
					sqlStr +=	"select * from AllRecords "
					sqlStr +=	"where RowNumber BETWEEN " + Str.String( startRow ) + " AND " + Str.String( endRow ) + " "
					
					sqlStr +=	"order by LogDate desc "
		String		sqlCount = "select count(*) as totalCount from [PAWDStatesUpdateProcurtmentContractsProfile] as l "
					sqlCount += "where ( 1 = 1 ) "
					if( documentFilter )
						sqlCount += documentFilterFilterSql
					end
					if( bwsFilter )
						sqlCount += bwsFilterSql
					end
					if( statusFilter )
						sqlCount += statusFilterSql
					end
					if( dateFrom && dateTo )
						sqlCount += dateFilterSql
					end
		Assoc		recordsData	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false ), \
					totalCountData	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlCount, false )
		return Assoc{ 
			"recordsData": recordsData,
			"totalCountData": totalCountData
		}
	end
end
