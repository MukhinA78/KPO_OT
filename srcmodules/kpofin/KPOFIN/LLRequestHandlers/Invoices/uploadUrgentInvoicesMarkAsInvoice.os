package KPOFIN::LLRequestHandlers::Invoices

public object uploadUrgentInvoicesMarkAsInvoice inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	dynamic	fCtxOut
	dynamic	fCon
	override	List fPrototype =\
			{\
				{ "newNodeID", IntegerType, "newNodeID", false }, \
				{ "CatType", IntegerType, "CatType", true }, \
				{ "DocType", IntegerType, "DocType", true }, \
				{ "IsInvoice", BooleanType, "DocType", true }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object	llNode
		assoc	res, settings
		boolean isMemo = true
		Object	originPrgCtx = .PrgSession()
		Object	prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		
		.fCon = prgCtx.fDbConnect.fConnection
		.fCtxOut = ctxOut
		
		settings = $KPOFIN.Utils.getSettings( prgCtx )
		dynamic newNode = DAPI.GetNodeById(	prgCtx.DapiSess(),\
											DAPI.BY_DATAID,\
											r.newNodeID )
		if( isError( newNode ) )
			
			return ._error( str.format( "Error get node by ID = %1. Original Error: %2", r.newNodeID, Error.ErrorToString( newNode ) ) )
		end
		
		dynamic FCApproveSettings = $KPOFIN.Utils.getFCApprovalSettings( prgCtx )
		
		if( r.DocType && r.CatType )
			string sqlStr = str.format( "select [Attr_Priority], [Attr_IsMemo] from [KPO_FIN_CategoriesOfMemo] where Attr_RecordID = %1", r.CatType )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if( res.ok && length( res.data ) > 0 )
				if( res.data[1].Attr_IsMemo )
					isMemo = true
				else
					isMemo = false
				end
				//isMemo = !!( res.data[1].Attr_IsMemo ) ? !!true : !!false
			end
		end
		
		if( isMemo )
			res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, newNode.pID, { FCApproveSettings.FinanceFCMemorandumClassificationID, settings.FinanceInvoicesClassificationID }, { 199, 196 } )
		else
			res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, newNode.pID, { settings.FinanceInvoicesClassificationID }, { 199, 196 } )
		end
		if( !res.ok )
			return ._error( res.errMsg )
		end
		
		llNode = $LLIApi.LLNodeSubsystem.GetItem( newNode.pSubType )
		dynamic nodeData = llnode.NodeCategoriesGet( newNode )
		llNode.NodeCategoriesUpdate( newNode, nodeData.attrData )
		
		boolean runWF = .checkRunWF( prgCtx, r.DocType, r.CatType )
		if( runWF )
			res = $kpowfextention.WFUtils.InitiateWFfromItem( originPrgCtx,	FCApproveSettings.FCApproveMapID,	newNode )
			
			if( !res.ok )
				return ._error( res.errMsg )
			end
		else
			//relocate document to required destination
			object admPrgCtx = $SSCommon.Utils.getAdminPrgCtx()
			DAPINODE	srcNode = DAPI.GetNodeByID( admPrgCtx.DSession().fSession, newNode.pParentID )
			//
			string sqlStr =	"select	  case when Attr_APApproval = 1 then 'AP '  else '' end + " + \ 
							" case when Attr_TrApproval = 1 then 'Tr '  else '' end + " + \ 
							" case when Attr_FAApproval = 1 then 'FA '  else '' end +  " + \ 
							" case when Attr_TrSlApproval = 1 then 'TrSl '  else '' end " + \ 
							" relocations " + \ 
					" from KPO_FIN_CategoriesOfMemo where Attr_RecordID = %1"
			sqlStr = str.format( sqlStr, r.CatType )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if!( res.ok && length( res.data ) > 0 )
				return assoc{ "ok" : false, "errMsg" : "Error: Can't find distanation folders for memo relocate."}
			end
			string relocationsStr = Str.Trim(res.data[ 1 ].relocations )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, 
			web.ToJSON( assoc{	"ok" : true, 
								"relocate":assoc{"copyToAbrs":relocationsStr, "newNodeID":newNode.pID, "srcNodeName" : srcNode.pName },
								"node":assoc{	"id":newNode.pID,
								"url": $KPOFIN.Utils.getNodeCatUrl(newNode.pID, .Url())},
								"status": "OK" } ) )
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, 
			web.ToJSON( assoc{	"ok" : true,
								"isInvoice":true,
								"node":assoc{	"id":newNode.pID,
								"url": $KPOFIN.Utils.getNodeCatUrl(newNode.pID, .Url())},
								"status": "OK" } ) )
	end
	
	function boolean checkRunWF( object prgCtx, integer docType, integer catType )
		
		string sqlStr = str.format( "select [Attr_RunWF] from [KPO_FIN_CategoriesOfMemo] where [Attr_RecordID] = %1", catType )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( res.ok && length( res.data ) > 0 )
			return ( res.data[ 1 ].Attr_RunWF )
		end
		return false
	end
	
	function dynamic _error( string errorMessage )
		CAPI.EndTransaction( .fCon, CAPI.rollback )
		return $SSCOMMON.Utils.sendJSON( .fCtxOut, this,
				web.ToJSON( assoc{ "ok" : false, "status": Str.String( errorMessage ) } ) )
	end
end
