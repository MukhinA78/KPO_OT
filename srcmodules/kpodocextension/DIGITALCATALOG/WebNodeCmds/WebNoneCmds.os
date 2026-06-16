package DIGITALCATALOG::WebNodeCmds

public Object WebNoneCmds inherits WEBNODE::WebNodeCmd

	override function Boolean _SubclassIsEnabled(\
			Object	prgCtx,\
			Dynamic	node,\
			Dynamic	parent = Undefined )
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
end
