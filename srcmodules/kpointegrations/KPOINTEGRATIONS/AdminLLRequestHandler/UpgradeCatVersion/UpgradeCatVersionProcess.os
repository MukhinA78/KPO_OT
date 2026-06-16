package KPOINTEGRATIONS::AdminLLRequestHandler::UpgradeCatVersion

public Object UpgradeCatVersionProcess inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = true
				Integer fCategoryID
				String 	fSQLStmt
				Boolean fLogSuccess

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	.PrgSession()
		Assoc ret = assoc{"ok":true, "errMsg":""}
		Assoc res
		.updateStatus("Running")
		
		//checks
		if !(IsFeature(r, "categoryID") && IsDefined(r.categoryID) && Length(r.categoryID) > 0)
			.updateStatus("Not running")
			return 	$SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
		end
		.fCategoryID = Str.StringToInteger(r.categoryID)
			
		if (IsFeature(r, "logSuccess") && r.LogSuccess)
			.fLogSuccess = true
		end
		
		if !(IsFeature(r, "SQLStmt") && IsDefined(r.SQLStmt) && Length(r.SQLStmt) > 0)
			.updateStatus("Not running")
			return 	$SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
		end
		
		.fSQLStmt = r.SQLStmt
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, .fSQLStmt )
		if( !res.ok )
			.updateStatus(res.errMsg)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( res ) )
		end
		if length(res.data) == 0
			.updateStatus("SQL statement return 0 rows")
			ret.ok = false
			ret.errMsg = "SQL statement return 0 rows"
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
		end
		RecArray sqlData = res.data
		List fields = RecArray.FieldNames(sqlData)
		if !("DataID" in fields)
			.updateStatus("Not set DataID field in SQL statement")
			ret.ok = false
			ret.errMsg = "Not set DataID field in SQL statement"
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
		end
		
		Record theRecord
		Integer counter = 0, allNodes = Length(sqlData), ok = 0, err = 0
		.updateStatus(Str.Format("%1 / %2, ok: %3, err: %4", counter, allNodes, ok, err))
		// update value
		for theRecord in sqlData
			counter += 1
			dynamic node
			node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, theRecord.DataID )
			if( isError( node ) )
				err += 1
				.updateStatus(Str.Format("%1 / %2, ok: %3, err: %4", counter, allNodes, ok, err))
				.updateDBLog(prgCtx, theRecord.DataID, false, Error.ErrorToString( node ))
				continue
			end
			
			dynamic llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			if( isError( llnode ) )
				err += 1
				.updateStatus(Str.Format("%1 / %2, ok: %3, err: %4", counter, allNodes, ok, err))
				.updateDBLog(prgCtx, theRecord.DataID, false, Error.ErrorToString( llnode ))
				continue
			end
			
			assoc nodeData = llnode.NodeCategoriesGet( node )
			if( !nodeData.ok )
				err += 1
				.updateStatus(Str.Format("%1 / %2, ok: %3, err: %4", counter, allNodes, ok, err))
				.updateDBLog(prgCtx, theRecord.DataID, false, nodeData.errMsg)
				continue
			end
			// <-------------- UPDATE --------------------->
			object attrData = nodeData.AttrData
			/*
			$SSCOMMON.Utils.SetAttrValue(attrData, .fCategoryID, .fAttrID, theRecord.NewValue)
			res = llnode.NodeCategoriesUpdate( node, attrData )
			*/
			
			res = attrData.Upgrade(.fCategoryID)
					
			if !res.ok
				err += 1
				.updateStatus(Str.Format("%1 / %2, ok: %3, err: %4", counter, allNodes, ok, err))
				.updateDBLog(prgCtx, theRecord.DataID, false, res.errMsg)	
				continue
			end
			
			res = attrData.DBPut()
			if !res.ok
				err += 1
				.updateStatus(Str.Format("%1 / %2, ok: %3, err: %4", counter, allNodes, ok, err))
				.updateDBLog(prgCtx, theRecord.DataID, false, res.errMsg)	
				continue
			end
			
			
			ok += 1
			.updateStatus(Str.Format("%1 / %2, ok: %3, err: %4", counter, allNodes, ok, err))
			if .fLogSuccess //for performance
				String message = ""
				if length(res.UpgradedCategories) > 0
					message = Str.Format("%1: %2, %3 => %4", res.UpgradedCategories[1].Name, 
														res.UpgradedCategories[1].CatID ,
														res.UpgradedCategories[1].OldVersionNum ,
														res.UpgradedCategories[1].NewVersionNum)
				end
				.updateDBLog(prgCtx, theRecord.DataID, true, message)
			end
		end	
		
		return 	$SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
	
	function void updateStatus(String status)
		Assoc data = assoc{}
		data.time = Date.Now()
		data.status = status
		data.categoryID = .fCategoryID
		data.SQLStmt = .fSQLStmt
		data.logSuccess = .fLogSuccess
		$LLIAPI.MemcachedUtil.SetValue( .PrgSession(), "kpointegrations", "UpgradeCatVersion", data )
		//CAPI.IniPut( .fDbConnect.fLogin, 'kpointegrations', 'UpgradeCatVersion', data )
	end
	
	function void updateDBLog(Object prgCtx, Integer DataID, Boolean result = true, String errMsg = "")
		String stmt = "insert KPO_HR_WSUpdateLog (nodeID, status, message) values (:A1, :A2, :A3)"
		Dynamic dbResult = $SSCommon.Utils.execSQL( prgCtx, this, stmt, false, {DataID, result?1:0, errMsg})
		if !dbResult.ok
			echo(Str.String(dbResult))
		end
	end
end
