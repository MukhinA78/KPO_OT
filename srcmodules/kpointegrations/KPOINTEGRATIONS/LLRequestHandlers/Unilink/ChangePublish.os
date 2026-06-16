package KPOINTEGRATIONS::LLRequestHandlers::Unilink

public object ChangePublish inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#

	override	Boolean	fEnabled = True
	override	String	fFuncPrefix = 'pmeuni'
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		String		stmt
		Integer		versionid, major, minor, ismajorminor, ch
		Assoc		dbResult, res=Assoc{"ok":true, "errMsg":""}
		
		if !IsDefined( r.nodeid ) || IsError ( Str.StringToInteger( r.nodeid ) )
			res = Assoc{ "ok":false, "errMsg":[PMEUNILINK_LABELS.UndefinedNodeIDError] }
		else
			Integer nodeid =  Str.StringToInteger( r.nodeid )
			if !IsDefined( r.versionid ) || IsError ( Str.StringToInteger( r.versionid ) )
				res = Assoc{ "ok":false, "errMsg":[PMEUNILINK_LABELS.UndefinedVersionIDError] }
			else
				versionid =  Str.StringToInteger( r.versionid )
				major =  Str.StringToInteger( r.major )
				minor =  Str.StringToInteger( r.minor )
				ismajorminor = Str.StringToInteger( r.isminormajor )
				ch	= $KPOINTEGRATIONS.Unilink.GetPublishVersionID( prgCtx, nodeid )
				if( ch && ch >= 0	)
					if( versionid < 0 )
						stmt = Str.Format( "DELETE PMEDOCS_UNILINK WHERE [DocID]=%1", nodeid )
					else
						stmt = Str.Format( "UPDATE PMEDOCS_UNILINK SET [Ver] = %1, [MajorVer] = %2, [MinorVer] = %3, [IsMajorMinorVer] = %4 where DocID = %5", versionid, major, minor, ismajorminor, nodeid )
					end
				else
					if( versionid > 0 )
						stmt = Str.Format( "INSERT INTO PMEDOCS_UNILINK ( [DocID], [MajorVer], [MinorVer], [IsMajorMinorVer], [Ver] ) VALUES ( %1, %2, %3, %4, %5 )", nodeid, major, minor, ismajorminor, versionid )
					end
				end
		 		dbResult = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, True );
			 	res = dbResult;
			end
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) );
	end	
end
