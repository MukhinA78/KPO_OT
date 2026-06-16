package KPOFIN::WebNodeCmd

public Object RenameByTemplate inherits WEBNODE::WebNodeCmd
	override	Boolean	fEnabled = true
	override	String	fName = "Rename by template"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 3
	override	String	fQueryString = 'func=kpofin.RenameByTemplate&objId=%1'
	override	Boolean	fIncludeNextURL = TRUE
				Assoc	fSettings
	
	override function List _Nodetypes()
	
		return	{ 136 }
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
		
		return .availabilityDocCheck( prgCtx, node.DataID, settings )
	end
	
	function boolean availabilityDocCheck( object prgCtx, Integer nodeID, assoc settings )
		
		if IsError( settings ) || IsUnDefined( settings )
			return false
		end
		
		if !( IsFeature(settings, 'FinanceCompoundInvoicesClassificationID' ) && IsDefined( settings.FinanceCompoundInvoicesClassificationID ) )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassificationNodesByNodeId( prgCtx, nodeID, true )
		if ( !nodeClssifications.ok )
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			if ( cl.pID in { settings.FinanceCompoundInvoicesClassificationID } )
				return true
			end
		end
		
		return false
		
	end
end
