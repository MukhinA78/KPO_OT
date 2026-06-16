package KPOHR::Utils

public Object TRUtils inherits KPOHR::KpohrRoot
	function void _test()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		DAPINODE parent = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, 6746306) 
		
		Assoc res = .CreateShortcutTrInInvoice(prgCtx, parent, '1002')
		
		parent = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, 9425475) 
		res = .CreateShortcutInvoiceInTr(prgCtx, parent, '1002')
		echo(res)
	end
	
	function Assoc CreateShortcutInvoiceInTr(object prgCtx, DAPINODE parent, String requestID = '')
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpofin', 'Invoices' )
		
		String query = "select distinct dt.DataID from DTreeCore dt " + \
						" inner join LLAttrData ll on ll.ID = dt.DataID " + \
						" INNER JOIN (SELECT llmax.ID, MAX(llmax.VerNum) AS v " + \
						  " FROM LLAttrData llmax " + \
						  " GROUP BY llmax.ID) mrev " + \
						  " ON ll.ID = mrev.ID AND ll.VerNum = mrev.v " + \
						" where ll.DefID = %1 and ll.AttrID = %2 and ll.ValStr = N'%3' " + \
						" and dt.Deleted = 0 and dt.SubType = 136"
		
		query = Str.Format(query, settings.FinanceInvoicesCategoryID, settings.ReferenceAttributeID, requestID)
		Assoc res = $SSCommon.Utils.execSQL( prgCtx, this, query )
		
		if( !res.ok )
			return res
		end
		
		if length( res.data ) == 0
			retVal.ok = true //this case is not error
			retVal.errMsg = "Original node for alias not found"
			return retVal	
		end
		
		DAPINODE original = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data[1].DataID ) 
		if isError( original )
			retVal.ok = false
			retVal.errMsg = "Can not get node by ID = " + str.string( res.data[1].ParentID ) + " : " + Str.String(original)
			return retVal
		end 
		
		res = $CMBASE.Utils.CreateAlias(prgCtx, original, parent)
		if !res.ok
			return res
		end
		
		retVal.data = res.alias
		
		return retVal
		
	end
	
	function Assoc CreateShortcutTrInInvoice(object prgCtx, DAPINODE parent, String requestID = '')
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'TRSettings' )
		
		String query = "select distinct dt.ParentID from DTreeCore dt " + \
					" inner join LLAttrData ll on ll.ID = dt.DataID " + \
					" INNER JOIN (SELECT llmax.ID, MAX(llmax.VerNum) AS v " + \
					    " FROM LLAttrData llmax " + \
					    " GROUP BY llmax.ID) mrev " + \
					  " ON ll.ID = mrev.ID AND ll.VerNum = mrev.v " + \
					" where ll.DefID = %1 and ll.AttrID = %2 and ll.ValStr = N'%3' " + \
					" and dt.Deleted = 0"
					
		query = Str.Format(query, settings.categoryID, settings.requestIDAttr, requestID)
		Assoc res = $SSCommon.Utils.execSQL( prgCtx, this, query )
		
		if( !res.ok )
			return res
		end
		
		if length( res.data ) == 0
			retVal.ok = true //this case is not error
			retVal.errMsg = "Original node for alias not found"
			return retVal	
		end
		
		DAPINODE original = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data[1].ParentID ) 
		if isError( original )
			retVal.ok = false
			retVal.errMsg = "Can not get node by ID = " + str.string( res.data[1].ParentID ) + " : " + Str.String(original)
			return retVal
		end 
		
		res = $CMBASE.Utils.CreateAlias(prgCtx, original, parent)
		if !res.ok
			return res
		end
		
		retVal.data = res.alias
		
		
		//for compound only
		if parent.pSubType == 136
			Assoc orderAssoc = assoc{'compact':false, retVal.data.pID:99} // compact - means like standard option Sequential Renumbering (1,2,3)
			res = $LLIAPI.LLNodeSubsystem.GetItem( 136 ).NodeReorganize( parent, orderAssoc )
			if ( !res.ok )
				return res
			end
		end
		
		return retVal
	end
end
