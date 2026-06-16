package KPODOCEXTENSION::LLRequestHandler

public object startMergeProcess inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override dynamic fPrototype = {
		{'masterID', IntegerType, 'masterID', true}, 
		{'coverID', IntegerType, 'coverID', true}
	}
	/*
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		
		assoc sqlRes, ret
		string getVerSizeSql = "select DataSize/1024/1024 [size] from DVersData where DocID = %1 and Version = (select max(Version) from DVersData where DocID = %1)"
		getVerSizeSql = str.format(getVerSizeSql, r.masterID )
		sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, getVerSizeSql )
		if ( !sqlRes.ok  )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( sqlRes ) )
		end
		integer mvSize = sqlRes.data[1].size
		if( mvSize <= 100 )
			ret = $KPODOCEXTENSION.MergeUtils.merge( prgCtx, r.masterID, r.coverID )			
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		else
			prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			ret = $DistributedAgent.MapReducePkg.Map( prgCtx, "KPODOCEXTENSION_MergeDocumentsJob", Assoc{"masterID" : r.masterID, "coverID" : r.coverID } )
			ret = assoc{"ok":true, "message":"One of the files is more than 100MB. An independent merge process started. After some time the new version will be assigned to the master document."}
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
	end
	*/
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		
		assoc sqlRes, ret
		string getVerSizeSql = "select DataSize/1024/1024 [size] from DVersData where DocID = %1 and Version = (select max(Version) from DVersData where DocID = %1)"
		getVerSizeSql = str.format(getVerSizeSql, r.masterID )
		sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, getVerSizeSql )
		if ( !sqlRes.ok  )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( sqlRes ) )
		end
		integer mvSize = sqlRes.data[1].size
		if( mvSize <= 100000000 )
			ret = $KPODOCEXTENSION.MergeUtils.merge( prgCtx, r.masterID, r.coverID )			
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		else
			prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			ret = $DistributedAgent.MapReducePkg.Map( prgCtx, "KPODOCEXTENSION_MergeDocumentsJob", Assoc{"masterID" : r.masterID, "coverID" : r.coverID } )
			ret = assoc{"ok":true, "message":"One of the files is more than 100MB. An independent merge process started. After some time the new version will be assigned to the master document."}
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
	end
end
