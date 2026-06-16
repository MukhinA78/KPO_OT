package KPOBRAVAEXTENSION::AdminRequestHandlers::Settings::get

public Object getUsersByLicenseID inherits KPOBRAVAEXTENSION::AdminRequestHandlers::AdminRequestHandler
	override	List fPrototype =\
		{\
			{ "LicID", StringType, "LicID", false }
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	.PrgSession()
		
		Object lic = $Brava.CBRegistryLicense.GetItem( r.LicID )
		assoc users = lic.ListUsers()
		integer userid
		list managedUsers
		string sqlStr = "select * from [KPO_BravaExt_UseHistory]"
		assoc hRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		
		for userid in Assoc.Keys(users)
			
			dynamic u
			boolean noDeleted = false
			for u in hRes.data 
				if( userid == u.UserID  )
					noDeleted = ( u.NoDeleted ) ? true : false
					break
				end
			end
			managedUsers = list.setAdd( \
				managedUsers, assoc{ \
					"id" : userid, \
					"name" : str.format( "%1 (%2)", \
						$LLIAPI.UsersPkg.UserDisplayNameGet( prgCtx, users.( userid ), TRUE ), users.( userid ).NAME 
					),
					"notDeleted" : noDeleted
				}
			)
		end
		return .ok( ctxOut, managedUsers )
	end
end
