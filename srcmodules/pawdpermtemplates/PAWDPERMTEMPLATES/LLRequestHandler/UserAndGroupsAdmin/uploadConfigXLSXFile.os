package PAWDPERMTEMPLATES::LLRequestHandler::UserAndGroupsAdmin

public Object uploadConfigXLSXFile inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype ={}
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx	= $SSCommon.Utils.getAdminPrgCtx()
		
		object wb = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelWorkbook)
		assoc res = wb.openFile(r.file) 
		if !res.ok
			OS.Delete(wb)
			File.Delete(File.StringToFile(r.file))
			return .err( ctxOut, str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
						res.errMsg ) )
		end
		
		object cell, cell2
		cell = wb.getCellValue( 0/*sheet*/, 1/*row*/, 9/*cell*/ )
		if!( cell.ok && cell.value ) 
			return .err( ctxOut, "Wrong Excel. Can't read user login." )
		end
		string uName, uLogin = str.string( cell.value )
		assoc uData = .getKUAFID( prgCtx, uLogin );
		integer uID
		if( uData.ok )
			uID = uData.data[ 1 ].ID
			uName = uData.data[ 1 ].oName
		else
			return .err( ctxOut, res.errMsg )
		end
		integer i = 1
		assoc item
		list groups, groupsIDs = {-100000000}
		
		cell = wb.getCellValue( 1/*sheet*/, i/*row*/, 4/*cell*/ )
		cell2 = wb.getCellValue( 1/*sheet*/, i/*row*/, 7/*cell*/ )
		
		while ( cell.ok && cell.value )
			if( Str.Lower( cell2.value ) == "approve" )
				assoc gData = .getKUAFID( prgCtx, str.string( cell.value ) )
				if( gData.ok )
					integer gID = gData.data[ 1 ].ID
					if( gID )
						groupsIDs = list.setAdd( groupsIDs, gID )
					end
					string _type = "Does not exist"
					item = assoc{ "GName" : cell.value, "GID": gID, "type" : _type }
				end
			end
			
			groups = list.setAdd( groups, item )
			i += 1
			cell = wb.getCellValue( 1/*sheet*/, i/*row*/, 4/*cell*/ )
			cell2 = wb.getCellValue( 1/*sheet*/, i/*row*/, 7/*cell*/ )
		end
		
		assoc typesData = $PAWDPERMTEMPLATES.Utils.getLicenseTypes( prgCtx, groupsIDs )
		recarray types
		if!( typesData.ok )
			return .err( ctxOut, "Error getting groups types.")
		end
		if( length( typesData.data ) > 0 )
			types = typesData.data
			dynamic g, t
			for g in groups
				for t in types
					if( g.GID == t.ID )
						g.type = t.AccessType
					end
				end
			end
		end
		OS.Delete(wb)
		File.Delete(File.StringToFile(r.file))
		return .ok( ctxOut, assoc{ "uID" : uID, "uLogin" : uLogin, "uName" : uName, "groups" : groups } )
	end
	
	function assoc getKUAFID( object prgCtx, string name)
		
		string query =	"select ID, ISNULL(LastName,'') + ' ' + ISNULL(FirstName,'') + ' (' +ISNULL(Name,'') + ')'  oName, Type from KUAF " + \
						" where upper( Name ) = upper(N'%1')"
		
		query = Str.Format(query, name)
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		return res
	end
end
