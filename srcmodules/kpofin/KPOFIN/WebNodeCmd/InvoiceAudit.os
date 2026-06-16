package KPOFIN::WebNodeCmd

public object InvoiceAudit inherits WEBNODE::WebNodeCmd
	override	Boolean	fEnabled = true
	override	String	fName = "Invoice audit"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = -1
	override	String	fQueryString = 'func=ll&objID=%1&objAction=InvoiceAudit'
	override	Boolean	fIncludeNextURL = TRUE
	
	override function List _Nodetypes()
	
		return	{ 144 }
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
		Assoc	settings = $KPOFIN.Utils.getSettings( prgCtx )
		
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
		
		Boolean		go = false
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
		
		if !IsFeature(	settings, 'FinanceInvoicesClassificationID' ) || 
						IsUnDefined( settings.FinanceInvoicesClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			if ( cl.pID == settings.FinanceInvoicesClassificationID )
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
