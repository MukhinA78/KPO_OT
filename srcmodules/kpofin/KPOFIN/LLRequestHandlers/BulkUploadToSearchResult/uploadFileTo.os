package KPOFIN::LLRequestHandlers::BulkUploadToSearchResult

public object uploadFileTo inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "parentID", IntegerType, "parentID", true }, \
				{ "send", BooleanType, "send", true } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()//.PrgSession()
		assoc		settings = $KPOFIN.Utils.getSettings( prgCtx )
		// Check what the parent is "Finance Invoice compaund"
		dapiNode	parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, r.parentID )
		boolean		go = .availabilityCompaundCheck( prgCtx, parentNode, settings )
		if( !go )
			$SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg":"This compaund document isn't invoice compaund." } ) )
		end
		// check what compaund is anccesstor of treasury or archive
		go = .checkTreasuryOrAschive( prgCtx, r.parentID, settings.invTreasureParentID, settings.invArchiveParentID )
		if( !go )
			$SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg":"This compaund document has not orphan of treasury or archive." } ) )
		end
		string fileName = r.file_filename
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : fileName }
		Assoc res = $KPOFIN.Utils.CreateNode( prgCtx, parentNode, fileName, fileInfo )
		
		if( res.ok && r.send )
			// send to archive parentNode- compaundNode
			string sqlStr = "select dt.DataID from DTree dt " + \
							"inner join LLClassify lc on lc.ID = dt.DataID " + \
							"where dt.ParentID=%1 and lc.CID = %2 "
			string sqlStm = str.format( sqlStr, parentNode.pID, settings.FinanceInvoicesClassificationID )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStm )
			
			if( length( res.data ) <= 0 )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true } ) )
			end
			dapinode invNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data[1].DataID )
			object llnode = $LLIApi.LLNodeSubsystem.GetItem( invNode.pSubType )
			assoc nodeData = llnode.NodeCategoriesGet( invNode )
			
			if( !nodeData.ok )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true } ) )
			end
			//dynamic attrData = nodeData.AttrData
			$SSCOMMON.Utils.SetAttrValue(
				nodeData.AttrData,
				settings.FinanceInvoicesCategoryID,
				settings.StatusAttributeID,
				settings.StatusToRecieved )
			
			res = llNode.NodeCategoriesUpdate( invNode, nodeData.AttrData )
			echo( 1 )
		end
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) ) 
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true } ) )
	end
	
	function boolean checkTreasuryOrAschive( object prgCtx, integer compaundID, integer treasuryRootID, integer archiveRootID )
		string sqlStr = " select DataID from DTreeAncestors where AncestorID in ( %1, %2 ) and DataID = %3"
		sqlStr = str.format( sqlStr, treasuryRootID, archiveRootID, compaundID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false)
		if ( res.ok && length( res.data ) > 0 )
			return true
		end
		return false
	end
	
	function boolean availabilityCompaundCheck( object prgCtx, dapinode node, assoc settings )
		Dynamic		cl
		Boolean		go = false
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
		
		if !IsFeature( settings, 'FinancecompoundInvoicesClassificationID' ) || IsUnDefined( settings.FinancecompoundInvoicesClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		for cl in nodeClssifications.data
			if ( cl.pID == settings.FinanceCompoundInvoicesClassificationID )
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
