package KPOJOC::Utils
public object Utils inherits KPOJOC::KpojocRoot
	
	function Assoc RemoveProxyAssign( Object prgCtx )
		Object uapiCtx = prgCtx.fUSession 
		string sqlStm = "select * from KPO_JOC_Users_Proxy"
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
		if( res.ok && length( res.data ) > 0 )
			integer i, wfMap
			for( i = 1; i <= length( res.data ); i += 1)
				wfMap = res.data[ i ].WFMapID
				dynamic dueDate = ( res.data[ i ].before ) ? Date.StringToDate( res.data[ i ].before, '%Y-%m-%d') : undefined
				integer userID = res.data[ i ].userID 
				if( dueDate < Date.Now() && userID )
					dynamic proxys = UAPI.ListUserProxysByID( uapiCtx.fSession, userID )
					
					if( isNotError( proxys ) )
						
						UAPI.DeleteUserProxyByID( prgCtx.uSession().fSession, userID, UAPI.PROXY_WAPI)
						sqlStm = "update KPO_JOC_Users_Proxy set [before] = null, ProxyUserID = null where [userID] = %1 and [WFMapID]=%2"
						sqlStm = str.format( sqlStm, userID, wfMap )
						res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
					end 
				end
			end
		end
		return Assoc{'ok':true, 'errMsg':''}
	end
	
	function Assoc GenerateElinkHTML(String templateName, Record event, Dynamic obj, Assoc data)
		Assoc retVal = Assoc{ "ok":true, "errMsg": "", "html":"<p style='color:red;'>Test GenerateElinkHTML</p>" }
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		String query = 	"SELECT Message FROM SSEmailTemplates WHERE Name = :A1"
		
		Dynamic dbResults = $SSCommon.Utils.execSQL(prgCtx, this, query, FALSE, {templateName})
		
		
		if !dbResults.ok
			retVal.ok = false	
			retVal.errMsg = "Can't get mail template by reason: " + dbResults.errMsg
			retVal.html = ''
			return retVal
		end
		if Length(dbResults.data) == 0
			retVal.ok = true	
			retVal.errMsg = ''
			retVal.html = ''
			return retVal
		end
		
		String message = dbResults.data[1].Message
		
		Assoc replacementTags = Assoc{}
		
		message = $SSEMAILSUPPORT.ReplaceTags(message, replacementTags)
		
		retVal.html = message
		
		return retVal
	end
	
	function assoc _Test_EmailDelivery()
	
		Object adminPrgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		String message = "<span style='color:red;'>Test email deliveryyyy</span>"
		
		Dynamic res = $SSEMAILSUPPORT.SendSMTPMail(adminPrgCtx.fDbConnect.fConnection, \
										{'vmikewest@gmail.com'}, \
										{'voropaev mikhail'}, \
										'ecmsupport@kpo.kz', \
										undefined, \
										"Test email delivery", \
										message, \
										UNDEFINED, \
										'text/html')
		return res
	end
	
	function void _Test_decode64()
	
		String sss = '7c+jIM/Cz9LVxM/Xwc7JxS50eHQ='
		String decodedName = Str.FromBase64(sss)
		
		echo(decodedName)
	
	end
	
	function assoc getProxySettings( object prgCtx )
		assoc ret = assoc{"ok":true}
		integer i, j
		Object uapiCtx = prgCtx.fUSession
		integer currentUserID	= uapiCtx.fUserID
		RecArray	userGroups	= UAPI.RightsListByID( uapiCtx.fSession, currentUserID )
		list availableGroups, availableGroupsSettings
		assoc commonSettings	=	$KPOJOC.ResolutionsUtils.getCommonSettings( prgCtx )
		list proxyGroups = commonSettings.proxyGroups
		if( !isFeature( commonSettings, 'proxyGroups' ) || length( proxyGroups ) <= 0 )
			return assoc{"ok":false, "errMsg":"Available proxy groups is not configured."}
		end
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		dynamic ug, pg
		boolean acceptOk = false
		if( !isAdmin )
			for( i = 1; i <= length( proxyGroups ); i += 1 )
				pg = ( Type( proxyGroups[i].groupID ) == StringTYpe ) ? str.StringToInteger( proxyGroups[i].groupID ) : proxyGroups[i].groupID
				for( j = 1; j <= length( userGroups ); j += 1 )
					ug = userGroups[ j ].ID
					if( ug && pg && ug == pg)
						acceptOk = true
						availableGroups = list.setAdd( availableGroups, ug )
						availableGroupsSettings = list.setAdd( availableGroupsSettings, Assoc{"id":ug, "name":userGroups[ j ].Name} )
					end
				end
			end
			if( !acceptOk )
				return assoc{"ok" : false, "errMsg" : "Sorry. You don't have permission for use this page. Please call to ECM adminstrators."}
			end
		else
			for( i = 1; i <= length( proxyGroups ); i += 1 )
				pg = ( Type( proxyGroups[i].groupID ) ==StringTYpe ) ? str.StringToInteger( proxyGroups[i].groupID ) : proxyGroups[i].groupID
				availableGroups = list.setAdd( availableGroups, pg )
				availableGroupsSettings = list.setAdd( availableGroupsSettings, Assoc{"id":pg, "name":proxyGroups[i].groupName} )
			end
		end
		string sqlStm = "select * from KPO_JOC_Users_Proxy where GroupID in ( %1 )"
		sqlStm = str.format( sqlStm, str.join( availableGroups, ',' ) )
		ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm, true )
		if( !ret.ok )
			return ret
		end	
		record r
		
		recarray data = recarray.create( {"userID", "byDefault", "userName", "WFMapID", "proxyID","proxyName","GroupID","GroupName","before"} )
		for( i = 1; i <= length( ret.data ); i += 1 )
			r = ret.data[ i ]
			dynamic proxys = UAPI.ListUserProxysByID( uapiCtx.fSession, r.userID )
			integer proxyID = r.ProxyUserID
			integer wfMap = r.WFMapID
			string proxyUName
			RecArray prU
			if( proxyID )
				prU = UAPI.getByID( prgCtx.uSession().fSession, proxyID )
				proxyUName = prU[1].LastName + ", " + prU[1].FirstName + " (" + prU[1].Name + ")"
			end
			
			if( isNotError( proxys ) && Length( proxys ) > 0 )
				proxyID = proxys[1].ProxyID 
				prU = UAPI.getByID( prgCtx.uSession().fSession, proxyID )
				proxyUName = prU[1].LastName + ", " + prU[1].FirstName + " (" + prU[1].Name + ")" 
				RecArray.AddRecord( data, { r.userID, 1, r.userName, wfMap, proxyID, proxyUName, r.GroupID, r.GroupName, r.before} )
			else
				RecArray.AddRecord( data, { r.userID, 0, r.userName, wfMap, proxyID, proxyUName, r.GroupID, r.GroupName, r.before} )
			end
		end
		
		return assoc{ "ok" : true, "data" : data, "availableGroups": availableGroupsSettings }
	end
	
	function assoc getProxySettingsTest( object prgCtx = $SSCommon.Utils.getAdminPrgCtx() )
		assoc ret = assoc{"ok":true}
		integer i, j
		Object uapiCtx = prgCtx.fUSession
		integer currentUserID	= 5986954
		RecArray	userGroups	= UAPI.RightsListByID( uapiCtx.fSession, currentUserID )
		list availableGroups, availableGroupsSettings
		assoc commonSettings	=	$KPOJOC.ResolutionsUtils.getCommonSettings( prgCtx )
		list proxyGroups = commonSettings.proxyGroups
		if( !isFeature( commonSettings, 'proxyGroups' ) || length( proxyGroups ) <= 0 )
			return assoc{"ok":false, "errMsg":"Available proxy groups is not configured."}
		end
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		dynamic ug, pg
		boolean acceptOk = false
		if( isAdmin )
			for( i = 1; i <= length( proxyGroups ); i += 1 )
				pg = ( Type( proxyGroups[i].groupID ) ==StringTYpe ) ? str.StringToInteger( proxyGroups[i].groupID ) : proxyGroups[i].groupID
				for( j = 1; j <= length( userGroups ); j += 1 )
					ug = userGroups[ j ].ID
					if( ug && pg && ug == pg)
						acceptOk = true
						availableGroups = list.setAdd( availableGroups, ug )
						availableGroupsSettings = list.setAdd( availableGroupsSettings, Assoc{"id":ug, "name":userGroups[ j ].Name} )
					end
				end
			end
			if( !acceptOk )
				return assoc{"ok" : false, "errMsg" : "Sorry. You don't have permission for use this page. Please call to ECM adminstrators."}
			end
		else
			for( i = 1; i <= length( proxyGroups ); i += 1 )
				pg = ( Type( proxyGroups[i].groupID ) ==StringTYpe ) ? str.StringToInteger( proxyGroups[i].groupID ) : proxyGroups[i].groupID
				availableGroups = list.setAdd( availableGroups, pg )
				availableGroupsSettings = list.setAdd( availableGroupsSettings, Assoc{"id":pg, "name":proxyGroups[i].groupName} )
			end
		end
		string sqlStm = "select * from KPO_JOC_Users_Proxy where GroupID in ( %1 )"
		sqlStm = str.format( sqlStm, str.join( availableGroups, ',' ) )
		ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm, true )
		if( !ret.ok )
			return ret
		end	
		record r
		
		recarray data = recarray.create( {"userID","userName","proxyID","proxyName","GroupID","GroupName","before"} )
		for( i = 1; i <= length( ret.data ); i += 1 )
			r = ret.data[ i ]
			dynamic proxys = UAPI.ListUserProxysByID( uapiCtx.fSession, r.userID )
			integer proxyID
			string  proxyUName
			if( isNotError( proxys ) && Length( proxys ) > 0 )
				proxyID = proxys[1].ProxyID 
				RecArray prU = UAPI.getByID( prgCtx.uSession().fSession, proxyID )
				proxyUName = prU[1].LastName + ", " + prU[1].FirstName + " (" + prU[1].Name + ")" 
				RecArray.AddRecord( data, { r.userID, r.userName, proxyID, proxyUName, r.GroupID, r.GroupName, r.before} )
			else
				RecArray.AddRecord( data, { r.userID, r.userName, undefined, "", r.GroupID, r.GroupName, r.before} )
			end
		end
		
		return assoc{ "ok" : true, "data" : data, "availableGroups": availableGroupsSettings }
	end
	
	function boolean isExistEmployeeCategory( object prgCtx, assoc fData, integer employeeCatID )
		list tmpCat
		boolean catExists = false
		for tmpCat in assoc.Keys(fData)
			if employeeCatID in tmpCat
				catExists = true
				break
			end
		end
		return catExists
	end
	
	function String HTMLtoPlainText(String comment, boolean withBRlinebreaks = false)
		
		String		tmpresult
		
		// Remove \n and tab since html ignores them.
		tmpresult = Pattern.Change( comment, '[@n@t]', '' )
		comment = IsDefined( tmpresult ) ? tmpresult : comment
		
		// Remove <html> tag.
		tmpresult = Pattern.Change( comment, '@</*html[!@>]*@>', '', true )
		comment = IsDefined( tmpresult ) ? tmpresult : comment
	
		// Remove <head> element.
		tmpresult = Pattern.Change( comment, '@<head[!@>]*@>?*@</head@>', '', true )
		comment = IsDefined( tmpresult ) ? tmpresult : comment
	
		// Remove <body> tag.
		tmpresult = Pattern.Change( comment, '@</*body[!@>]*@>', '', true )
		comment = IsDefined( tmpresult ) ? tmpresult : comment
		
		// Oscript escape "'". Convert "\'" back to "'"
		tmpresult = Pattern.Change( comment, "\'", "'" )
		comment = IsDefined( tmpresult ) ? tmpresult : comment
		
		// remove all html tags	
		tmpresult = Pattern.Change( comment, '@<[!@>]+@>', '' )
		comment = IsDefined( tmpresult ) ? tmpresult : comment
		
		tmpresult = Pattern.Change( comment, '&nbsp;', ' ' )
		comment = IsDefined( tmpresult ) ? tmpresult : comment
		
		comment  = Str.Compress(comment)
		comment = Str.Trim(comment)
		
		// remove all \\r duplicates characters
		List elements = Str.Elements(comment, Str.CR)
		String theElement
		List newElements = {}
		for theElement in elements
			if !(length(Str.Trim(theElement)) == 0)
				newElements = {@newElements, theElement}
			end	
		end
		comment = Str.Join(newElements, Str.CR)
		
		if withBRlinebreaks
			comment = Str.ReplaceAll(comment, Str.CR, '<br>')
		end
		
		return comment
	end
end
