package KPOFIN::WebNodeCmd

public object UnionMemoWithInvoice inherits WEBNODE::WebNodeCmd
	override	Boolean	fEnabled = true
	override	String	fName = "Union with invoice"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 3
	override	String	fQueryString = 'func=ll&objId=%1&objAction=UnionMemoWithInvoice'
	override	Boolean	fIncludeNextURL = TRUE
				Assoc	fSettings
	
	override function List _Nodetypes()
	
		return	{ 136 }
	end
	
	override function Boolean _SubclassIsEnabled(\
			Object	prgCtx,\
			Dynamic	node,\
			Dynamic	parent = Undefined )
		Assoc	cSettings	= $KPOFIN.Utils.getSettings( prgCtx )
		Object	dapiCtx		= prgCtx.DSession()
		Integer	userID = dapiCtx.fUserID
		assoc userInG = $KPOFIN.Utils.IsUserInGroup( prgCtx, \
			userID, \
			cSettings.OnlyFinanceGroupID )
		if( !userInG.ok || !userInG.found )
			return false
		end
		Assoc	settings = $KPOFIN.Utils.getFCApprovalSettings( prgCtx )
		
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
		
		if !( IsFeature(settings, 'FinanceFCMemorandumClassificationID' ) )
			
			return false
		end
		
		object	llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		assoc	nodeData = llnode.NodeCategoriesGet( node )
		
		list	attrKeys = assoc.keys( nodeData.AttrData.fData )
		dynamic key
		boolean go = false
		for key in attrKeys
			if( key[ 1 ] == settings.FinanceMemoCategoryID )
				go = true
				break
			end
		end
		if( !go )
			return false
		end
		/*
		string sqlChk = "select DataID, cl.* from DTree dt " +
						"inner join LLClassify cl on cl.ID = dt.DataID and cl.CID = %2 and cl.Status = N'accepted' " +
						"where dt.ParentID = %1"
		sqlChk = str.format( sqlChk, node.pID, settings.FinanceFCMemorandumClassificationID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlChk, false )
		if( res.ok && length( res.data ) > 0 )
			return true
		end
		*/
		return true
	end
end
