package PMEDOCATTACHMENTS::PatchedObjects

public object LLNode inherits LLIAPI::LLNode 
	override	Boolean	fEnabled = false

	override script NodeRightDelete
		/**
		 *	Public method
		 *
		 *	Delete an acl of the specified node.
		 *
		 * @param {DAPINode} node             The DAPI node.
		 * @param {Integer} rightID           The user or group id.
		 * @param {Dynamic} context           Custom parameter.
		 *
		 * @return Assoc 
		 *
		 * @returnFeature {Boolean} OK        TRUE if ok.
		 * @returnFeature {String} ErrMsg     Application error message if not ok.
		 * @returnFeature {Error} ApiError    Error returned by API if not ok.
		 */
		function Assoc NodeRightDelete(
			DAPINODE		node,
			Integer			rightID,
			Dynamic			context		= UNDEFINED )
			
			Assoc		result					
			Assoc		rtnval					
			Dynamic		apiError				
			Dynamic		checkVal				
			Integer		oldPerms				
			Integer		status					
			Object		dapiCtx					
			String		errMsg
			Assoc		permFlags
			Dynamic		cb
			String  	handleID 
		
			Boolean		changeModifiedDate		 = FALSE
			Boolean		ok						 = TRUE
		
			
			if ( rightID in .fProtectedPermissionIDs )
					
				ok = FALSE
				errMsg = [LLIAPI_ERRMSG.CouldNotRemovePermissionIdIsProtectedFromModification]
			else
					
				//	Get the DapiSession object.
		
				result = $LLIApi.NodeUtil.FindDapiCtx( node )
					
				if ( result.ok != TRUE )
					
					ok = FALSE
					rtnval = result
				else
						
					dapiCtx = result.DapiCtx
				end
			end
			
			if ( ok )
				
				if ( dapiCtx.StartTrans() != TRUE )
					
					ok = FALSE
					errMsg = Str.Format( [LLAPI_LLNodeErr.ErrorStartTransToChangePermsOf1], node.pName )
				else
						
					status = DAPI.GetNodeRight( node, rightId )
						
					if ( IsError( status ) )
						
						ok = FALSE
						errMsg = Str.Format( [LLAPI_LLNodeErr.ErrorUpdatingPermissionRecordsOn1], node.pName )
						apiError = status
					else
						oldPerms = status
					end
							
					status = DAPI.DeleteNodeRight( node, rightID )
							
					if ( IsError( status ) )
						
						ok = FALSE
						errMsg = Str.Format( [LLAPI_LLNodeErr.ErrorDeletingPermissionRecordsFrom1], node.pName )
						apiError = status
					end
						
					// <-- patched
					// call procedure for attachment
					if ( ok )
						$PMEDOCATTACHMENTS.Utils.setAttachPermission( $sscommon.Utils.GetAdminPrgCtx(), node.pID )
					end
					//  end patched -->
		
					//
					// update the node with the modified date
					//
					if ( ok )
						
						checkVal = $WebAdmin.AdminUtils.GetChangeModifyDate( dapiCtx.fPrgCtx )
						changeModifiedDate = !checkVal.ChangeModifiedDate
							
						if ( changeModifiedDate == TRUE )
							
							checkVal = CAPI.Now( dapiCtx.fDbConnect.fConnection )
								
							if ( IsNotError( checkVal ) )
									
								node.pModifyDate = checkVal
							else
								ok = FALSE
								errMsg = Error.ErrorToString( checkVal )
								apiError = checkVal
							end
							
							if ( ok )
			
								checkVal = DAPI.UpdateNode( node, changeModifiedDate )
									
								if ( IsError( checkVal ) )
										
									ok = FALSE
									errMsg = Str.Format( [LLAPI_LLNodeErr.ErrorChangingPermsOf1], node.pName )
									apiError = checkVal		
								end
							end
						end
					end	
		
					// Notify interested parties that the user or group's access right has been deleted from the node.
		
					if ( ok )
		
						permFlags.changeModifiedDate = changeModifiedDate
		
						._LogCallback( 'BEGIN: CBRightDeletePost' )
		
						for cb in .GetCallbacks( 'CBRightDeletePost' )
		
							handleID = $USAGE.AWR.StartTiming( dapiCtx.fPrgCtx, 'LLNode Callbacks', 'CBRightDeletePost', cb )
								
							checkVal = cb.CBRightDeletePost(
										dapiCtx,
										node,
										rightID,
										permFlags )
											
							$USAGE.AWR.EndTiming( handleID )
		
							._LogCallback( 'CBRightDeletePost', cb )
		
							if ( checkVal.OK != TRUE )
		
								ok = FALSE
								errMsg = checkVal.ErrMsg
								apiError = checkVal.apiError
								break
		
							end
		
						end
		
						._LogCallback( 'END: CBRightDeletePost' )
		
					end
		
					//	Record the edit permission event.
						
					if ( ok )
						
						result = $LLIAPI.AuditSubsystem.Audit(
									$AuditPermChange,
									dapiCtx,
									node,
									Undefined,
									Undefined,
									Str.ValueToString( oldPerms ),
									Undefined,
									Str.ValueToString( rightID ) )
											
						if ( result.ok != TRUE )
							
							ok = FALSE
							rtnval = result
						end
					end
						
					if ( ( dapiCtx.EndTrans( ok ) != TRUE ) && ok )
		
							
						ok = FALSE
						errMsg = errMsg = Str.Format( [LLAPI_LLNodeErr.ErrorEndTransToChangePermsOf1], node.pName )
					end
				end
			end
				
			if ( IsUndefined( rtnval.ok ) )
				
				rtnval.ok = ok
				rtnval.errMsg = errMsg
				rtnval.apiError = apiError
			end
			
			return rtnval
		end
	endscript
end
