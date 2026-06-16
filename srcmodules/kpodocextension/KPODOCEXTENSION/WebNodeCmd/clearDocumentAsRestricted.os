package KPODOCEXTENSION::WebNodeCmd

public Object clearDocumentAsRestricted inherits KPODOCEXTENSION::WebNodeCmd::WebNodeCmd
	
	override boolean fEnabled = True 
	override string fName = 'Clear Restrict of Document'
	override string fQueryString = 'func=ll&objID=%1&objAction=delRestrictDocument&nextURL=%2' 
	override integer fMenuSectionID = 1
	
	override function list _Nodetypes()
		
		return { $TypeDocument }
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object		prgCtx,\					//	Program session.
		Dynamic		node,\						//	WebNodes view row.
		Dynamic		parent		= Undefined )	//	WebNodes view row.
		
		assoc settings = $Kpodocextension.RestrictUtils.getRestrictedSettings( prgCtx )
		
		if( !settings )
			return false
		end
		
		integer rGrID = settings.restrictGroupID
		integer cUID = prgCtx.fUserID
		integer rootID = settings.RestrictedFolderID
		integer classID = settings.RestrictingClassificationID
		
		// check Group
		assoc uBelongG = $SSCommon.Utils.IsUserInGroup( prgCtx, cUID, rGrID )
		
		if( !uBelongG.ok )
			return false
		end
		if( !uBelongG.Found )
			return false
		end
		
		// check Group
		string sqlStr = "select * from DTreeAncestors where AncestorID = %1 and DataID=%2"
		sqlStr = str.format( sqlStr, rootID, node.DataID )
		
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if ( !res.ok )
			return false
		end
		if ( length( res.data ) <= 0 )
			return false
		end
		
		// check Classification
		
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID ), true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		boolean isExist = false
		Dynamic	cl
		for cl in nodeClssifications.data
			if ( cl.pID == classID )
				isExist = true
				break
			end
		end
		
		if( !isExist )
			return false
		else
			return true
		end
	end
	
	override function string _QueryString(record args, dynamic node)
		
		return Str.Format( .fQueryString, node.dataId, Web.Escape( args.nextUrl ) )
	end
end
