package KPOHR::AdminRequestHandlers::Settings::Save

public object savePersonelRegisterSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	
	override	Boolean	fEnabled = true
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
				
				
		dynamic		data = Web.FromJSON( request.data )
		if ( !isDefined( data ) || !isNotError( data ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( Assoc{"ok":false, "errMsg":"Incorrect data for save."} ) )
		end
		Assoc		retVal
		Dynamic		res
		Object		prgCtx	 = .PrgSession()
		
		retVal.ok = true 
		retVal.errMsg = undefined
		
		res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpohr', 'PersonnelRegister', data )
		
		// Save data to [KPO_HR_PermissionsMapping]
		dynamic rec
		RecArray permRowsRes = RecArray.Create( {"ClassificationId", "DocumentTypeId", "GroupOrRole", "Permission" } )
		for rec in data.PermRows 
			if( rec.Perm_Classif && rec.Perm_DocType && rec.Perm_Group && rec.Perm_Perm )
				RecArray.AddRecord( permRowsRes, { 
					( rec.Perm_Classif ) ? rec.Perm_Classif : -1,
					( rec.Perm_DocType ) ? rec.Perm_DocType : -1,
					( rec.Perm_Group ) ? rec.Perm_Group : '', 
					( rec.Perm_Perm ) ? rec.Perm_Perm :-1
				} )
			end
		end
		string sqlDel = "delete from [KPO_HR_PermissionsMapping]"
		Assoc resRerm = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlDel );
		if( resRerm.ok )
			string	sqlIns = " insert into [KPO_HR_PermissionsMapping] ( [ClassificationId],[DocumentTypeId],[GroupOrRole],[Permission]) "
			sqlIns += " values ( :A1, :A2, :A3, :A4 )"
			resRerm = $SSCOMMON.Utils.execSQLN( prgCtx, this, sqlIns, permRowsRes, true )
		end
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Settings not saved"
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( retVal ) )
	end
end