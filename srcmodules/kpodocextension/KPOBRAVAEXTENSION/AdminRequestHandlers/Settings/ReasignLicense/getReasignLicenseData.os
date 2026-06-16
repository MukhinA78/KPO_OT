package KPOBRAVAEXTENSION::AdminRequestHandlers::Settings::ReasignLicense

public object getReasignLicenseData inherits KPOBRAVAEXTENSION::AdminRequestHandlers::AdminRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		
		Object		prgCtx		=	.PrgSession()
		assoc res=assoc{"ok":true, "data" : assoc{ "licenses" : undefined } }
		dynamic o
		RecArray licenses = RecArray.Create( {"FriendlyName", "Name", "Seats"} )
		for o in $Brava.CBRegistryLicense.GetItems()
			RecArray.AddRecord( licenses, { str.format("%1 (seats: %2)", o.fFriendlyName, o.GetSeats() ), o.fName, o.getSeats() } )
		end
		
		
		dynamic settings = $KPOBRAVAEXTENSION.Utils.getReasignSettings( prgCtx )
		
		res.data = ( settings ) ? settings : assoc{}
		res.data.licenses = licenses
		
		Object lic = $Brava.CBRegistryLicense.GetItem( res.data.menagedLicence )
		assoc users = lic.ListUsers()
		integer userid
		list managedUsers
		string sqlStr = "select * from [KPO_BravaExt_UseHistory]"
		assoc hRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		res.data.managedUsers = {}
		if( hRes.ok && length( hRes.data ) > 0 )
			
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
			res.data.managedUsers = managedUsers
		end
		return .ok( ctxOut, res )
	end
end
