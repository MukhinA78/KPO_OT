package KPOBRAVAEXTENSION::Utils

public object Utils inherits KPOBRAVAEXTENSION::KPOBRAVAEXTENSIONRoot
	
	function void test_db_fill()
		
		object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		string		sqlStr = "insert into KPO_BravaExt_UseHistory " + \
						"select br.RightID as UserID, 0 NoDeleted, " + \
						"case	when ( max(dc.AuditDate) >= max(dc1.AuditDate) ) then  max(dc.AuditDate) " + \
						"when ( max(dc.AuditDate) < max(dc1.AuditDate) ) then max(dc1.AuditDate) " + \
						"end LastDate " + \
						"from BravaUsers br " + \
						"left join DAuditNewCore dc on dc.PerformerID = br.RightID and dc.AuditStr = 'Login' " + \
						"left join DAuditNewCore dc1 on dc1.PerformerID = br.RightID and dc1.AuditStr = 'View' " + \
						"left join KUAF k on k.ID = br.RightID " + \
						"group by br.RightID, k.Name, k.FirstName, k.LastName "
		assoc	res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		echo(res)
	end
	
	function void test_settings_fill()
		Assoc	dataForSave = Assoc.CreateAssoc()
		Object	prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		dataForSave.menagedLicence = 'REDACT-CAD'
		CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'KPOBRAVAEXTENSION', 'ReasignSettings', dataForSave )
	end
	
	function void Test( dynamic o = this, string funcName="test2" )
		
		o.( funcName )()
	end
	
	function boolean test2()
		
		return true
	end
	
	function dynamic getReasignSettings( object prgCtx )
		
		return CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOBRAVAEXTENSION', 'ReasignSettings' )
	end
	
	function boolean isBravaUser( object prgCtx, integer userID )
		
		string	sqlStr = str.format( "select UserID  from KPO_BravaExt_UseHistory where UserID = %1", userID )
		assoc	res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !res.ok || length( res.data ) <= 0 )
			return false
		end
		
		return true
	end
	
	function dynamic getCountFreeLicences( object prgCtx, dynamic settings = .getReasignSettings( $SSCommon.Utils.getAdminPrgCtx() ) )
		
		string	sqlStr = "select count( * ) [count]  from KPO_BravaExt_UseHistory"
		assoc	res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !res.ok || length( res.data ) <= 0 )
			.err( "Error getting count of uses licences.")
		end
		
		integer count = res.data[1].count
		
		return .ok( settings.Seats - count )
	end
	
	function assoc addNewUserForce(
		object prgCtx = $sscommon.Utils.getAdminPrgCtx(),
		integer newUserID = 2767312 ,
		dynamic settings = .getReasignSettings( $SSCommon.Utils.getAdminPrgCtx() ),
		dynamic checkObjFunc = this,
		string checkFuncName = "test2" )
		
		if( isDefined( checkObjFunc ) && isDefined( checkFuncName ) && isFeature( checkObjFunc, checkFuncName ) )
			
			boolean ch = checkObjFunc.( checkFuncName )()
			if( !ch )
				assoc eres
				if( settings.templateForExternalErrorNotification )
					
					assoc extTemplateData = $Ssemailsupport.Utils.getTemplateByID( prgCtx, settings.templateForDeletedUser )
					if( extTemplateData.ok )
						eres = $KPONOTIFICATIONS.Utils.sendMessage(
							prgCtx, \
							{ settings.emailForExternalNotification }, \	// List	to
							{}, \											// List	cc
							"notifyAgent@kpo.kz", \//from
							extTemplateData.data.emailBodyTemplate, \
							extTemplateData.data.emailSubject )
						if( eres.ok )
							.log( "KPOBRAVAEXTENSION::Utils::addNewUserForce - Message to Ext user successfully sended.")
						else
							.log( "Error: KPOBRAVAEXTENSION::Utils::addNewUserForce - Message to Ext user can't be sended.")
						end
					end
				end
				return .err( "A new license cannot be assigned." )
			end
		end
		string sqlStr
		assoc res
 		
		sqlStr = "select count( * ) [count]  from KPO_BravaExt_UseHistory"
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !res.ok || length( res.data ) <= 0 )
			return .err( "Error getting count of uses licences.")
		end
		
		integer count = res.data[1].count
		
		if( count < settings.Seats )
			return .ok( .addBravaUser( prgCtx, newUserID, settings ) )
		end
		
		sqlStr = "select * from KPO_BravaExt_UseHistory where NoDeleted = 0 order by LastDate asc"
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !res.ok || length( res.data ) <= 0 )
			return .err( "KPOBRAVAEXTENSION::Utils::addNewUserForce - Error getting replacement user.")
		end
		
		integer oldUserID = res.data[1].UserID
		
		return .ok( .reasignUsers( prgCtx, oldUserID, newUserID, settings ) )
	end
	
	function assoc reasignUsers( object prgCtx, integer oldUserID, integer newUserID, dynamic settings = undefined )
		
		if ( isUndefined( settings ) )
			settings = .getReasignSettings( prgCtx )
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		boolean res = .deleteBravaUser( prgCtx, oldUserID, settings.menagedLicence )
		
		if( res )
			res = .addBravaUser( prgCtx, newUserID, settings.menagedLicence )
		else
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( "KPOBRAVAEXTENSION::Utils::reasignUsers - License reassignment error. (Can't delete user.)" )
		end
		
		if( res && settings.notificationEnamled )
			
			Dynamic oldUser = UAPI.GetUserByID( prgCtx.uSession().fSession , oldUserID )
			Dynamic newUser = UAPI.GetUserByID( prgCtx.uSession().fSession , newUserID )
			if( Length( oldUser ) > 0 && Length( newUser ) > 0 )
				assoc eres
				if( settings.templateForDeletedUser )
					
					assoc oldUserETemplateData = $Ssemailsupport.Utils.getTemplateByID( prgCtx, settings.templateForDeletedUser )
					if( oldUserETemplateData.ok )
						eres = $KPONOTIFICATIONS.Utils.sendMessage(
							prgCtx, \
							{ oldUser[ 1 ].MailAddress }, \				// List	to
							{ newUser[ 1 ].MailAddress }, \				// List	cc
							"notifyAgent@kpo.kz", \//from
							oldUserETemplateData.data.emailBodyTemplate, \
							oldUserETemplateData.data.emailSubject )
						if( eres.ok )
							.log( "KPOBRAVAEXTENSION::Utils::reasignUsers - Message to Old user successfully sended.")
						else
							.log( "Error: KPOBRAVAEXTENSION::Utils::reasignUsers - Message to Old user can't be sended.")
						end
					end
				end
				if( settings.templateForAddedUse )
					
					assoc newUserETemplateData = $Ssemailsupport.Utils.getTemplateByID( prgCtx, settings.templateForAddedUser )
					if( newUserETemplateData.ok )
						eres = $KPONOTIFICATIONS.Utils.sendMessage(
							prgCtx, \
							{ newUser[ 1 ].MailAddress }, \				// List	to
							{ oldUser[ 1 ].MailAddress }, \				// List	cc
							"notifyAgent@kpo.kz", \//from
							newUserETemplateData.data.emailBodyTemplate, \
							newUserETemplateData.data.emailSubject )
						if( eres.ok )
							.log( "KPOBRAVAEXTENSION::Utils::reasignUsers - Message to New user successfully sended.")
						else
							.log( "Error: KPOBRAVAEXTENSION::Utils::reasignUsers - Message to New user can't be sended.")
						end
					end
				end
			end
		end
		
		if( res )
			CAPI.EndTransaction( con, CAPI.COMMIT )
			.log( "KPOBRAVAEXTENSION::Utils::reasignUsers - Reasign licenses successfully completed.")
			return assoc{"ok":true}
		else
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( "KPOBRAVAEXTENSION::Utils::reasignUsers - License reassignment error." )
		end
	end
	
	function void updateBravaUsesInfo( object prgCtx, integer userID )
		
		string sqlStr = str.format( "update [KPO_BravaExt_UseHistory] set LastDate=:A1 where UserID=%1", userID )
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true, { Date.Now()} )
	end
	
	function boolean addBravaUser( object prgCtx, integer userID, string licType = undefined )
		
		if( !userID )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::addExtInfoFoBravaUser - %1.", "User is undefined" ) )
			return false
		end
		
		dynamic settings
		if( isUndefined( licType ) )
			settings = $KPOBRAVAEXTENSION.Utils.getReasignSettings( prgCtx )
			licType = settings.menagedLicence
		end
		
		Object lic = $Brava.CBRegistryLicense.GetItem( licType )
		boolean success = lic.addUser( userID )
		if( !success )
			return success
		end
		
		string sqlStr = str.format( "merge [KPO_BravaExt_UseHistory] as target " + \
			"using (select %1 as UserID) as source " + \
			"on (target.UserID = source.UserID) " + \
			"when matched then update set NoDeleted = %2 " + \
			"when not matched then " + \
			"insert ( UserID, NoDeleted ) values( %1, %2);", userID, 0 )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::addBravaUser - %1.", res.errMsg ) )
		end
		
		return success
	end
	
	function boolean addExtInfoFoBravaUser( object prgCtx, integer userID, string licType = undefined )
		
		if( !userID )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::addExtInfoFoBravaUser - %1.", "User is undefined" ) )
			return false
		end
		
		string sqlStr = str.format( "merge [KPO_BravaExt_UseHistory] as target " + \
			"using (select %1 as UserID) as source " + \
			"on (target.UserID = source.UserID) " + \
			"when matched then update set NoDeleted = %2 " + \
			"when not matched then " + \
			"insert ( UserID, NoDeleted ) values( %1, %2);", userID, 0 )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::addExtInfoFoBravaUser - %1.", res.errMsg ) )
		end
		
		return true
	end
	
	function boolean deleteBravaUser( object prgCtx, integer userID, string licType = undefined )
		
		if( !userID )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::deleteBravaUser - %1.", "User is undefined" ) )
			return false
		end
		
		string sqlStr = str.format( "select * from [KPO_BravaExt_UseHistory] where UserID=%1", userID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok || length( res.data ) <= 0 )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::deleteBravaUser - %1.", "User is undefined" ) )
			return false
		end
		if( res.data[ 1 ].NoDeleted )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::deleteBravaUser - %1.", "Operation blocked." ) )
			return false
		end
		
		dynamic settings
		if!( isUndefined( licType ) )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::deleteBravaUser - %1.", "Licence type is undefined." ) )
			return false
		end
		
		settings = $KPOBRAVAEXTENSION.Utils.getReasignSettings( prgCtx )
		licType = settings.menagedLicence
		
		Object lic = $Brava.CBRegistryLicense.GetItem( licType )
		boolean success = lic.removeUser( userID )
		
		if( !success )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::deleteBravaUser - %1.", "Can't remove user." ) )
			return success
		end
		
		sqlStr = str.format( "delete from [KPO_BravaExt_UseHistory] where UserID=%1", userID )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::deleteBravaUser - %1.", res.errMsg ) )
		end
		return success
	end
	
	function boolean clearBravaUser( object prgCtx, integer userID, string licType = undefined )
		
		if( !userID )
			return false
		end
		
		string sqlStr = str.format( "delete from [KPO_BravaExt_UseHistory] where UserID=%1", userID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			.log( str.format( "KPOBRAVAEXTENSION::Utils::clearBravaUser - %1.", res.errMsg ) )
		end
		return true
	end
end
