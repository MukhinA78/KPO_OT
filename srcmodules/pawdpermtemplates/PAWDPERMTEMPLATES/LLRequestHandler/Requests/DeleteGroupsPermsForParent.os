package PAWDPERMTEMPLATES::LLRequestHandler::Requests

public object DeleteGroupsPermsForParent inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	List	fPrototype = { { 'parentID', IntegerType, 'parentID', FALSE }, { 'subtype', IntegerType, 'subtype', FALSE } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $SSCOMMON.Utils.getAdminPrgCtx()	
		$KPOCORRESPONDENCE.Utils.AgentLog("START",	"C:\OPENTEXT\logs\restoreperms.txt")
		string		sqlNeedBWSStr = 	" " +
								" with allRepeatPermissions as ( " +
								" /*Получаем все объекты у которых количество груповых полномочий больше указанного ( 5 )*/ " +
								" SELECT " +
									" acl.[OwnerID] " +
									" ,acl.[ParentID] " +
									" ,acl.[DataID] " +
									" ,acl.[ACLType] " +
									" ,ku.[Type] " +
									" ,count(*) num " +
								" FROM [DTreeACL] acl " +
								" left join KUAF ku on ku.ID=acl.RightID " +
								" where acl.[ACLType] = 0 and ku.Type = 1 " +
								" group by acl.[OwnerID] " +
									" ,acl.[ParentID] " +
									" ,acl.[DataID] " +
									" ,acl.[ACLType] " +
									" ,ku.[Type] " +
								" HAVING " +
    								" COUNT(*) > 5 " +
								" ) " +
								" select dt.DataID, dt.ParentID  from allRepeatPermissions " +
								" left join DTree dt on dt.DataID = allRepeatPermissions.DataID " +
								" where	dt.SubType = %2 " +
										" and dt.OwnerID = -2000 " + 
										" and dt.DataID in ( select a.DataID from DTreeAncestors a where a.AncestorID = %1 )"
								
		string		sqlDeletePermStr = 	" " +
								" with allRepeatPermissions as ( " +
								" /*Получаем все объекты у которых количество груповых полномочий больше указанного ( 5 )*/ " +
								" SELECT " +
									" acl.[OwnerID] " +
									" ,acl.[ParentID] " +
									" ,acl.[DataID] " +
									" ,acl.[ACLType] " +
									" ,ku.[Type] " +
									" ,count(*) num " +
								" FROM [DTreeACL] acl " +
								" left join KUAF ku on ku.ID=acl.RightID " +
								" where acl.[ACLType] = 0 and ku.Type = 1 " +
								" group by acl.[OwnerID] " +
									" ,acl.[ParentID] " +
									" ,acl.[DataID] " +
									" ,acl.[ACLType] " +
									" ,ku.[Type] " +
								" HAVING " +
    								" COUNT(*) > 5 " +
								" ) " +
								" select * from DTreeACL a " +
								" where ACLType=0 and DataID in ( " +
								" select DataID from DTreeAncestors a where a.AncestorID in ( " +
									" select dt.DataID from allRepeatPermissions " +
									" left join DTree dt on dt.DataID = allRepeatPermissions.DataID " +
									" where	dt.SubType = %2 " +
											" and dt.DataID in ( select a.DataID from DTreeAncestors a where a.AncestorID = %1 ) " +
								" ) " +
								" union all " + 
									" select dt.DataID from allRepeatPermissions " +
									" left join DTree dt on dt.DataID = allRepeatPermissions.DataID " +
									" where	dt.SubType = %2 " +
											" and dt.DataID in ( select a.DataID from DTreeAncestors a where a.AncestorID = %1 )" +
								") "
		sqlNeedBWSStr = str.format( sqlNeedBWSStr, r.parentID, r.subtype )
		sqlDeletePermStr = str.format( sqlDeletePermStr, r.parentID, r.subtype )
		Assoc ret,	res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlDeletePermStr ),
					resNeed = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlNeedBWSStr )
		$KPOCORRESPONDENCE.Utils.AgentLog("BWS data: " + str.valueToString( resNeed.data ),	"C:\OPENTEXT\logs\restoreperms.txt")
		if( res.ok ) 
			integer i
			if( Length( res.data ) > 0 )				
				ret = Assoc{ "ok":true, 'Data':Assoc.CreateAssoc() }
				for( i=1; i<=Length( res.data ); i+=1 )
					DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data[i].DataID )
					if( isNotError( node ) )
						Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
						Assoc resDel = llnode.NodeRightDelete( node, res.data[i].RightID )
						$KPOCORRESPONDENCE.Utils.AgentLog("clear: " + str.string( node.pID ) + ",  " + str.string( res.data[i].RightID ),	"C:\OPENTEXT\logs\restoreperms.txt")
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
			
			if( Length( resNeed.data ) > 0 ) 
				//Assoc res1
				for( i=1; i<=Length( resNeed.data ); i+=1 ) 
					
					string sqlDTreeAncestors = "select a.DataID from DTreeAncestors a where a.AncestorID = %1"
					sqlDTreeAncestors = str.format( sqlDTreeAncestors, resNeed.data[i].DataID )
					Assoc	resAncestors = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlDTreeAncestors )
					if( Length( resAncestors.data ) > 0 )
						integer j
						for( j=1; j<=Length( resAncestors.data ); j+=1 ) 
							$PMEDOCATTACHMENTS.Utils.CopyPermissions( prgCtx, resAncestors.data[j].DataID, resNeed.data[i].ParentID )
							$KPOCORRESPONDENCE.Utils.AgentLog("copy : " + str.string( resAncestors.data[j].DataID ),	"C:\OPENTEXT\logs\restoreperms.txt")
						end
					end
				end
			end
		else
			ret = res
		end 
		$KPOCORRESPONDENCE.Utils.AgentLog("END",	"C:\OPENTEXT\logs\restoreperms.txt")
		string resultStr = $SSCOMMON.Utils.toJSON( ret ) 
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr ) 
	end
end
