package DIGITALCATALOG::LLRequestHandler::Save

public Object saveDisciplinesData inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	List fPrototype =\
		{\
			{ "ddmid", IntegerType, "nodeID", false }, \
			{ "disciplinesData", StringType, "disciplinesData", false } \
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		assoc	res
		Object	prgCtx = .PrgSession()
		
		dynamic d, u, data = Web.FromJSON( r.disciplinesData )
		integer ddmid = r.ddmid, disciplineID, userID
		string  userName, userLogin, MailAddress
		
		string sqlStr, sqlStrTmpl = "merge [KPO_EDPM_DisciplinesForProjects] as target " + \
						"USING ( select %1 as projectID, %2 as disciplineID, %3 as userID ) as source " + \
						" ON (target.projectID = source.projectID and target.disciplineID = source.disciplineID and target.userID = source.userID ) " + \
						" WHEN MATCHED THEN UPDATE SET target.[userName]=N'%4' " + \
						"						,target.[userLogin]=N'%5'"+ \
						"						,target.[MailAddress]=N'%6' " + \
						" WHEN NOT MATCHED THEN INSERT " + \
						" ( [projectID], [disciplineID], [userID], [userName], [userLogin], [MailAddress] ) " + \
						" VALUES ( %1, %2, %3, N'%4', N'%5', N'%6' );" 
		
		for d in data
			
			disciplineID = d.id
			for u in d.users
				
				userID = u.data.values[ 1 ]
				if( !userID ) 
					continue
				end
				dynamic udata = UAPI.GetUserByID(prgCtx.Usession().fSession, userID )
				userLogin = udata[ 1 ].Name
				userName = udata[ 1 ].LastName + "_" + udata[ 1 ].FirstName
				MailAddress = udata[ 1 ].MailAddress
				sqlStr = sqlStrTmpl
				sqlStr = str.format( sqlStr, ddmid, disciplineID, userID, userName, userLogin, MailAddress )
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
				if !res.ok
					return .err( ctxOut, str.format( "RH::saveDisciplinesData[  ] Error: ( %1 )",res.errMsg ) )
				end
			end
		end
		
		return .ok( ctxOut )
	end
end
