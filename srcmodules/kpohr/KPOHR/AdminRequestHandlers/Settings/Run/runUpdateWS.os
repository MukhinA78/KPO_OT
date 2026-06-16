package KPOHR::AdminRequestHandlers::Settings::Run

public object runUpdateWS inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object	prgCtx	=	.PrgSession()
		Assoc ret = assoc{"ok":true, "errMsg":""}
		Assoc res
		.updateStatus("Running")
		if IsFeature(r, "nodeID") && IsDefined(r.nodeID) && Length(r.nodeID) > 0
			Integer nodeID = Str.StringToInteger(r.nodeID)
			res = $KPOHR.MigrateUtils.justNodeCategoriesUpdate(prgCtx, nodeID)
			if !res.ok
				.updateStatus("Finish with error: " + res.errMsg)
			else
				.updateStatus("Finish with succsess")
			end
		elseif IsFeature(r, "parentID") && IsDefined(r.parentID) && Length(r.parentID) > 0
			Integer parentID = Str.StringToInteger(r.parentID)
			String stmt = "select DataID from DTreeCore where ParentID = :A1 and SubType = 848 and Deleted = 0"
			Dynamic dbResult = $SSCommon.Utils.execSQL( prgCtx, this, stmt, false, {parentID})
			if !dbResult.ok
				.updateStatus("Finish with error: " + dbResult.errMsg)
			end
			Dynamic rec
			Integer counter = 0, allNodes = Length(dbResult.data), ok = 0, err = 0
			.updateStatus(Str.Format("%1 / %2, ok: %3, err: %4", counter, allNodes, ok, err))
			for rec in dbResult.data
				res = $KPOHR.MigrateUtils.justNodeCategoriesUpdate(prgCtx, rec.DataID)
				counter += 1
				if !res.ok
					err += 1
				else
					ok += 1
				end
				.updateStatus(Str.Format("%1 / %2, ok: %3, err: %4", counter, allNodes, ok, err))
			end
		else
			.updateStatus("Not running")
		end
		
		return 	$SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
	
	function void updateStatus(String status)
		Assoc data = assoc{}
		data.time = Date.Now()
		data.status = status
		CAPI.IniPut( .PrgSession().fDbConnect.fLogin, 'kpohr', 'UpdateWSStatus', data )
	end
end
