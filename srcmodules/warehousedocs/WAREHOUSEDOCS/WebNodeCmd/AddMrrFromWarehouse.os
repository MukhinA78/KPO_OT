package WAREHOUSEDOCS::WebNodeCmd

public object AddMrrFromWarehouse inherits WEBNODE::WebNodeCmd
	override	Boolean	fEnabled = true
	override	String	fName = [WAREHOUSEDOCS_HTML_LABEL.AddMrrFromWarehouse]
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 3
	override	String	fQueryString = 'func=ll&objId=%1&objAction=info&parentID=%2'
	override	Boolean	fIncludeNextURL = TRUE
				Assoc	fSettings
	
	override function List _Nodetypes()
	
		return	{ 144, 136 }
	end
	
	override function Boolean _SubclassIsEnabled(\
			Object	prgCtx,\
			Dynamic	node,\
			Dynamic	parent = Undefined )
		Assoc	settings = $KPOFIN.Utils.getSettings( prgCtx )
		.fSettings = settings
		
		if( !isDefined( node ) || !isDefined( node.DataID ) )
			return false
		end
		dapinode dNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID )
		if( isError( dNode ) )
			return false
		end
		return .availabilityDocCheck( prgCtx, dNode, settings )
	end
	
	function boolean availabilityDocCheck( object prgCtx, dapinode node, assoc settings )
		
		if IsError( settings ) || IsUnDefined( settings )
			return false
		end
		
		if !( ( IsFeature(settings, 'FinanceInvoicesClassificationID' ) && IsDefined( settings.FinanceInvoicesClassificationID ) ) ||
			( IsFeature(settings, 'FinanceCompoundInvoicesClassificationID' ) && IsDefined( settings.FinanceCompoundInvoicesClassificationID ) ) )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			if ( cl.pID in {settings.FinanceInvoicesClassificationID,  settings.FinanceCompoundInvoicesClassificationID} )
				return true
			end
		end
		
		return false
		
	end
	
	override function String _QueryString(\
			Record		args,\
			Dynamic		node )
		
		String		queryString
		Assoc settings = .fSettings
		if node.SubType == 144
			queryString = Str.Format( .fQueryString, settings.invMrrQueryID, node.ParentID )
		else
			queryString = Str.Format( .fQueryString, settings.invMrrQueryID, node.DataID )
		end
		
		return queryString
	end
end