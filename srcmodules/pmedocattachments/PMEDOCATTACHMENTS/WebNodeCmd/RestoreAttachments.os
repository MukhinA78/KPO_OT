package PMEDOCATTACHMENTS::WebNodeCmd

public object RestoreAttachments inherits PMEDOCATTACHMENTS::WebNodeCmd::WebNodeCmd
	override	Boolean	fEnabled = TRUE
	override	Boolean	fIncludeNextURL = TRUE
	override	Integer	fMenuSectionID
	override	String	fName = [PME_ATTACHMENTS_HTML_LABEL.RestoreAttachmentsXLATEMsg]
	override	Integer	fPerms
	override	String	fQueryString = "func=pmeattachments.restoreAttachments&objID=%1"


	override script #'0 Setup'#	
		.fPerms = 0
		.fName = [PME_ATTACHMENTS_HTML_LABEL.RestoreAttachmentsXLATEMsg]
		.fIncludeNextUrl = true
		.fMenuSectionId = 0
		.fQueryString = "func=pmeattachments.restoreAttachments&objID=%1"
	
	endscript
	
	override function List _Nodetypes()		
		return	{ 144 }
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object	prgCtx,\				//	Program session.
		Dynamic	node,\					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		
		if( isUndefined( node ) || IsError( node ) )
			return false
		end
		
		Dynamic item, settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
		if( isUndefined( settings ) || !IsFeature( settings, 'classMain' ) )
			return false
		end	
		DAPINODE _node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID );
		if( isUndefined( _node ) || IsError( _node ) )
			return false
		end
		
		Assoc ncs = $Doctemplates.Util.GetClassifications( prgCtx, _node )
		Boolean	go = true;
		Boolean stat = $LLIapi.NodeUtil.CheckPermissions( _node, { $PModify } )
		if( !stat )
			return false;
		end
		if( !ncs.ok )
			return false;
		end
		for item in ncs.data
			if( item && item.pID == settings.classMain )
				go = false;
				break;
			end
		end
		if( !go )
			return false
		end
		
		return true
	end
	
	override function Boolean IsEnabled( \
		Object	prgCtx, \				//	Program session.
		Dynamic	node, \					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		
		Object		dapiCtx
		//Assoc		result
		Boolean		enabled = FALSE			//	Return value.
		//	Does the user have the required permissions?
		if ( ( node.permissions & .fPerms ) == .fPerms )
			if ( ( .fPerms & $PModify ) == $PModify )
				dapiCtx = prgCtx.DSession()
				if ( DAPI.NODE_NOT_RESERVED == node.Reserved || $LLIAPI.NodeUtil.UnreservableByID( dapiCtx, node.ReservedBy ) )
					enabled = ._SubclassIsEnabled( prgCtx, node, parent )
				end
			else
				enabled = ._SubclassIsEnabled( prgCtx, node, parent )
			end
		end
		
		if( enabled )
			String sqlStr = "select count( * ) from [PMERestoreAttachmentsHistory] where abs( DeletedNodeID ) = abs(" + Str.String( node.DataID ) + ")" 
			Assoc	checkEnabled = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			if( checkEnabled.ok )
				if( checkEnabled.data[1][1] > 0 )
					enabled = true
				else
					enabled = false
				end
			end 
		end
		return enabled
	end
end
