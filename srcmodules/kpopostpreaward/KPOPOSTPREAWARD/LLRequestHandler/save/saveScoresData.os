package KPOPOSTPREAWARD::LLRequestHandler::save

public Object saveScoresData inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "parentID", IntegerType, "parentID", true },
				{ "nodeID", IntegerType, "nodeID", true },
				{ "scoresData", StringType, "scoresData", true }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object	prgCtx = .PrgSession()
		assoc	res, res1
		dynamic	scoresData = web.fromJSON( r.scoresData )
		string	sqlStr, 
				sqlStrt = "merge [KPO_PPA_ScoresData] as target " + \
					"USING ( select %1 as NodeID, %2 as ItemID ) as source " + \
					" ON ( target.NodeID = source.NodeID and target.ItemID = source.ItemID ) " + \
					" WHEN MATCHED THEN UPDATE SET target.[Value]=%3 " + \
					"						,target.[AttachID]=%4"+ \
					"						,target.[Comments]=%5"+ \
					"						,target.[Actions]=%6"+ \
					" WHEN NOT MATCHED THEN INSERT " + \
					" ( [NodeID], [ItemID], [Value], [AttachID], [Comments], [Actions] ) " + \
					" VALUES ( %1, %2, %3, %4, %5, %6 );" 
		dynamic item
		
		for item in scoresData
			
			string  sqlOldData, sqlOldDataRaw = "select * from [KPO_PPA_ScoresData] where NodeID = %1 and ItemID = %2"
			sqlOldData = str.format(	sqlOldDataRaw, r.nodeID, item.scoreId )
			res1 = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlOldData, true )
			
			if( Type( item.fileID ) == Assoc.AssocType )
				item.fileID = item.fileID.ParentID
			end
			sqlStr = str.format(	sqlStrt,
									r.nodeID, item.scoreId,
									( isDefined( item.score ) ) ? item.score : 'NULL',
									( item.fileID ) ? item.fileID : 'NULL',
									( item.comments ) ? "N'" + Web.Escape( item.comments ) + "'" : 'NULL',
									( item.actions ) ? "N'" + Web.Escape( item.actions ) + "'" : 'NULL' )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			if( !res.ok )
				return .err( ctxOut, res.errMsg )
			end
			
			// Save history data
			
			if !res1.ok
				continue
			end
			string	hComment = res1.data[1].Comments,
					hAction = res1.data[1].Actions
			integer hValue = res1.data[1].Value
			hComment = ( hComment ) ? hComment : ''
			hAction = ( hAction ) ? hAction : ''
			hValue = ( hValue ) ? hValue : 0
			if!( hValue != item.score || hComment != item.comments || hAction != item.actions  )
				continue
			end
			//Save data
			string sqlSave = "insert into [KPO_PPA_ScoresHistory]( UserID, NodeID, ItemID, Value, Comments, Actions, EditDate ) Values " +
			"( %1, %2, %3, %4, N'%5', N'%6', getDate() )"
			sqlSave = str.format( sqlSave, prgCtx.fUserID, r.nodeID, item.scoreId, item.score, Web.Escape( item.comments ), Web.Escape( item.actions ) )
			$SSCOMMON.Utils.execSQL( prgCtx, this, sqlSave, true )
		end
		
		return .ok( ctxOut )
	end
end
