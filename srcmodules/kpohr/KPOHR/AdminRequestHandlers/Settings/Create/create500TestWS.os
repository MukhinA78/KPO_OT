package KPOHR::AdminRequestHandlers::Settings::Create

public object create500TestWS inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		
		assoc settings = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx )
		string sqlStr = "select top 10 Name, DataID from DTree " +
						"where " +
							"ParentID = %1 " +
							"and SubType=31066 " +
							"and Name like '%%(%%[0-9]%%)'"
		sqlStr = str.format( sqlStr, settings.data.srcFolder_ID )
		assoc sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !sqlRes.ok )
			return sqlRes
		end
		integer i
		for( i = 1; i <= Length( sqlRes.data ); i+=1 )
			dynamic item = sqlRes.data[ i ]
			
			list nameParts = str.Elements( item.Name, ' ' )
			
			string firstName, lastName, patronymic, employeeNumber, newWSName
			integer lenFourPart
			
			if( length( nameParts ) == 4 )
				firstName = nameParts[2]
				lastName = nameParts[1]
				patronymic = nameParts[3]
				lenFourPart = length( nameParts[4])
				employeeNumber = nameParts[4][2 : lenFourPart - 1 ]
				newWSName = lastName + " " + firstName + " " + Patronymic + " ("  + str.string( employeeNumber ) + ") - created on CS side for test"
			elseif( length( nameParts ) == 3 )
				firstName = nameParts[2]
				lastName = nameParts[1]
				patronymic = ''
				lenFourPart = length( nameParts[3])
				employeeNumber = nameParts[3][2 : lenFourPart - 1 ]
				newWSName = lastName + " " + firstName + " " + Patronymic + " ("  + str.string( employeeNumber ) + ") - created on CS side for test"
			else
				continue
			end
			
			assoc values = Assoc{	"firstName":firstName,
									"lastName":lastName,
									"patronymic":patronymic,
									"employeeNumber":str.stringToInteger( employeeNumber )
								}
			
			prgCtx.fDbConnect.StartTrans() 
			assoc res = $KPOHR.Utils.CreateEmployeeWS(	prgCtx, 
								Str.StringToInteger( settings.data.dstTemplateWS_ID ),
								Str.StringToInteger( settings.data.dstFolder_ID ),
								newWSName,
								//item.Name,
								values, 
								//assoc{},
								settings )
			prgCtx.fDBConnect.EndTrans( res.ok )
			
			if res.ok
				Integer wsID = res.nodeId
				res = $KPOHR.MigrateUtils.mergeAttrs( prgCtx, wsID, item.DataID, settings )
				if res.ok
					res = $KPOHR.MigrateUtils.copyContent( prgCtx, wsID, item.DataID, settings )
				end
			end
		end
		assoc	ret = assoc{ "ok" : true }
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
