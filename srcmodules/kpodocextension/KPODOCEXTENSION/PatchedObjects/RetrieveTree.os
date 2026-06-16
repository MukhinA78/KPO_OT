package KPODOCEXTENSION::PatchedObjects

public object RetrieveTree inherits WEBNODE::WebNodeUtils
	
	override script RetrieveTree

		function Assoc RetrieveTree( Object dapiCtx, Dynamic node, String orderingString = Undefined )

			Assoc		result	
			Assoc		rtnval	
			Dynamic		apiError
			RecArray	recs	
			Record		rec		
			String		errMsg	

			Boolean		ok		 = TRUE


			if ( Type( node ) == DAPI.DAPINODETYPE )

				rec = .NodeToWebNode( node )
				
			else

				rec = node

			end

			rec = RecArray.CreateRecord(
					 { @RecArray.FieldNames( rec ), '_Level', '_Ordering' },
					 { @RecArray.GetRecord( rec ), 0, orderingString } )

			result = RetrieveChildren( dapiCtx, rec, recs, 1 )

			if ( !result.OK )

				ok = FALSE
				rtnval = result

			else

				recs = result.SubNodeRecs
			
			end
			
			if ( IsUndefined( rtnval.OK ) )

				rtnval.OK = ok
				rtnval.ErrMsg = errMsg
				rtnval.ApiErro = apiError

				rtnval.NodeRec = rec
				rtnval.SubNodeRecs = recs
				
			end
			
			//TL Extension Start
			//
			// Patched by KPODOCEXTENSION //---------------------------------------------------------------------
			// Description: Get generations of the revision to outline browse for showing EDPM WorkPacks
			boolean isControlledDocument = false
			if node.pSubType in {$TypeRelease, $TypeRevision}
				assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledDocument(dapiCtx.fPrgCtx, node.pVolumeID)
				if res.ok and res.value
					isControlledDocument = true
				end
			end
			if isControlledDocument and rtnval.OK and IsDefined(rtnval.SubNodeRecs) and Length(rtnval.SubNodeRecs) > 0
				string query = Str.Format(
					"select tr.ParentID, tr.DataID, tr.OriginDataID, tr.OriginOwnerID from DTree tr " + 
					"inner join DTree pr on pr.DataID = tr.ParentID " + 
					"where tr.SubType = %1 and tr.DataType = %2 and pr.SubType = %2 " + 
					"and tr.OriginDataID = %3 and tr.Major = %4 and tr.Minor = %5", $TypeGeneration, $TypeCompoundDoc, node.pVOLUMEID, node.pMAJOR, node.pMINOR
				)
				dynamic dbr = capi.exec(dapiCtx.fDBConnect.fConnection, query)
				if IsNotError(dbr) and Length(dbr) > 0
					record r1, r2
					for r1 in dbr
						dapinode nWorkPack = DAPI.GetNodeByID(dapiCtx.fSession, r1.ParentID)
						if IsNotError(nWorkPack)
							r2 = .NodeToWebNode(nWorkPack)
							assoc schemeAssoc = Assoc.FromRecord(rtnval.SubNodeRecs[1])
							list schemeRecord = RecArray.FieldNames(rtnval.SubNodeRecs[1])
							record rWorkPack = RecArray.CreateRecord(schemeRecord)
							string key
							for key in Assoc.Keys(schemeAssoc)
								if key == 'Name'
									rWorkPack.(key) = '[Reference] ' + r2.(key)
									continue
								end
								if key == '_Level'
									rWorkPack.(key) = 1
									continue
								end
								if key == '_Ordering'
									rWorkPack.(key) = undefined
									continue
								end
								rWorkPack.(key) = r2.(key)
							end
							RecArray.InsertRecordAt(rtnval.SubNodeRecs, rWorkPack, Length(rtnval.SubNodeRecs) + 1)
						end
					end
				end
			end
			//---------------------------------------------------------------------------------------------------

			return rtnval

		end


		function Assoc RetrieveChildren(
			Object			dapiCtx,
			Record			nodeRec,
			RecArray		subNodeRecs,
			Integer			level )

			Assoc		result				
			Assoc		rtnval				
			Dynamic		apiError			
			RecArray	recs				
			Record		rec					
			String		errMsg				
			String		ordering			

			Boolean		ok					 = TRUE
			Object		llNodeSubsystem		 = $LLIApi.LLNodeSubsystem
			
			
			recs = DAPI.ListContents( dapiCtx.fSession, nodeRec.OwnerID, nodeRec.DataID, 'WebNodes', '', $PSee )
			
			
			if ( IsError( recs ) )

				ok = FALSE
				errMsg = [WebNode_ErrMsg.ErrorRetrievingSubProjects]
				apiError = recs

			else

				//	Sort by ordering if parent node is a type of compound document, otherwise by name.

				if ( $ApplTypeCompoundDoc in llNodeSubsystem.GetItem( nodeRec.SubType ).fApplTypes )

					RecArray.Sort( recs, 'Ordering' )

				else

					RecArray.Sort( recs, 'Name' )

				end
				
				//	Initialize the RecArray.

				if ( IsUndefined( subNodeRecs ) )

					subNodeRecs = RecArray.Create( { @RecArray.FieldNames( recs ), '_Level', '_Ordering' } )

				end


				for rec in recs

					//	Set ordering string for display.
					ordering = UNDEFINED

					if ( IsUndefined( nodeRec._Ordering ) )

						if ( IsDefined( rec.Ordering ) )

							ordering = Str.String( rec.Ordering )

						end

					else

						ordering = Str.Format( '%1.%2', nodeRec._Ordering, rec.Ordering )

					end

					//	Add this record to the return RecArray.

					RecArray.AddRecord( subNodeRecs, { @RecArray.GetRecord( rec ), level, ordering } )

					if ( rec.ChildCount > 0 )

						result = RetrieveChildren( dapiCtx, subNodeRecs[ -1 ], subNodeRecs, level + 1 )

						if ( !result.OK )

							ok = FALSE
							rtnval = result

							break

						end

					end

				end

			end

			if ( IsUndefined( rtnval.OK ) )

				rtnval.OK = ok
				rtnval.ErrMsg = errMsg
				rtnval.ApiError = apiError

				rtnval.SubNodeRecs = subNodeRecs

			end

			return ( rtnval )

		end

	endscript

end

