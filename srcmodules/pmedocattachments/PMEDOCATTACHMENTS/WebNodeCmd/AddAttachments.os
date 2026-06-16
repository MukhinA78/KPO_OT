package PMEDOCATTACHMENTS::WebNodeCmd

public object AddAttachments inherits PMEDOCATTACHMENTS::WebNodeCmd::WebNodeCmd
	override	Boolean	fEnabled = TRUE
	override	Boolean	fIncludeNextURL = TRUE
	override	Integer	fMenuSectionID
	override	String	fName = [PME_ATTACHMENTS_HTML_LABEL.AddAttachmentsXLATEMsg]
	override	Integer	fPerms
	override	String	fQueryString = "func=pmeattachments.addAttachments&objID=%1"

	
	override script #'0 Setup'#	
		.fPerms = 0
		.fName = [PME_ATTACHMENTS_HTML_LABEL.AddAttachmentsXLATEMsg]
		.fIncludeNextUrl = true
		.fMenuSectionId = 0
		.fQueryString = "func=pmeattachments.addAttachments&objID=%1"
		
	endscript
	
	override function List _Nodetypes()
		return	{ 144 }
	end
	// returned from 16.2 - correct logic
	override function Boolean _SubclassIsEnabled( \
		Object	prgCtx,\				//	Program session.
		Dynamic	node,\					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		if( node )
			Dynamic item, settings = $Pmedocattachments.Utils.getSettings( prgCtx )
			if( settings && IsFeature( settings, 'classifications' ) && length( settings.classifications ) > 0 )
				DAPINODE _node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID );
				if( _node && IsNotError( _node ) )
					Assoc ncs = $Doctemplates.Util.GetClassifications( prgCtx, _node )
					Boolean	go = true;
					Boolean stat = $LLIapi.NodeUtil.CheckPermissions( _node, { $PModify } )
					if( stat )
						if( ncs.ok )
							for item in ncs.data
								if( item && item.pID in settings.classifications )
									go = false;
									break;
								end
							end
							if( !go )
								return false
							end
						else
							return false
						end
					else
						return false
					end
				else
					return false
				end
			else
				return true
			end
		else
			return false;
		end
		
		return true
	end
	
	/* // 21.4 - after refactoring - incorrect logic
	override function Boolean _SubclassIsEnabled( \
		Object	prgCtx,\				//	Program session.
		Dynamic	node,\					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		
		if( isUndefined( node ) || IsError( node ) )
			return false
		end
		Dynamic item, settings = $Pmedocattachments.Utils.getSettings( prgCtx )
		if( !( settings && IsFeature( settings, 'classifications' ) && length( settings.classifications ) > 0 ) )
			return false
	 	end
	 	
		DAPINODE _node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID );
		if( isUndefined( _node ) || IsError( _node ) )
			return false
		end
		Assoc ncs = $Doctemplates.Util.GetClassifications( prgCtx, _node )
		if( !ncs.ok )
			return false
		end
		
		Boolean	go = true
		Boolean stat = $LLIapi.NodeUtil.CheckPermissions( _node, { $PModify } )
		if( !stat )
			return false
		end
		
		for item in ncs.data
			if( item && item.pID in settings.classifications )
				go = false
				break
			end
		end
		if( !go )
			return false
		end
		
		return true
	end
	*/
end
