package DIGITALCATALOG::WebNodeCmds

public Object Classifications inherits DIGITALCATALOG::WebNodeCmds::WebNoneCmds
	override	Boolean	fEnabled = true
	override	String	fName = "Classifications"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 4
	override	String	fQueryString = 'func=ll&objID=%1&objAction=Classifications'
	override	Boolean	fIncludeNextURL = TRUE
	
	override function List _Nodetypes()
		
		return	{ $TypeCompoundDoc }
	end
	
	override function Boolean _SubclassIsEnabled(\
			Object	prgCtx,\
			Dynamic	node,\
			Dynamic	parent = Undefined )
			
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( isAdmin )
			return true
		end
		
		dynamic cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if( isUndefined( cs ) || isError( cs ) )
			return true
		end
		
		Dynamic		cl
		Boolean		go = false
			
		if !IsFeature( cs, 'MDRCompaundClassificationID' ) || IsUnDefined( cs.MDRCompaundClassificationID )
			
			return true
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.DataID ), true )
		if ( !nodeClssifications.ok )
			
			return true
		end
		
		for cl in nodeClssifications.data
			if ( cl.pID == cs.MDRCompaundClassificationID )
				go = true
				break
			end
		end
		
		if( !go )
			return true
		end
		
		return false
	end
	
	override function List _CmdTypes()
		
		return	{ \
					'Info' \
				}
	end
end
