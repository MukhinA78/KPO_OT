package PAWDPERMTEMPLATES::LLRequestHandler::Requests

public object DeleteUserPermsForParent inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	List	fPrototype = { { 'parentID', IntegerType, 'parentID', FALSE }, { 'subtype', IntegerType, 'subtype', FALSE } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $SSCOMMON.Utils.getAdminPrgCtx()	
		
		string		sqlStr = 	" " +
								" with allPermissions as ( " +
								" /*Получаем все полномочия*/ " +
								" SELECT " +
									" [OwnerID] " +
									" ,[ParentID] " +
									" ,[DataID] " +
								" FROM [DTreeACL] " +
								" group by [OwnerID] " +
									" ,[ParentID] " +
									" ,[DataID] " +
								" ), " +
								" allUsersPerms as ( " +
								" /*Получаем все 'назначенные' полномочия типа пользователь */ " +
								" SELECT " +
									" acl.[OwnerID] " +
									" ,acl.[ParentID] " +
									" ,acl.[DataID] " +
									" ,acl.[RightID] " +
									" ,ku.Type " +
									" ,ku.Name " +
								" FROM [DTreeACL] acl " +
								" left join KUAF ku on ku.ID = acl.RightID " +
								" where ku.Type = 0 and acl.ACLType = 0 " +
								" ) " +
								" select * from allUsersPerms au " + 
								" where au.DataID in ( " +
								" select	allPerm.DataID " +
								" from allPermissions allPerm " +
								" left join DTree dt on dt.DataID = allPerm.DataID " +
								" left join DTree dtp on dtp.DataID = allPerm.ParentID " +
								" where	dt.SubType = %2 " +
										" /*Все объекты из конкретной папкм*/ " +
										" and dt.DataID in ( select a.DataID from DTreeAncestors a where a.AncestorID = %1 ) " +
										" /*Только полномочии пользователей*/ " +
										" and dt.DataID in ( select u.DataID from allUsersPerms u ) " +
								" )"
		sqlStr = str.format(sqlStr, r.parentID, r.subtype )
		Assoc ret, res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok ) 
			if( Length( res.data ) > 0 )
				integer i
				ret = Assoc{ "ok":true, 'Data':Assoc.CreateAssoc() }
				for( i=1; i<=Length( res.data ); i+=1 )
					DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data[i].DataID )
					if( isNotError( node ) )
						Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
						Assoc resDel = llnode.NodeRightDelete( node, res.data[i].RightID )
						if( resDel.ok )
							ret.data.(res.data[i].DataID ) = Assoc{"deleted":resDel.ok} 
						else
							ret.data.(res.data[i].DataID ) = Assoc{"deleted":resDel.ok, "errMsg": resDel.errMsg}
						end
					end
				end
			else
				ret = Assoc{"ok":true, "data":undefined}
			end 
		else
			ret = res
		end 
		string resultStr = $SSCOMMON.Utils.toJSON( ret )
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr ) 
	end
end
