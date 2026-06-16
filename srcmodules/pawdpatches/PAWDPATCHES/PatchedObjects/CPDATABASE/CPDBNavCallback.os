package PAWDPATCHES::PatchedObjects::CPDATABASE

public Object CPDBNavCallback inherits CPDATABASE::CPDBLivelinkNavigationCallback::CPDBNavCallback


	override function Assoc Execute(\
		Object		prgCtx,\
		Record		request )

		Dynamic apiError
		String  errMsg
		Assoc   items
		Assoc   retVal

		Boolean ok = TRUE
		String  scriptName = request.SCRIPT_NAME


		// set up system menu items
		Assoc   item_1 = ._NewItem()


		item_1.func_url = '?func=cpdb.SearchOrAdd'
		item_1.name = [CPDATABASE_HTMLLABEL.ContractPartners]
		
		// PATCHED: PAWDPATCHES - Fix "WARN Could not deserialize OScript object from: P" in console
		//items.( item_1.name ) = item_1
		items.( '10' + '3' + Str.ValueToString( 10 ) + '.0' + item_1.name ) = item_1
		// PATCHED END
		if ( IsUndefined( retVal.ok ) )

			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.items = items

		end

		return retVal

	end

end
