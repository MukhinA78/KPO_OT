package KPOFIN::WebNodeCmd

public object AddApprovedStampToDocument inherits WEBNODE::WebNodeCmd
	override	Boolean	fEnabled = true
	override	String	fName = "Add approved stamp"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 3
	override	String	fQueryString = 'func=ll&objId=%1&objAction=AddApprovedStampToDocument'
	override	Boolean	fIncludeNextURL = TRUE
				Assoc	fSettings
	
	override function List _Nodetypes()
	
		return	{ 144 }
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
		dapinode dNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.ParentID )
		if( isError( dNode ) )
			return false
		end
		//settings.stampingGroupID
		if!( isFeature( settings, "stampingGroupID" ) && isDefined( settings.stampingGroupID ) )
			return false
		end
		assoc	res	= $KPOFIN.Utils.getUsersOfGroup( prgCtx, settings.stampingGroupID )
		integer i = 1, uID = prgCtx.fUserID
		for( i = 1; i <= length( res.data); i += 1 )
			if( uID == res.data[ i ].id )
				break
			end
		end
		
		if( uID != res.data[ i ].id )
			return false
		end
		return .availabilityDocCheck( prgCtx, dNode, settings )
	end
	
	function boolean availabilityDocCheck( object prgCtx, dapinode patentNode, assoc settings )
		
		if IsError( settings ) || IsUnDefined( settings )
			return false
		end
		
		if !( IsFeature(settings, 'FinanceCompoundInvoicesClassificationID' ) && IsDefined( settings.FinanceCompoundInvoicesClassificationID ) )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, patentNode, true )
		if ( !nodeClssifications.ok )
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			if ( cl.pID in { settings.FinanceCompoundInvoicesClassificationID } )
				string sqlStr = Str.Format("select SignatureImg from [KPO_FIN_Signatures] where UserID = %1", prgCtx.fUserID)
				assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
				if !res.ok
					return false
				end
				
				if length(res.data) == 0
					return false
				end
				return true
			end
		end
		
		return false
		
	end
end
