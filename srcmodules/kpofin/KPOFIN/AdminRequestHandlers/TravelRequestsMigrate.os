package KPOFIN::AdminRequestHandlers

public Object TravelRequestsMigrate inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "limit", IntegerType, "limit rows", false }, \
				{ "skipCompounds", StringType, "skipCompounds", true, Undefined}
			}
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		String logFile = "C:\OPENTEXT\logs\TravelRequestsMigrate.txt"
		assoc retVal = Assoc{ "ok" : true, "errMsg" : Undefined }
		Dynamic		settings	=	$KPOFIN.Utils.getSettings(prgCtx)
		Assoc 	trFINsettings = $KPOFIN.Utils.getTRSettings(prgCtx)
		Assoc 	trHRsettings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'TRSettings' )
		$SSCOMMON.Utils.AgentLog( "--- start ---", logFile )		
		
		String query = "select ll.ID, dt.Name, lldoctype.ValStr as doctype, " + \
						" CASE " + \
						"     WHEN lldoctype.ValStr = N'Travel Cance' THEN 2 " + \
						"     WHEN lldoctype.ValStr = N'Travel Expen' THEN 3 " + \
						"     ELSE 1 /* Travel Order */ " + \
						" END AS doctype2, " + \
						" right(ll.ValStr, 10) as reference, CAST(vend2.Attr_RecordID as BIGINT) as VendorID, vend2.VendorID as vendorCode, vend2.VendorName, " + \
						"  dt.ParentID, ll.ValStr as pk, compounds.DataID as compoundDataID, compounds.Name as compoundName, compounds.StatusID,  compounds.Status from DTreeCore dt " + \
						" inner join LLAttrData ll on ll.ID = dt.DataID " + \
						" inner join KPO_FIN_InvoiceBinVendors vend2 on vend2.VendorID = ('00' + left(ll.ValStr, 8)) " + \
						" inner join LLAttrData lldoctype on lldoctype.ID = dt.DataID and lldoctype.DefID = %1 and lldoctype.AttrID = %2 " + \
						" INNER JOIN (SELECT llmax.ID, llmax.DefID, MAX(llmax.VerNum) AS v " + \
						"     FROM LLAttrData llmax " + \
						"     GROUP BY llmax.ID, llmax.DefID) mrev " + \
						"   ON ll.ID = mrev.ID AND ll.VerNum = mrev.v and ll.DefID = mrev.DefID " + \
						"   and lldoctype.ID = mrev.ID AND lldoctype.VerNum = mrev.v and lldoctype.DefID = mrev.DefID	 " + \
						" left join (select dt.DataID, dt.Name, RIGHT(vend.VendorID + llref.ValStr, 18) as pk, llstat.ValInt as StatusID, stat.Attr_Status as Status from DTreeCore dt " + \
						" inner join LLAttrData llref on llref.ID = dt.DataID " + \
						" inner join LLAttrData llvend on llvend.ID = dt.DataID	 " + \
						" inner join KPO_FIN_InvoiceBinVendors vend on llvend.ValInt = vend.Attr_RecordID and TRY_CAST(vend.VendorID AS INT) < 1000000 " + \
						" inner join LLAttrData llstat on llstat.ID = dt.DataID " + \
						" left join KPO_FIN_InvoiceStatuses stat on llstat.ValInt = stat.Attr_RecordID /* WHY LEFT JOIN ??? - inner join is very slowly? - i dont know why */ " + \
						" INNER JOIN (SELECT llmax.ID, llmax.DefID, MAX(llmax.VerNum) AS v " + \
						"     FROM LLAttrData llmax " + \
						"     GROUP BY llmax.ID, llmax.DefID) mrev " + \
						"   ON llref.ID = mrev.ID AND llref.VerNum = mrev.v and llref.DefID = mrev.DefID " + \
						"   and llvend.ID = mrev.ID AND llvend.VerNum = mrev.v and llvend.DefID = mrev.DefID " + \
						" 	and llstat.ID = mrev.ID AND llstat.VerNum = mrev.v and llstat.DefID = mrev.DefID " + \
						" where llref.DefID = %4 and llref.AttrID = %5  " + \
						"   and llvend.DefID = %4 and llvend.AttrID = %6 " + \
						"	and llstat.DefID = %4 and llstat.AttrID = %7 " + \
						" 	%8 " + \
						" and dt.Deleted = 0 and dt.SubType = 136) compounds on compounds.pk = ll.ValStr " + \
						" where ll.DefID = %1 and ll.AttrID = %3 and ll.VerNum > 0 " + \
						" and dt.Deleted = 0 and dt.SubType = 144 " + \
						" order by dt.ParentID, dt.DataID "
		
		String except = (IsDefined(.fArgs.skipCompounds) && length(.fArgs.skipCompounds) > 0) ? Str.Format(" and dt.DataID not in %1 ", .fArgs.skipCompounds) : ''
						
		query = Str.Format(query, 
							trHRsettings.categoryID, // 1
							trHRsettings.doctypeAttrID, // 2
							trHRsettings.requestIDAttr, // 3
							settings.FinanceInvoicesCategoryID, //4
							settings.ReferenceAttributeID, // 5
							settings.VendorCodeAttributeID, // 6
							settings.StatusAttributeID, // 7
							except // 8
						)
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !res.ok )
			$SSCOMMON.Utils.AgentLog( Str.String(res), logFile )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) )
		end
		
		retVal.totalCount = length(res.data)
		$SSCOMMON.Utils.AgentLog( Str.Format("totalCount: %1, limit: %2", retVal.totalCount, .fArgs.limit), logFile )
		RecArray data = res.data
		Integer parentID = Undefined
		DAPINODE parent = Undefined
		Integer mainDocID = Undefined
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		String parentInvoiceName
		retVal.successCount = 0
		Integer i = 1
		Record rec
		
		for rec in data
			if i > .fArgs.limit
				break
			end		
			retVal.currentRec = rec
			$SSCOMMON.Utils.AgentLog( Str.String(rec), logFile )
			parentID = rec.compoundDataID
			parent = Undefined
			mainDocID = Undefined
			
			CAPI.StartTransaction( con )
			
			if isUndefined(parentID)
				parentInvoiceName = Str.Format("Travel Request %1 | %2 | %3", rec.vendorCode, rec.vendorName, rec.reference)
				res = $KPOFIN.TRUtils.createParentForTR(prgCtx, settings, parentInvoiceName)
				if !res.ok
					retVal.ok = false
					retVal.errMsg = "Can't get container node"
					CAPI.EndTransaction( con, CAPI.rollback )
					$SSCOMMON.Utils.AgentLog( Str.String(retVal), logFile )
					break
				end
				parent = res.data
			else
				parent = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentID )
				if( isUndefined( parent ) || isError( parent ) )
					retVal.ok = false
					retVal.errMsg = "Can't get container node"
					CAPI.EndTransaction( con, CAPI.rollback )
					$SSCOMMON.Utils.AgentLog( Str.String(retVal), logFile )
					break
				end
			end
			
			res = $KPOFIN.Utils.getMainDocOfCompound(prgCtx, parent.pID)
				
			if res.ok
				mainDocID = res.data.DataID
			end 
			
			res = $KPOFIN.TRUtils.addTRCategory(prgCtx, parent, trFINsettings)
			if !res.ok
				retVal.ok = false
				retVal.errMsg = res.errMsg
				CAPI.EndTransaction( con, CAPI.rollback )
				$SSCOMMON.Utils.AgentLog( Str.String(retVal), logFile )
				break
			end
			
			DAPINODE pdfFileNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													rec.ID)
			if IsError(pdfFileNode) || IsUndefined(pdfFileNode)
				retVal.ok = false
				retVal.errMsg = Str.Format("Can't get pdfFileNode %1 : ", rec.ID, Str.String(pdfFileNode))
				CAPI.EndTransaction( con, CAPI.rollback )
				$SSCOMMON.Utils.AgentLog( Str.String(retVal), logFile )
				break
			end
			
			
			object llNode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
			res = llNode.NodeMove( pdfFileNode, parent, pdfFileNode.pName )
			if !res.ok
				retVal.ok = false
				retVal.errMsg = Str.Format("NodeMove error %1 : %2", rec.ID, Str.String(res.errMsg))
				CAPI.EndTransaction( con, CAPI.rollback )
				$SSCOMMON.Utils.AgentLog( Str.String(retVal), logFile )
				break
			end
				
			
			// update categories values
			assoc nodeData = llnode.NodeCategoriesGet( pdfFileNode )
			object llCompoundNode = $LLIAPI.LLNodeSubsystem.GetItem( 136 )
			assoc nodeCompoundData = llCompoundNode.NodeCategoriesGet( parent )
			nodeData.AttrData.DBDelete()
			nodeData.AttrData.fDefinitions = nodeCompoundData.AttrData.fDefinitions
			nodeData.AttrData.fData = nodeCompoundData.AttrData.fData
			
			
			if IsUndefined(mainDocID) 
				// if we create new compound, new uploaded first document become the "main" document
				list classIDs = { settings.FinanceCompoundInvoicesClassificationID, settings.FinanceInvoicesClassificationID }
				$CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, pdfFileNode.pID, classIDs, { 199, 196 } )
				
				$SSCOMMON.Utils.SetAttrValue(
					nodeData.attrData,
					settings.FinanceInvoicesCategoryID,
					settings.InvoicesTypeAttributeID,
					settings.InvoicesTypeTravelRequestValue )
		
				$SSCOMMON.Utils.SetAttrValue(
					nodeData.attrData,
					settings.FinanceInvoicesCategoryID,
					settings.VendorCodeAttributeID,
					rec.VendorID )
				
				$SSCOMMON.Utils.SetAttrValue(
					nodeData.attrData,
					settings.FinanceInvoicesCategoryID,
					settings.ReferenceAttributeID,
					rec.reference )
			else		
				// we add file to exist compound
				res = $KPOFIN.TRUtils.addTRCategory(prgCtx, pdfFileNode, trFINsettings)
				if !res.ok
					retVal.ok = false
					retVal.errMsg = "addTRCategory: " + res.errMsg
					CAPI.EndTransaction( con, CAPI.rollback )
					$SSCOMMON.Utils.AgentLog( Str.String(retVal), logFile )
					break
				end
			end
			
			$SSCOMMON.Utils.SetAttrValue(
					nodeData.attrData,
					trFINsettings.CategoryID,
					trFINsettings.DocumentTypeAttrID,
					rec.doctype2 )
			
			res =  llnode.NodeCategoriesUpdate( pdfFileNode, nodeData.attrData )
			if( !res.ok )
				retVal.ok = false
				retVal.errMsg = "NodeCategoriesUpdate " + res.errMsg
				CAPI.EndTransaction( con, CAPI.rollback )
				$SSCOMMON.Utils.AgentLog( Str.String(retVal), logFile )
				break
			end
			
			CAPI.EndTransaction( con, CAPI.COMMIT )
			$SSCOMMON.Utils.AgentLog( Str.Format("%1 %2", parent.pID, parent.pName), logFile )
			retVal.successCount += 1
			i += 1
		end	
		$SSCOMMON.Utils.AgentLog( Str.Format("successCount: %1", retVal.successCount), logFile )
		$SSCOMMON.Utils.AgentLog( "--- finish ---", logFile )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( retVal ) )
	end
end
