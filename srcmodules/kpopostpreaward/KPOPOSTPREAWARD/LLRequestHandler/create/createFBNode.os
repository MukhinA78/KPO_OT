package KPOPOSTPREAWARD::LLRequestHandler::create

public Object createFBNode inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype = { \
		{ "ContractWS_ID", IntegerType, "ContractWS_ID", false }, \
		{ "nodeName", StringType, "nodeName", false }, \
		{ "uMID", integerType, "uMID", true }, \
		{ "DeputyUMID", integerType, "DeputyUMID", true }, \
		{ "DeligateFrom", StringType, "DeligateFrom", true }, \
		{ "DeligateTo", StringType, "DeligateTo", true } \
	}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object	prgCtx = r.prgCtx
		Object	admPrgCtx = $SSCommon.Utils.getAdminPrgCtx()
		assoc cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		if( !isDefined( cs ) )
			return .err( ctxOut, "Module KPOPostPreAward is't configured." )
		end
		
		prgCtx.fDbConnect.StartTrans()
		
		assoc containerNodeData = $KPOPostPreAward.Utils.getChildFolderByName( admPrgCtx, cs.feedBackRootFolderID, cs, r.ContractWS_ID )
		integer containerNodeID
		if( containerNodeData.ok )
			containerNodeID = containerNodeData.node.pID
		else
			prgCtx.fDBConnect.EndTrans( false )
			return .err( ctxOut, "Get container node Error: " + containerNodeData.errMsg )
		end
		
		dynamic wsNode = DAPI.GetNodeByID(admPrgCtx.DapiSess(), DAPI.BY_DATAID, r.ContractWS_ID )
		dynamic parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, containerNodeID )
		dynamic tmplNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, cs.feedBackTemplateID )
		
		if( isError( wsNode ) || isError( parentNode ) || isError( tmplNode ) )
			prgCtx.fDBConnect.EndTrans( false )
			return .err( ctxOut, "Error getting requireds nodes." )
		end
		
		object llFBnode = $LLIApi.LLNodeSubsystem.GetItem( 800100 )
		object llWSnode = $LLIApi.LLNodeSubsystem.GetItem( 848 )
		object llTmplNode = $LLIApi.LLNodeSubsystem.GetItem( 144 )
		
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.wsNode = wsNode
		
		assoc res = llFBnode.NodeAlloc( parentNode, r.nodeName, allocInfo, undefined )
		
		if ( !res.ok )
			prgCtx.fDBConnect.EndTrans( false )
			return .err( ctxOut, str.format( "Alloc node error: %1 ",  Str.String( res.errMsg ) ) )
		end
		
		dynamic newNode = res.node
		wsNode = wsNode
		
		assoc createInfo
		createInfo.wsNode = wsNode
		
		// Create the node (finally!)
		res = llFBnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if ( !res.ok )
			prgCtx.fDBConnect.EndTrans( false )
			return .err( ctxOut, str.format( "Create node error: %1 ",  Str.String( res.errMsg ) ) )
		end
		
		assoc wsCatsData = llWSnode.NodeCategoriesGet( wsNode )
		assoc tmplCatsData = llTmplNode.NodeCategoriesGet( tmplNode )
		assoc dstCatsData = llWSnode.NodeCategoriesGet( newNode )
		
		Dynamic wsAttrData = wsCatsData.attrData
		Dynamic tmplAttrData = tmplCatsData.attrData
		
		list cats =  Assoc.Keys( wsAttrData.fDefinitions )
		integer i = 1
		for( i = 1; i<=length( cats ); i += 1 )
			dstCatsData.attrData.AttrGroupAdd( cats[ i ][ 1 ], cats[i][2] )
		end
		list tmplcats =  Assoc.Keys( tmplAttrData.fDefinitions )
		for( i = 1; i<=length( tmplcats ); i += 1 )
			dstCatsData.attrData.AttrGroupAdd( tmplcats[ i ][ 1 ], tmplcats[ i ][ 2 ] )
		end
		//res = attrData.AttrGroupAdd( settings.FinanceInvoicesCategoryID )
		dynamic cNum
		for( i = 1; i<=length( cats ); i += 1 )
			dstCatsData.attrData.fData.( cats[ i ] ) = wsCatsData.attrData.fData.( cats[ i ] )
			
			dstCatsData.attrData.Upgrade(cats[ i ][ 1 ])
			
			if( cats[ i ][1] == cs.AttributesCategoryID )
				
				cNum = wsCatsData.attrData.fData.( cats[ i ] ).Values[ 1 ].( cs.ContractNumberAttributeID ).Values[ 1 ]
			end
		end
		for( i = 1; i<=length( tmplcats ); i += 1 )
			
			dstCatsData.attrData.Upgrade(tmplcats[ i ][ 1 ])
			
			dstCatsData.attrData.fData.( tmplcats[ i ] ) = tmplCatsData.attrData.fData.( tmplcats[ i ] )
		end
		
		// Set Vendor Status Attribute
		if( cNum )
			Dynamic	ss	=	$KPOPOSTPREAWARD.Utils.getSAPSettings( prgCtx )
			if IsUndefined( ss )
				prgCtx.fDBConnect.EndTrans( false )
				return .err( ctxOut, "Err: Can't read SAP settings" )
			end
			assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams(
									prgCtx, 
									ss.SAPSystem,
									"", 
									ss.SAPFM,
									assoc{	ss.InputParamName: assoc{
										"name" : ss.InputParamName,
										"value":cNum } },
									undefined,
									{	assoc{"value":ss.OutputParamName},
										assoc{"value":ss.OutputParamName2},
										assoc{"value":"EV_VENDOR_STATUS"} }
									)
			if( !SAPData.ok )
				prgCtx.fDBConnect.EndTrans( false )
				return .err( ctxOut, SAPData.errMsg )
			end
			dynamic vs
			if( isFeature( SAPData, 'SAPreturn') && SAPData.SAPreturn && isFeature(SAPData.SAPreturn, "EV_VENDOR_STATUS") )
				vs = SAPData.SAPreturn.EV_VENDOR_STATUS
			end
			
			for( i = 1; i<=length( tmplcats ); i += 1 )
				if( tmplcats[ i ][ 1 ] == cs.FeedBackCategoryID )
					if( vs )
						dstCatsData.attrData.fData.( tmplcats[ i ] ).Values[ 1 ].( cs.VendorStatusAttributeID ).Values[ 1 ] = vs
					end
					if( isFeature( r, "uMID" ) && isDefined( r.uMID ) && r.uMID > 0  )
						dstCatsData.attrData.fData.( tmplcats[ i ] ).Values[ 1 ].( cs.PerformedManagerUserAttributeID ).Values[ 1 ] = r.uMID
					end
					break
				end
			end
		end
		
		res = llFBnode.NodeCategoriesUpdate( newNode, dstCatsData.attrData )
		if( !res.ok )
			prgCtx.fDBConnect.EndTrans( false )
			return .err( ctxOut, str.format( "Category update: %1 ",  Str.String( res.errMsg ) ) )
		end
		
		// Fill UM Delegation Table if delegation is fill
		if( r.DeputyUMID )
			string sqlStr = "insert into [KPO_PPA_UMDelegates]( [FBNodeID], [UMID], [DeputyID], [DelegateFrom], [DelegateTo]) values ( %1, %2, %3, N'%4', N'%5')"
			sqlStr = str.format( sqlStr, newNode.pID, r.uMID, r.DeputyUMID, r.DeligateFrom, r.DeligateTo )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if( !res.ok )
				prgCtx.fDBConnect.EndTrans( false )
				return .err( ctxOut, str.format( "Error in the process adding deligation : %1 ",  Str.String( res.errMsg ) ) )
			end
		end
		
		prgCtx.fDBConnect.EndTrans( true )
		return .ok( ctxOut, newNode.pID )
	end
end
