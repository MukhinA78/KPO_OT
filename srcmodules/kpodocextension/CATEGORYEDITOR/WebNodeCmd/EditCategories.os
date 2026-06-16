package CATEGORYEDITOR::WebNodeCmd

public object EditCategories inherits WEBNODE::WebNodeCmd
	override	Boolean	fEnabled = true
	override	String	fName = "Edit categories"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 3
	override	String	fQueryString = 'func=ll&objId=%1&objAction=editReleaseCategories'
	override	Boolean	fIncludeNextURL = TRUE
				Assoc	fSettings
	
	override function List _Nodetypes()
	
		return	{136}
	end
	
	override function Boolean _SubclassIsEnabled(\
			Object	prgCtx,\
			Dynamic	node,\
			Dynamic	parent = Undefined )
		dynamic cs = $CATEGORYEDITOR.Utils.getCommonSettings( prgCtx )
		if( isUndefined( cs ) || isError( cs ) )
			return true
		end
		
		Dynamic	cl, s
		Boolean	go = false
			
		if !IsFeature( cs, 'ClassificationID' ) || IsUnDefined( cs.ClassificationID )
			
			return true
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.DataID ), true )
		if ( !nodeClssifications.ok )
			
			return true
		end
		
		for cl in nodeClssifications.data
			for s in cs.rules
				if ( cl.pID == s.ClassificationID )
					go = true
					break
				end
			end
			if (go)
				break
			end
		end
		
		if( go )
			return true
		end
		
		return false
	end
end
