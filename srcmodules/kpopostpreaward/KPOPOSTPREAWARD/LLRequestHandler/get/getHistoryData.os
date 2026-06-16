package KPOPOSTPREAWARD::LLRequestHandler::get

public Object getHistoryData inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "parentID", IntegerType, "parentID", false },
				{ "scoreId", IntegerType, "scoreId", false },
				{ "dateType", StringType, "dateType", false } // comments, actions
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		string strSql = "with T as ( select ( isNull(u.LastName,'') + ' ' + isNull(u.FirstName,'') + ' (' + isNull(u.Name,'') +')' ) [User], min(h.EditDate) EditDate, h.Comments [Data] from KPO_PPA_ScoresHistory h " + \ 
						" left join KUAF u on u.ID = h.UserID " + \
						" where h.NodeID = %1 and h.ItemID = %2 group by u.LastName, u.FirstName, u.Name, h.Comments ) select ROW_NUMBER() over( order by [EditDate] asc ) as num, * from T "
		if r.DateType == "actions"
			
			strSql = "with T as ( select ( isNull(u.LastName,'') + ' ' + isNull(u.FirstName,'') + ' (' + isNull(u.Name,'') +')' ) [User], min(h.EditDate) EditDate, h.Actions [Data]  from KPO_PPA_ScoresHistory h " + \ 
						" left join KUAF u on u.ID = h.UserID " + \
						" where h.NodeID = %1 and h.ItemID = %2 group by u.LastName, u.FirstName, u.Name, h.Actions ) select ROW_NUMBER() over( order by [EditDate] asc ) as num, * from T "
		end
		strSql = str.format( strSql, r.parentID, r.scoreId )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, strSql, true )
		
		return .ok( ctxOut, res.data )
	end
end