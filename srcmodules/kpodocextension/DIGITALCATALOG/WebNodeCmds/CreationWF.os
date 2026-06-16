package DIGITALCATALOG::WebNodeCmds

public Object CreationWF inherits DIGITALCATALOG::WebNodeCmds::WebNoneCmds
	override	Boolean	fEnabled = true
	override	String	fName = "MDR Creation"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 4
	override	String	fQueryString = 'func=ll&objID=%1&objAction=CreationWF'
	override	Boolean	fIncludeNextURL = false
	
	override function List _Nodetypes()
		
		return	{ $TypeCompoundDoc }
	end
	
	override function List _CmdTypes()
		
		return	{ \
					'Info' \
				}
	end
	
	override function Boolean _SubclassIsEnabled(\
			Object	prgCtx,\
			Dynamic	node,\
			Dynamic	parent = Undefined )
		dynamic cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if( isUndefined( cs ) || isError( cs ) )
			return false
		end
		
		Dynamic		cl
		Boolean		go = false
			
		if !IsFeature( cs, 'MDRCompaundClassificationID' ) || IsUnDefined( cs.MDRCompaundClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.DataID ), true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		for cl in nodeClssifications.data
			if ( cl.pID == cs.MDRCompaundClassificationID )
				go = true
				break
			end
		end
		
		if( !go )
			return false
		end
		
		return true
	end
end
