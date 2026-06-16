package PAWDATTRIBUTES::LLRequestHandlers

public object updateRightsMailContract inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	List	fPrototype = { 
		{ 'objID', IntegerType, 'objID', FALSE }
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession(), adminPrgCtx = $sscommon.Utils.GetAdminPrgCtx();
		Boolean		go = false, goIter = false;
		Assoc		resUpdate, ret = Assoc{ "ok":true, "errMsg":"" }, retIter = Assoc{ "ok":true, "errMsg":"" }
		Dynamic		user, obj, node, llnode, webnode, userData
		Dynamic 	destanationUsers	= Str.StringToValue( r.destanationUsers )
		Dynamic 	destanationObjects	= Str.StringToValue( r.destanationObjects )
		
		if( destanationUsers && Type( destanationUsers ) == ListType )
			if( destanationObjects && Type( destanationObjects ) == ListType )
				go = true;
			else
				ret = Assoc{ "ok":false, "errMsg":"Incorrect parameter destanationObjects" }
				$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData(
					prgCtx,
					"Error",
					"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
					"ObjID=" + Str.String( r.objID ) + ". " + \
					"Request( updateRightsMailContract ):Incorrect parameter destanationObjects" )
			end
		else
			ret = Assoc{ "ok":false, "errMsg":"Incorrect parameter destanationUsers" }
			$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData(
				prgCtx, 
				"Error", 
				"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
				"ObjID=" + Str.String( r.objID ) + ". " + \
				"Request( updateRightsMailContract ):Incorrect parameter destanationUsers" )
		end
		if( go )
			for obj in destanationObjects
				goIter = false;
				node = DAPI.GetNodeByID( adminPrgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( obj ) )
				if( node && IsNotError( node ) )
					webnode = $WebNode.WebNodes.GetItem( node.pSubType );
					if( IsNotError( webnode ) )
						llnode = WebNode.LLNode();
						if( IsNotError( llnode ) )
							goIter = true;
						else
							retIter = Assoc{"ok":false, "errMsg":"Can not get llnode by objID = " + Str.String( obj ) }
							$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
								prgCtx, 
								"Error", 
								"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
								"ObjID=" + Str.String( r.objID ) + ". " + \
								"Request( updateRightsMailContract ):" + retIter.errMsg )
						end
					else
						retIter = Assoc{"ok":false, "errMsg":"Can not get webnode by objID = " + Str.String( obj ) }
						$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
							prgCtx, 
							"Error", 
							"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
							"ObjID=" + Str.String( r.objID ) + ". " + \
							"Request( updateRightsMailContract ):" + retIter.errMsg )
					end
				else
					retIter = Assoc{"ok":false, "errMsg":"Can't get node by ID= " + Str.String( obj ) }
					$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
						prgCtx, 
						"Error", 
						"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
						"ObjID=" + Str.String( r.objID ) + ". " + \
						"Request( updateRightsMailContract ):" + retIter.errMsg )
				end
				//resUpdate = llnode.NodeRightRemove( node, DAPI.PERMTYPE_USER )
				//resUpdate = llnode.NodeRightRemove( node, DAPI.PERMTYPE_GROUP )
				//resUpdate = llnode.NodeRightRemove( node, DAPI.PERMTYPE_WORLD )
				//llnode.NodeRightDelete( node, $PDelete + $PEditAtts + $PEditPerms + $PCreateNode + $PModify + $PDeleteVersions )
				//Assoc rsettings = Assoc.CreateAssoc()
				//rsettings.ClearACLs = TRUE
				List	rights = {}
				Boolean update= false
				for user in destanationUsers
					if( goIter )
						userData = UAPI.GetByID( adminPrgCtx.USession().fSession, user )
						if( userData )
							Assoc right = Assoc.CreateAssoc()
							right.Type = 3 // add & replace
							right.PermType = DAPI.PERMTYPE_ACL
							update = true
							right.RightID = userData[1].ID
							right.Permissions = $PSee + $PSeeContents
							rights = { @rights, right }
						end
					end
				end
				if( update )
					resUpdate = llnode.NodeRightsUpdate( node, rights/*, rsettings */ )
					if( !resUpdate.ok )
						retIter = Assoc{"ok":false, "errMsg":"Can't update right node ID= " + Str.String( obj ) }
						$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
							prgCtx, 
							"Error", 
							"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
							"ObjID=" + Str.String( obj ) + ". " + \
							"Request( updateRightsMailContract ):" + retIter.errMsg + "APIERROR: " + resUpdate.errMsg )
					else
						$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
							prgCtx, 
							"Info", 
							"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
							"ObjID=" + Str.String( obj ) + ". " + \
							"Request( updateRightsMailContract ): Successfully complete." )
					end
				end
				/*
				List	rights = {}
				update= false
				for user in { 1000, BuyerValue }
					if ( user )
						userData = UAPI.GetUserByID( adminPrgCtx.USession().fSession, user )
						if( userData )
							Assoc right = Assoc.CreateAssoc()
							right.Type = 3 // add & replace
							right.PermType = DAPI.PERMTYPE_ACL
							right.RightID = userData[1].ID//2288109//userData[1].GroupID 
							update = true
							if( node.pSUBTYPE in { 0, 136, 848 } )
								right.Permissions = $PSee + $PSeeContents + $PModify
								// $PDelete + $PEditAtts + $PEditPerms + $PCreateNode + $PModify + $PDeleteVersions 
								rights = { @rights, right }
							else
								right.Permissions = $PSee + $PSeeContents + $PModify
								rights = { @rights, right }
							end
						else
							$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
								prgCtx, 
								"Info", 
								"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
								"ObjID=" + Str.String( r.objID ) + ". " + \
								"Request( updateRightsMailContract ): Can't get user by ID: " + Str.String( user ) )
						end
					end
				end
				if( update )
					resUpdate = llnode.NodeRightsUpdate( node, rights )
				end
				*/
			end
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
	end
end