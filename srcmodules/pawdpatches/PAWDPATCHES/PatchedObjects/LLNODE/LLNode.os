package PAWDPATCHES::PatchedObjects::LLNODE

public Object LLNode inherits LLIAPI::LLNode

	/**
	 * Called by NodeDelete and CheckMove methods.  It decides
	 * whether a node can be deleted.
	 *
	 * @param {DAPINODE} node               The DAPI node.
	 * @param {Dynamic} context             Custom parameter.
	 *
	 * @return Assoc 
	 * @returnFeature {Boolean} ok          TRUE if ok.
	 * @returnFeature {String} errMsg       Application error message if not ok.
	 * @returnFeature {Dynamic} apiError    Error returned by API if not ok.
	 */
	override function Assoc CheckDelete( DAPINODE node, Dynamic context = Undefined )

		Assoc           checkVal
		String          errMsg
		Dynamic         apiError
		Object          dapiCtx
		Object          prgCtx
		String          stmt
		Object          cursor
		RecArray        tmpCursorArray
		Integer         numRows
		Object          dbConnect
		Dynamic         dbResult

		Boolean         ok = TRUE
		Boolean         lastPage = FALSE
		Boolean         objectExists = TRUE


		checkVal = LLIAPI::NodeUtil.FindDapiCtx( node )

		if ( checkVal.ok == TRUE )

			dapiCtx = checkVal.DapiCtx
			prgCtx = dapiCtx.fPrgCtx
			dbConnect = dapiCtx.fDBConnect

		else

			ok = FALSE
			errMsg = checkVal.errMsg
			apiError = checkVal.apiError

		end

		if ( ok )

			if ( .IsDeletable() )

				// Check for permission and reservation.
				checkVal = .IsEditable( dapiCtx, node, { $PDelete }, TRUE )

				if ( checkVal.ok != TRUE )

					ok = FALSE
					errMsg = Str.Format( [LLAPI_LLNodeErr.CouldNotDelete12], node.pName, checkVal.errMsg )
					apiError = checkVal.apiError

				end

			elseif ( !.IsAdminDeletable() || !dapiCtx.HasByPassPerm() )

				// If this object allows users with bypass permissions to delete it, then check to see if the user does indeed have bypass permissions.

				ok = FALSE
				errMsg = Str.Format(
							[LLAPI_LLNodeErr.CouldNotDelete12],
							node.pName,
							[LLAPI_LLNodeErr.YouDoNotHavePermission] )

			end

		end

		if ( ok )

			// when it is shared externally, don't allow delete

			if ( .IsSharedExternally( dapiCtx, node, context ) == TRUE )

				ok = FALSE
				errMsg = $ContentSharing.API.GetErrMsgWhenSharedExternally( prgCtx )

			end

		end

		if ( ok )

			//
			// Some objects will be tried to be deleted when they are cleaned up already
			// usually because they are a volumed object. The unit test may have added the object 
			// to a cleanup list.  But to ensure there are no false messages being reported 
			// check the existance
			//

			stmt = dbConnect.SelectExists( 1, 1, " FROM DTree WHERE DataID = :A1 " )
			dbResult = CAPI.Exec( dbConnect.fConnection, stmt, node.pID )

			if ( IsError( dbResult ) )

				ok = FALSE
				errMsg = Str.Format( [LLIAPI_ERRMSG.CannotCheckExistenceOfObjectID1], node.pID )
				apiError = dbResult

			elseif ( Length( dbResult ) == 0 )

				objectExists = FALSE
				EchoDebug(
					Str.Format ( "********** Warning In llNode.CheckDelete, object trying to be deleted doesn't exist node[%1] subtype[%2] ", node.pID, node.pSubType ) )

			end

		end

		if ( ok && objectExists )

			//
			// Now we need to check all of the children objects in the tree.
			// unless the user has bypass perms 
			//

			if ( !prgCtx.fDbConnect.HasByPassPerm() )

				// Figure out if there are any database optimizations we can employ 
				Assoc   options = Assoc{ 'oracleOpt': '', 'mssqlOpt': '' }


				._GetCursorOptimizations( prgCtx, options )

				stmt = Str.Format (
						"SELECT %1 vw.OwnerID, vw.DataID, vw.Catalog, vw.GroupID, vw.PermID FROM DTree vw INNER JOIN DTreeAncestors dba ON vw.DataID = dba.DataID WHERE dba.AncestorID = :A1 %2",
						options.oracleOpt,
						options.mssqlOpt )
				cursor = LLIAPI::APIObjects::DBCursor.New(
							dbConnect,
							stmt,
							{ node.pID },
							Sql.CACHE | 10,
							.CHECK_DELETE_BLOCK_SIZE )

				if ( IsDefined( cursor ) && IsNotError( cursor ) )

					while ( !lastPage )

						numRows = cursor.LoadResultSet( .CHECK_DELETE_BLOCK_SIZE )

						// then it is a single object and the above check covered it

						breakif ( numRows == 1 )

						if ( numRows < ( .CHECK_DELETE_BLOCK_SIZE ) )

							lastPage = TRUE

						end

						tmpCursorArray = cursor.GetResultSetCopy()

						continueif ( IsError( tmpCursorArray ) )

						numRows = Length( tmpCursorArray )

						checkVal = LLIAPI::NodeUtil.BrowseAppendPermissions(
									dapiCtx,
									FALSE,
									tmpCursorArray,
									$PDelete )

						if ( checkVal.ok == TRUE )

							if ( numRows != Length( checkVal.recs ) )

								ok = FALSE
								errMsg = Str.Format( [LLIAPI_ERRMSG.ThereAreItemsThatCannotBeDeletedInTheTree] )
								apiError = checkVal.apiError
								
								if (node.pSubType == 136)
									Assoc		settingsMRR = $Warehousedocs.SettingsUtils.getMRRSettings( prgCtx )
									assoc 		nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		
									if (	(settingsMRR.FinanceMRRClassificationsID in nodeClssifications.classids) && \
											isDefined(settingsMRR.MRRCompTmpDirID) && isDefined(nodeClssifications.classids) )
										errMsg = Str.Format( [WAREHOUSEDOCS_ERRMSG.MRRCompoundCannotBeDeleted] )
									end
								end

								break

							end

						end

						cursor.ClearResultSet()

					end

					cursor.Delete()

				end

			end

		end

		if ( ok && objectExists )

			checkVal = $LLIAPI.DeletedItemsUtils.CanRecycle( node, context )

			if ( checkVal.ok != TRUE )

				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError

			end

		end

		return Assoc{
			'ok': ok,
			'errMsg': errMsg,
			'apiError': apiError,
			'objectExists': objectExists }


	end

end
