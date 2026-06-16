package KPOHR::AdminRequestHandlers::Settings::Process

public object wsMergeBindersDifferenceProcess inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override 	List fPrototype = {
					{ "data",StringType, "Data for merge", false, Undefined }
				}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	.PrgSession()
		dynamic data = Web.FromJSON( r.data )
		assoc	settings = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx ), 
				ret = assoc{"ok":true}
		integer i
		for( i = 1; i <= length( data ); i += 1 )
			.process( prgCtx, data[ i ].DataID, settings )
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
	
	function assoc process( object prgCtx, integer binderID, assoc settings )
		
		prgCtx.fDbConnect.StartTrans()
		
		integer wsID
		assoc res, migrateData = .getMigrateData( prgCtx, binderID )
		DAPINODE binderNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, binderID )
		boolean ok = false
		if( migrateData.ok && length( migrateData.data ) > 0 )
			wsID = migrateData.data[1].WSID
			ok = true
		else
			// Create New
			string newWSName = binderNode.pName
			//integer binderCatID = settings.data.srcCategoryID
			//integer binderPersonAttrID = settings.data.srcKeyPersonAttrID
			//integer binderPersonFullNameFieldID = settings.data.srcKeyPersonFullNameID
			//assoc binderFIOData = $KPOHR.MigrateUtils.getBinderFIOData( prgCtx, binderNode, binderCatID, binderPersonAttrID, binderPersonFullNameFieldID )
			assoc newWSData = $KPOHR.Utils.CreateEmployeeWS(
				prgCtx, 
				Str.StringToInteger( settings.data.dstTemplateWS_ID ),
				Str.StringToInteger( settings.data.dstFolder_ID ),
				newWSName,
				//( binderFIOData.ok && isDefined( binderFIOData.data ) ) ? binderFIOData.data : assoc{},
				assoc{},
				settings )
			if( newWSData.ok )
				wsID = newWSData.nodeId
				ok = true
			end
		end
		
		if( wsID && binderID && ok )
			// step One: merge attrs
			res = $KPOHR.MigrateUtils.mergeAttrs( prgCtx, wsID, binderID, settings )
			if( !res.ok )
				
				$KPOHR.MigrateUtils.putToHistory( prgCtx, binderID, wsID, "", 0, "mergeAttrs: " + res.errMsg )
				ok = false
			end
			// step Two: remove content
			res = .removeContent( prgCtx, wsID )
			if( !res.ok )
				
				$KPOHR.MigrateUtils.putToHistory( prgCtx, binderID, wsID, "", 0, "removeContent: " + res.errMsg )
				ok = false
			end
			// step Three: copy content
			res = $KPOHR.MigrateUtils.copyContent( prgCtx, wsID, binderID, settings )
			if( !res.ok )
				
				$KPOHR.MigrateUtils.putToHistory( prgCtx, binderID, wsID, "", 0, "copyContent: " + res.errMsg )
				ok = false
			end
			if( ok )
				$KPOHR.MigrateUtils.putToHistory( prgCtx, binderID, wsID, "", 1, "success" )
			end
		end
		
		prgCtx.fDBConnect.EndTrans( ok )
		
		return assoc{"ok": true }
	end
	
	function assoc getMigrateData(  object prgCtx, integer binderID )
		string sqlStm = "select * from [KPO_Binders_TO_Workspaces_History] where [BinderID]=%1 and [WSID] is not null"
		sqlStm = str.format( sqlStm, binderID )
		assoc dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStm, false )
		return dbRes
	end
	
	function assoc removeContent( object prgCtx, integer wsID )
		string sqlStm = "select DataID from DTreeCore where ABS(ParentID) = %1 and Deleted = 0"
		sqlStm = str.format( sqlStm, wsID )
		assoc dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStm, false )
		if( dbRes.ok )
			integer i, dataID
			for( i = 1; i<=length( dbRes.data ); i += 1)
				dataID = dbRes.data[ i ].DataID
				
				string checkSql = "select * from KPO_B_TO_WS_Docs_History where WSDocID = %1"
				checkSql = str.format( checkSql, dataID )
				assoc dbRes2 = $SSCOMMON.Utils.execSQL( prgCtx, this, checkSql, false )
				
				if( dbRes2.ok )
					
					if length(dbRes2.data) > 0
						DAPINODE fileNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, dataID )
						DAPI.DeleteNode( fileNode )
					end
				end
			end
		end
		return assoc{"ok":true}
	end
end
