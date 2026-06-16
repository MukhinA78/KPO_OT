package KPOCORRESPONDENCE::AdminRequestHandlers

public object AFESetupUpdate inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE AdminRequestHandler'#

	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Assoc		retVal
		Dynamic		res
		Assoc		settings
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()	
		
		retVal.ok = true
		retVal.errMsg = undefined
		
		.fPrgCtx = prgCtx
		//settings.testNodeID		= Str.StringToInteger(request.testNodeID)
		settings.categoryID		= Str.StringToInteger(request.categoryID)
		settings.attrID			= Str.StringToInteger(request.attrID)
		
		Integer i
		settings.Perms = Assoc.CreateAssoc()
		for ( i = 1; i < 100; i += 1)
			//check exist status
			If !IsFeature (request, 'status_' + Str.String(i)) && IsDefined(request.('status_' + Str.String(i)))
				break
			end
			Assoc theStatus = Assoc.CreateAssoc()
			Integer j
			for ( j = 1; j < 100; j += 1)
				//check exist group
				If !IsFeature (request, 'group_' + Str.String(i) + '_' + Str.String(j) + '_ID') \
								&& IsDefined(request.('group_' + Str.String(i) + '_' + Str.String(j) + '_ID'))
					break
				end
				//check exist permission
				If !IsFeature (request, 'perm_' + Str.String(i) + '_' + Str.String(j)) \
								&& IsDefined(request.('perm_' + Str.String(i) + '_' + Str.String(j)))
					break
				end
				theStatus.(Str.StringToInteger(request.('group_' + Str.String(i) + '_' + Str.String(j) + '_ID'))) = \
							Str.StringToInteger(request.('perm_' + Str.String(i) + '_' + Str.String(j)))
			end
			settings.Perms.(request.('status_' + Str.String(i))) = theStatus
			
		end
				
		res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'AFESettings', settings )
		
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Settings not saved"
		end
			
		.fLocation = request.nextURL
			
		return Undefined
	end
end