package KPOFIN::LLRequestHandlers::Invoices

public Object RenameByTemplate inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "objId", IntegerType, "objId", true } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		dapinode node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, .fArgs.objId )
		if( isError( node ) )
			.fError = Str.String(node)
			return Undefined
		end
				
		object llnode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
		dynamic nodeData = llnode.NodeCategoriesGet(node)
		if (!nodeData.ok)
			.fError = "Cannot get node category data"
			return Undefined
		end
		dynamic attrData = nodeData.attrData
		Assoc updateInfo = assoc{"attrData":attrData, "updateInfo": RecArray.Create({"AttrID", "New"})}
		
		Assoc attrValues = $sscommon.Utils.GetAttrValues(attrData, settings.FinanceInvoicesCategoryID)
		Integer key
		for key in Assoc.Keys(attrValues)
			RecArray.AddRecord(updateInfo.updateInfo, {key, attrValues.(key)})
		end
		Assoc res 
		Integer status = attrValues.(settings.StatusAttributeID)[1]
		if status in {settings.StatusToTreasury, settings.StatusToRecieved, settings.StatusToArchive, settings.StatusForApproval, settings.StatusToAPM}
			res = $KPOFIN.CallBackUtils.renameCompaundOnForApproval(prgCtx, settings, node, updateInfo, node)
		else
			res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo, node)
		end
		if (!res.ok)
			.fError = res.errMsg
			return Undefined
		end
		
		.fLocation = r.nextUrl 
		return undefined
	end
end
