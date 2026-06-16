package KPOFIN::LLRequestHandlers::Invoices

public object relocateAftrerFinishedFCWF inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "srcNodeName", StringType, "srcNodeName", true }, \
				{ "newNodeID", IntegerType, "newNodeID", true }, \
				{ "relocationsStr", StringType, "relocationsStr", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object	admPrgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		
		list copyToAbrs = Str.Elements( r.relocationsStr, ' ' )
		dapinode newNode = DAPI.GetNodeByID( admPrgCtx.DSession().fSession, r.newNodeID )
		
		object	llNode = $LLIAPI.LLNodeSubsystem.GetItem( newNode.pSubType )
		assoc	nodeData = llnode.NodeCategoriesGet( newNode )
		dynamic	attrData = nodeData.AttrData
		
		dynamic c, settings = $KPOFIN.Utils.getFCApprovalSettings( admPrgCtx )
		integer catID = settings.FinanceMemoCategoryID
		
		string newName = r.srcNodeName
		
		list key, catKeys = assoc.keys( attrData.fDefinitions )
		for c in catKeys 
			if( c[1] == catID )
				key = c
				break
			end
		end
		
		if( length( key ) > 0 )
			
			dynamic docType = attrData.fData.( key ).Values[ 1 ].( settings.DocTypeAttributeID ).Values[1]
			dynamic catType = attrData.fData.( key ).Values[ 1 ].( settings.CatTypeAttributeID ).Values[1]
			
			Assoc attrDefDocType
			for attrDefDocType in attrData.fDefinitions.(key).Children
				if attrDefDocType.DisplayName == 'Doc type'
					break
				end
			end
			
			Assoc attrDefCatOfMemo
			for attrDefCatOfMemo in attrData.fDefinitions.(key).Children
				if attrDefCatOfMemo.DisplayName == 'Category of Memo'
					break
				end
			end
			
			String t1, t2
			t1 = IsDefined(docType) ? ._getDictionaryText( admPrgCtx, attrDefDocType, docType) : ''
			t2 = IsDefined(catType) ? ._getDictionaryText( admPrgCtx, attrDefCatOfMemo, catType ) : ''
			
			newName	=	Str.Format('%1 %2 | %3', \
							Str.Trim( t1 ), \
							Str.Trim( t2 ), \
							Str.Trim( r.srcNodeName ) )
		end
		assoc res = $Kpofin.Utils.relocateAftrerFinishedFCWF( admPrgCtx, copyToAbrs, newNode, newName )
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true, "errMsg" : res.errMsg } ) )
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true } ) )
	end
	
	function String _getDictionaryText(Object prgCtx, Assoc attrDef, Integer value)
		String retVal = ''
		List res = $KPODICTIONARIES.Utils.getDisplayText(prgCtx, attrDef.DictionaryID, attrDef.DictionaryTableName, attrDef.CurrentPrimaryKey, {value})
		if length(res) == 0
			return retVal
		end
		return res[1]
	end
end