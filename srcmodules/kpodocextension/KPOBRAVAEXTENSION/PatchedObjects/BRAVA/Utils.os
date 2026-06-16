package KPOBRAVAEXTENSION::PatchedObjects::BRAVA

public object Utils inherits BRAVA::Utils

	override function boolean JavaError(Dynamic obj)
			
			boolean err = false
			
			if(IsError(obj))
				if(IsDefined($BUILDER) || IsDefined($CSIDE))
					//Scheduler.DebugBreak() // zoebalo!!
				end
				List stack = JavaObject.GetErrorStack()
				echo(Str.Format("JavaObject error: %1", Str.Join(stack, Str.LF)))
				err = true
			end
			
			return err
			
	end

	override Script GetDBValue


		function String GetDBValue( Object prgCtx, String dbparam, Record nodevers, Assoc hints = Assoc.CreateAssoc() )

			String db = "?"

			DAPINODE node = DAPI.GetNodeByID( prgCtx.DapiSess(), nodevers.DataID )

			if(  !IsError( node ) )

				DAPIVERSION vers = DAPI.GetVersion( node, nodevers.Version )

				if(  !IsError( vers ) )

					db = GetDBValueOld( prgCtx, dbparam, node, vers, hints )

				end

			end

			return db

		end

		function String GetDBValueOld( 
			Object prgCtx, 
									String dbparam, 
									DAPINODE node, 
									DAPIVERSION vers, 
									Assoc hints = Assoc.CreateAssoc() )

			Dynamic result = Undefined
			
			//TL
			dbparam = Str.ReplaceAll(dbparam, 'xLx', '(')
			dbparam = Str.ReplaceAll(dbparam, 'xRx', ')')
			//TL End
			
			List elems = Parse( dbparam )

			if( Str.cmpI( elems[1], "format" )==0 )

				result = FuncFormat( prgCtx, node, vers, elems[2:], hints )

			elseif( Str.cmpI( elems[1], "cat" )==0 )

				result = FuncCategory( prgCtx, node, vers, elems[2:], hints )

			//TL
			elseif ( Str.cmpI( elems[ 1 ], "custcat" ) == 0 )

				result = FuncCategoryCustom( prgCtx, node, elems[ 2 : ], hints )
			
			elseif ( Str.cmpI( elems[ 1 ], "parcat" ) == 0 )

				DAPINODE parnode = DAPI.GetNodeByID( prgCtx.DapiSess(), node.pParentID ) 
				result = FuncCategoryCustom( prgCtx, parnode, elems[ 2 : ], hints )
			//TL End

			elseif( Str.cmpI( elems[1], "att" )==0 )

				result = FuncAttribute( prgCtx, node, vers, elems[2:], hints )
				// adding classification	

			elseif( Str.cmpI( elems[1], "Class" )==0 )

				result = FuncClass( prgCtx, node )
				//adding ADN

			elseif( Str.cmpI( elems[1], "adn" )==0 )

				result = FuncADN( prgCtx, node, elems[2:] )
				// adding Records Management (RM)

			elseif( Str.cmpI( elems[1], "RM" ) == 0 )

				result = FuncRM( prgCtx, node, elems[2:] )

			else

				result = FuncAttribute( prgCtx, node, vers, elems, hints )

			end

			if(  !IsDefined( result ) || IsError( result ) )

				result = ""

			end

			if( Type( result )!=StringType )

				if( Type( result ) == DateType )

					result = $LLIAPI.FormatPkg.FormatDate( result )

				else

					result = Str.String( result ) //Str.ValueToString(result)

				end

			end

			return result

		end

		function Dynamic FuncFormat( Object prgCtx, DAPINODE node, DAPIVERSION nodeVersion, List elems, Assoc hints )
			Dynamic toformat = Undefined
			String fmtstr = Undefined

			if( Str.cmpI( elems[1], "cat" )==0 && Length( elems ) in { 3, 4 } )

				fmtstr = RemoveQuotes( elems[4] )
				toformat = FuncCategory( prgCtx, node, nodeVersion, elems[2:3], hints )

			elseif( Str.cmpI( elems[1], "att" )==0 && Length( elems ) in { 2, 3 } )

				fmtstr = RemoveQuotes( elems[3] )
				toformat = FuncAttribute( prgCtx, node, nodeVersion, { elems[2] }, hints )

			elseif( Length( elems )==2 )

				fmtstr = RemoveQuotes( elems[2] )
				toformat = FuncAttribute( prgCtx, node, nodeVersion, { elems[1] }, hints )

			else

				return Undefined

			end

			Dynamic db = toformat

			if( IsDefined( fmtstr ) )

				if( Type( toformat )==IntegerType )

					db = FormatUser( prgCtx, toformat, fmtstr )

				elseif( Type( toformat )==DateType )

					db = Date.DateToString( toformat, fmtstr )

				elseif( Type( toformat )==BooleanType )

					db = FormatBoolean( toformat, fmtstr )

				else

					db = toformat

				end

			end

			return db

		end

		function Dynamic FuncCategory( Object prgCtx, DAPINODE node, DAPIVERSION nodeVersion, List elems, Assoc hints )

			if( Length( elems )==3 )

				return FuncFormat( prgCtx, node, nodeVersion, { "cat", @elems }, hints )

			elseif( Length( elems )!=2 )

				return Str.Format( "<%1>", [BRAVA_LABEL.IllegalFormat] )

			end

			Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubtype )
			Assoc verInfo
			verInfo.Version = nodeVersion
			Assoc catresult = llNode.NodeCategoriesGet( node, verInfo )
			List cats = Assoc.Keys( catresult.AttrData.fDefinitions )

			// Try to find the category name in the cat data
			Dynamic db = Undefined
			String catname = RemoveQuotes( elems[1] )
			String attname = RemoveQuotes( elems[2] )
			List listkey

			for listkey in cats

				Integer catid = listkey[1]
				Integer catver = listkey[2]
				Assoc catinfo = catresult.AttrData.fDefinitions.( listkey )
				String nname = Normalize( catname )
				String cname = Normalize( catinfo.Name )
				String dname = Normalize( catinfo.DisplayName )

				if(  !Str.cmp( cname, nname ) || !Str.cmp( dname, nname ) )

					// Found the name, now look for the attribute value
					Assoc attassoc
					Integer attCount = 1

					for attassoc in catinfo.Children

						if( Length( attassoc.Children ) > 0 )

							Assoc subassoc
							Boolean dobreak = FALSE

							for subassoc in attassoc.Children

								if(  !Str.cmp( subassoc.DisplayName, elems[2] ) )

									Integer attid = subassoc.ID
									db = catresult.AttrData.fData.( listkey ).Values[1].( attassoc.id ).Values[1].( attid ).Values[1]
									dobreak = TRUE

									break

								end

							end

							if( dobreak )

								break

							end

						elseif(  !Str.cmp( attassoc.DisplayName, attname ) )

							// Found the attribute name.  Look up its value
							Integer attid = attassoc.ID
							Dynamic attrType = catresult.AttrData.fDefinitions.( listkey ).Children[attCount].Type

							if ( attrType == 14 )

								db = .GetUsername( prgCtx, catresult.AttrData.fData.( listkey ).Values[1].( attid ).Values[1] )

							else

								db = catresult.AttrData.fData.( listkey ).Values[1].( attassoc.ID ).Values[1]

							end

							break

						end

						attCount += 1

					end

					break

				end

			end

			return db

		end

		//TL
		function Dynamic FuncCategoryCustom(
			Object			prgCtx,
			DAPINode		node,
			List			elems,
			Assoc			hints )
			
			//return Str.Format( "<%1>", [BRAVA_LABEL.IllegalFormat] )

			Object		llNode		 = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubtype )


			List		listkey			

			Assoc		catresult		 = llNode.NodeCategoriesGet( node )
			List		cats			 = Assoc.Keys( catresult.AttrData.fDefinitions )

			// Try to find the category name in the cat data
			Dynamic		db				 = Undefined
			String		catname			 = RemoveQuotes( elems[ 1 ] )
			String		attname			 = RemoveQuotes( elems[ 2 ] )
			Dynamic		dict			 = Undefined
			
			if ( Length( elems ) == 3 ) 
				dict = Str.Elements( RemoveQuotes( elems[ 3 ] ), ':' )
			end

			for listkey in cats

				integer		catid		 = listkey[ 1 ]
				integer		catver		 = listkey[ 2 ]
				Assoc		catinfo		 = catresult.AttrData.fDefinitions.( listkey )
				String		nname		 = Normalize( catname )
				String		cname		 = Normalize( catinfo.Name )
				String		dname		 = Normalize( catinfo.DisplayName )


				if ( !Str.cmp( cname, nname ) || !Str.cmp( dname, nname ) )

					// Found the name, now look for the attribute value
					Assoc		attassoc	

					Integer		attCount	 = 1


					for attassoc in catinfo.Children

						if ( Length( attassoc.Children ) > 0 )

							Assoc		subassoc	

							boolean		dobreak		 = false


							for subassoc in attassoc.Children

								if ( !Str.cmp( subassoc.DisplayName, elems[ 2 ] ) )

									integer		attid		 = subassoc.ID


									db = catresult.AttrData.fData.( listkey ).Values[ 1 ].( attassoc.id ).Values[ 1 ].
										   ( attid ).
										   Values[ 1 ]
									if IsDefined(dict)
										db = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(prgCtx, dict[1], dict[2], dict[3], db).value
									end
									dobreak = true

									break

								end

							end


							if ( dobreak )

								break

							end

						elseif ( !Str.cmp( attassoc.DisplayName, attname ) )

							// Found the attribute name.  Look up its value
							integer		attid		 = attassoc.ID
							Dynamic		attrType	 = catresult.AttrData.fDefinitions.( listkey ).Children[ attCount ].
													    Type


							if ( attrType == 14 )

								db = .GetUsername(
										 prgCtx,
										 catresult.AttrData.fData.( listkey ).Values[ 1 ].( attid ).Values[ 1 ] )

							else

								db = catresult.AttrData.fData.( listkey ).Values[ 1 ].( attassoc.ID ).Values[ 1 ]
								if IsDefined(dict)
									db = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(prgCtx, dict[1], dict[2], dict[3], db).value
								end

							end


							break

						end

						attCount += 1

					end


					break

				end

			end

			return db

		end
		//TL End

		function Dynamic FuncAttribute( Object prgCtx, DAPINODE node, DAPIVERSION nodeVersion, List elems, Assoc hints )

			if( Length( elems )==2 )

				return FuncFormat( prgCtx, node, nodeVersion, { "att", @elems }, hints )

			elseif( Length( elems )!=1 )

				return Str.Format( "<%1", [BRAVA_LABEL.IllegalFormat] )

			end

			String attname = RemoveQuotes( elems[1] )
			Dynamic db = Undefined
			Record noderec = NodeToRec( node, nodeVersion )

			if( IsFeature( noderec, attname ) )

				db = noderec.( attname )

			end

			if( IsFeature( hints, "workid" ) && IsFeature( hints, "subworkid" ) )

				Assoc wfinfo = $Blazon.Utils.GetDataFromWork( prgCtx, hints.workid, hints.subworkid )

				if( wfinfo.ok && Length( wfinfo.AttrData.Content.RootSet.ValueTemplate.Values ) > 0 )

					Dynamic item

					for item in wfinfo.AttrData.Content.RootSet.Children

						if( Str.CmpI( item.Name, attname )==0 || Str.CmpI( item.DisplayName, attname )==0 )

							Dynamic id = item.ID
							db = wfinfo.AttrData.Content.RootSet.ValueTemplate.Values[1].( id ).Values[1]

							break

						end

					end

				end

			end

			if( IsUndefined( db ) || IsError( db ) )

				db = DoLegacy( prgCtx, attname, node, nodeVersion, hints )

			end

			return db

		end



		// Function to add ADN attribute to result (banner/watermark)
		function Dynamic FuncADN( Object prgCtx, DAPINODE node, List elems )

			Dynamic retVal = ""

			//check if ADN module exists

			if( IsDefined(  $ADN ) )

				// get list of ADN attributes associated with the DAPINode
				Dynamic dbResult

				if ( IsDefined( node ) && IsNotError( node ) )

					dbResult = CAPI.Exec( prgCtx.fDBConnect.fConnection,\
														Str.Format( "select * from AdnRefs where Key1=%1",\
							  							node.pID ) )

					if( !IsError( dbResult ) )

						if ( Length( dbResult ) )

							Dynamic result = CAPI.Exec( prgCtx.fDBConnect.fConnection,\
														Str.Format( "select * from AdnIDs where ADNID=%1",\
							  							dbResult[1].ADNID ) )

							if ( !IsError( result ) )

								if ( Length( result ) )

									//if    (!Str.cmpI(elems[1], "ADNID"));retval=result[1].ADNID

									if(  !Str.cmpI( elems[1], "ADNType" ) ); retval = result[1].ADNType

									elseif(  !Str.cmpI( elems[1], "WholeID" ) ); retval = result[1].WholeID

									elseif(  !Str.cmpI( elems[1], "SeqId" ) ); retval = result[1].SeqId

									elseif(  !Str.cmpI( elems[1], "Status" ) ); retval = result[1].Status

									elseif(  !Str.cmpI( elems[1], "Prefix" ) ); retval = result[1].Prefix

									elseif(  !Str.cmpI( elems[1], "Suffix" ) ); retval = result[1].Suffix

									end

								end

							end

						end

					end

				end

				//else
				//return Str.Format("Incorrect Argument")
				//end

			end

			return retVal

		end



		// Function to add Classification attribute to result (banner/watermark)
		function Dynamic FuncClass( Object prgCtx, DAPINODE node )

			Dynamic retVal = ""

			//check if Classification module exists

			if( IsDefined(  $Classification ) )

				// get list of all classifications (and related data) associated with the DAPINode
				// one node can be associated with multiple classifications
				Dynamic dbResult

				if ( IsDefined( node ) && IsNotError( node ) )

					dbResult = CAPI.Exec( prgCtx.fDBConnect.fConnection,\
														Str.Format( "select CID from LLClassify where ID=%1 and lower(Status)='accepted'",\
							  							node.pID ) )

					if ( IsDefined( dbResult ) && IsNotError( dbResult ) )

						if ( Length( dbResult ) > 0 )

							//iterate through all CID's related to a node and put the string value to retVal
							Record rec

							for rec in dbResult

								DAPINODE classNode = DAPI.GetNodeByID( prgCtx.DapiSess(), rec.CID )

								if( Str.cmpI( retVal, "" )==0 )

									retVal = classNode.pName

								else

									retval = retVal + ', ' + classNode.pName
									//retVal = Str.Catenate({retVal, classNode.pName}, ', ')

								end

							end

							//else
							//retVal = "No classification Defined"

						end

						//else
						//retVal = "No classification Defined"

					end

				end

			end

			return retVal

		end

		// Function to add RM attributes to result (banner/watermark)
		function Dynamic FuncRM( Object prgCtx, DAPINODE node, List elems )

			Dynamic 	retVal = ""
			Dynamic  	Result
			Dynamic 	dbResult
			Record 		rec
			Assoc 		SecResult
			Assoc 		val
			Dynamic 	Res

			//check if RM module exists

			if( IsDefined(  $Recman ) )

				// get list of RM attributes associated with the DAPINode

				if ( IsDefined( node ) && IsNotError( node ) )

					dbResult = CAPI.Exec( prgCtx.fDBConnect.fConnection,\
														  "select * from rimsNodeClassification where nodeID=:A1",\
							  							  node.pID )

					if( !IsError( dbResult ) )

						if ( Length( dbResult ) )

							if(  
									!Str.cmpI( elems[1], 
					"Class" ) ); retval = DAPI.GetNodeByID( prgCtx.DapiSess(), 
				dbResult[1].ClassID ).pName


							elseif(  !Str.cmpI( elems[1], "RSI" ) ); retval = dbResult[1].rimsRSI

							elseif(  !Str.cmpI( elems[1], "RSIStatus" ) )

								Result = CAPI.Exec( prgCtx.fDBConnect.fConnection,\
																	"select RSIStatus from RSI where RSI=:A1",\
							  									     dbResult[1].rimsRSI )

								if( !IsError( Result ) )

									if ( Length( Result ) )

										retval = Result[1].RSIStatus

									end

								end

							elseif(  !Str.cmpI( elems[1], "Author" ) ); retval = dbResult[1].rimsOriginator

							elseif(  !Str.cmpI( elems[1], "Org" ) ); retval = dbResult[1].rimsEstablishment

								//elseif(!Str.cmpI(elems[1], "Type"));retval=dbResult[1].rimsMediaType

							elseif(  !Str.cmpI( elems[1], "Status" ) ); retval = dbResult[1].rimsStatus

							elseif(  !Str.cmpI( elems[1], "StatusDesc" ) )

								Result = CAPI.Exec( prgCtx.fDBConnect.fConnection,\
																	"select * from FILE_STATUS where FILE_STATUS=:A1",\
							  										dbResult[1].rimsStatus )

								if( !IsError( Result ) )

									if ( Length( Result ) )

										retval = Result[1].FILE_STATUS_DESC_E

									end

								end

							elseif(  !Str.cmpI( elems[1], "Essential" ) ); retval = dbResult[1].rimsEssential

							elseif(  !Str.cmpI( elems[1], "EssentialDesc" ) )

								Result = CAPI.Exec( prgCtx.fDBConnect.fConnection,\
																	 "select * from ESS_RECORDS where ESS_RECORDS=:A1",\
							  										dbResult[1].rimsEssential )

								if( !IsError( Result ) )

									if ( Length( Result ) )

										retval = Result[1].ESS_RECORDS_DESC_E

									end

								end

							elseif(  !Str.cmpI( elems[1], "Storage" ) ); retval = dbResult[1].rimsStorage

							elseif(  !Str.cmpI( elems[1], "StorageDesc" ) )

								Result = CAPI.Exec( prgCtx.fDBConnect.fConnection,\
																	"select * from STORAGE where STORAGE=:A1",\
							  										dbResult[1].rimsStorage )

								if( !IsError( Result ) )

									if ( Length( Result ) )

										retval = Result[1].STORAGE_DESC_E

									end

								end

								//HOLD

							elseif(  !Str.cmpI( elems[1], "Hold" ) || !Str.cmpI( elems[1], "HoldType" ) )

								Result = CAPI.Exec( prgCtx.fDBConnect.fConnection,\
														"SELECT a.HoldName, a.HoldType FROM DispositionHold a, RM_ObjectHold b WHERE a.HoldID=b.HoldID AND b.NodeID=:A1",\
							  							node.pID )

								if( !IsError( Result ) )

									if ( Length( Result ) )

										for rec in Result

											if(  !Str.cmpI( elems[1], "Hold" ) )

												if( Str.cmpI( retVal, "" )==0 )

													retVal = rec.HoldName

												else

													retVal = retVal + ',' + rec.HoldName

												end

											elseif(  !Str.cmpI( elems[1], "HoldType" ) )

												if( Str.cmpI( retVal, "" )==0 )

													retVal = rec.HoldType

												else

													retVal = retVal + ',' + rec.HoldType

												end

											end

										end

									end

								end

								//SECURITY CLEARANCE

							elseif(  !Str.cmpI( elems[1], "Sec" ) || !Str.cmpI( elems[1], "suppMarks" ) )

								if ( IsDefined( $RecmanSecurity ) )

									SecResult = $Recmansecurity.APIUtils.GetItemSec( prgCtx, node.PID )
									// if ever extra information needs to be extracted
									//Assoc result = $Recmansecurity.SecUtils.GetItemSecurity(prgCtx, node.PID)

									if ( SecResult.ok )

										val = SecResult.itemSecInfo

										if(  !Str.cmpI( elems[1], "Sec" ) )

											Result = CAPI.Exec( prgCtx.fDBConnect.fConnection,\
																			"SELECT Name, Description from RMSec_Security WHERE SecurityLevel=:A1",\
							  												val.secLevel )

											if( !IsError( Result ) )

												retVal = Result[1].Name

											end

										elseif(  !Str.cmpI( elems[1], "suppMarks" ) )

											retVal = val.suppMarks
											retVal = Str.String( retVal )
											retVal = Str.strip( retval, "{}'" )

										end

									end

								end

							end

						end

					end

				end

				//else
				//return Str.Format("Incorrect Argument")
				//end

			end

			return retVal

		end

		function String RemoveQuotes( String orig )
			String checkname = orig
			checkname = ( ( checkname[1]=='"' )?checkname[2:]:checkname )
			checkname = ( ( checkname[-1]=='"' )?checkname[1:-2]:checkname )

			return checkname

		end

		function String Normalize( String orig )
			String newname = orig
			newname = Str.ReplaceAll( newname, '"', '_' )
			newname = Str.ReplaceAll( newname, ' ', '_' )
			newname = Str.ReplaceAll( newname, '[', '_' )
			newname = Str.ReplaceAll( newname, ']', '_' )
			newname = Str.ReplaceAll( newname, '|', '_' )
			newname = Str.ReplaceAll( newname, '\', '_' )
			newname = Str.ReplaceAll( newname, '/', '_' )
			newname = Str.ReplaceAll( newname, '%', '_' )
			newname = Str.ReplaceAll( newname, '*', '_' )
			newname = Str.ReplaceAll( newname, '{', '_' )
			newname = Str.ReplaceAll( newname, '}', '_' )
			newname = Str.ReplaceAll( newname, ';', '_' )
			newname = Str.ReplaceAll( newname, "'", '_' )

			return newname

		end

		function List Parse( String func )

			List parts = {}
			Integer leftpos = 1
			Integer curpos = 0
			Boolean doing = FALSE
			Integer parenlevel = 0
			Boolean inquotes = FALSE

			for( curpos = 1; curpos <= Length( func ); curpos += 1 )

				if(  !inquotes && ( func[curpos]==" " || func[curpos]=="," ) )

					if( doing )

						doing = FALSE
						parts = { @parts, func[leftpos:curpos - 1] }

					end

					continue

				elseif(  !inquotes && ( func[curpos]=="[" || func[curpos]=="(" ) )

					parenlevel += 1

					if( doing )

						doing = FALSE
						parts = { @parts, func[leftpos:curpos - 1] }

					end

				elseif(  !inquotes && ( func[curpos]=="]" || func[curpos]==")" ) )

					parenlevel -= 1

					if( doing )

						doing = FALSE
						parts = { @parts, func[leftpos:curpos - 1] }

					end

				elseif( func[curpos]=="""" )

					if( func[curpos + 1]=="""" )

						curpos += 2

					else

						inquotes = !inquotes

						if(  !doing )

							leftpos = curpos
							doing = TRUE

						end

					end

				elseif(  !doing )

					leftpos = curpos
					doing = TRUE

				end

			end

			if( doing )

				parts = { @parts, func[leftpos:] }

			end

			// un-escape quotes
			Integer i

			for i = 1 to Length( parts )

				parts[i] = Str.ReplaceAll( RemoveQuotes( parts[i] ), '""', '"' )
				parts[i] = Str.Trim( parts[i] )

			end

			parts = List.SetRemove( parts, '' )

			return parts

		end

		function String FormatUser( Object prgCtx, Integer userID, String format )
			UAPISESSION usess = prgCtx.USession().fSession
			RecArray userinfo = UAPI.GetByID( usess, userID )

			if( IsError( userinfo ) )

				Dynamic errobj = userinfo
				String errmsg = Error.ErrorToString( errobj )
				$Brava.Utils.Log( 2, "Bad UserID passed to dbvalue: " + errmsg )

				return Str.Format( "%1", userID )

			end

			String result = format

			if(  !IsError( userinfo ) && Length( userinfo )==1 )

				result = Str.ReplaceAll( result, "%F", IsDefined( userinfo[1].FirstName )?userinfo[1].FirstName:"" )
				result = Str.ReplaceAll( result, "%M", IsDefined( userinfo[1].MiddleName )?userinfo[1].MiddleName:"" )
				result = Str.ReplaceAll( result, "%L", IsDefined( userinfo[1].LastName )?userinfo[1].LastName:"" )
				result = Str.ReplaceAll( result, "%f", IsDefined( userinfo[1].FirstName )?userinfo[1].FirstName[1]:"" )
				result = Str.ReplaceAll( result, "%m", IsDefined( userinfo[1].MiddleName )?userinfo[1].MiddleName[1]:"" )
				result = Str.ReplaceAll( result, "%l", IsDefined( userinfo[1].LastName )?userinfo[1].LastName[1]:"" )
				result = Str.ReplaceAll( result, "%u", IsDefined( userinfo[1].Name )?userinfo[1].Name:"" )
				result = Str.ReplaceAll( result, "%t", IsDefined( userinfo[1].Title )?userinfo[1].Title:"" )
				result = Str.ReplaceAll( result, "%e", IsDefined( userinfo[1].MailAddress )?userinfo[1].MailAddress:"" )
				result = Str.ReplaceAll( result, "%p", IsDefined( userinfo[1].Contact )?userinfo[1].Contact:"" )
				result = Str.ReplaceAll( result, "%x", IsDefined( userinfo[1].Fax )?userinfo[1].Fax:"" )
				result = Str.ReplaceAll( result, "%o", IsDefined( userinfo[1].OfficeLocation )?userinfo[1].OfficeLocation:"" )

			end

			return result

		end

		function String FormatBoolean( Boolean value, String format )
			List values = Str.Elements( format, "|" )

			if( Length( values )!=2 )

				values = { "true", "false" }

			end

			return value?values[1]:values[2]

		end

		function Dynamic DoLegacy( Object prgCtx, String name, DAPINODE node, DAPIVERSION nodeVersion, Assoc hints )

			Dynamic db = Undefined

			if    (  !Str.cmpI( name, [BRAVA_ENTRY.nodeid] ) ||  !Str.cmpI( name, "nodeid" ) ); db = node.pID

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.nodename] ) ||  !Str.cmpI( name, "nodename" ) ); db = node.pName

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.createdby] ) ||
					  !Str.cmpI( name, "createdby" ) ); db = .GetUserName( prgCtx, node.pCreatedBy )

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.createdbyname] ) ||
					  !Str.cmpI( name, "createdbyname" ) ); db = GetFullName( prgCtx, node.pCreatedBy )

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.comment] ) ||  !Str.cmpI( name, "comment" ) ); db = node.pComment

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.modifydate] ) ||  !Str.cmpI( name, "modifydate" ) ); db = node.pModifyDate

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.reservedby] ) ||
					  !Str.cmpI( name, "reservedby" ) ); db = .GetUserName( prgCtx, node.pReservedBy )

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.reservedbyname] ) ||
					  !Str.cmpI( name, "reservedbyname" ) ); db = GetFullName( prgCtx, node.pReservedBy )

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.version] ) ||
					  !Str.cmpI( name, "version" ) ); db = Str.String( node.pVersionNum )

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.filename] ) ||  !Str.cmpI( name, "filename" ) ); db = nodeVersion.pFilename

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.filetype] ) ||  !Str.cmpI( name, "filetype" ) ); db = nodeVersion.pFiletype

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.mimetype] ) ||  !Str.cmpI( name, "mimetype" ) ); db = nodeVersion.pMimetype

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.author] ) ||
					  !Str.cmpI( name, "author" ) ); db = .GetUserName( prgCtx, nodeVersion.pOwner )

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.ownername] ) ||
					  !Str.cmpI( name, "ownername" ) ); db = GetFullName( prgCtx, nodeVersion.pOwner )

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.fullpath] ) ||
					  !Str.cmpI( name, "fullpath" ) ); db = GetFullPath( prgCtx, node.pID )

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.user] ) ||
					  !Str.cmpI( name, "user" ) ); db = prgCtx.USession().fUserID; hints.singletype = TRUE

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.ip] ) ||
					  !Str.cmpI( name, "ip" ) ); db = Web.Unescape( .fArgs.HTTP_MACHINEIP ); hints.singletype = TRUE

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.hostname] ) ||
					  !Str.cmpI( name, "hostname" ) ); db = Web.Unescape( .fArgs.HTTP_HOST ); hints.singletype = TRUE

			elseif(  !Str.cmpI( name, [BRAVA_ENTRY.sysdatetime] ) ||  !Str.cmpI( name, "sysdatetime" ) ); db = Date.Now()

			end

			return db

		end

		function String GetFullPath( Object prgCtx, Integer nodeid )
			DAPINODE node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, nodeid )

			if( IsError( node ) )

				return ""

			end

			if( node.pSubType== $TypeProjectVol && node.pID < 0 )

				node = DAPI.GetNodeByID( prgCtx.DapiSess(), -node.pID )

			end

			if( IsError( node ) )

				return ""

			end

			return Str.Format( "%1\%2", GetFullPath( prgCtx, node.pParentid ), node.pName )

		end

		function String GetFullName( Object prgCtx, Integer userid )
			UAPISESSION usess = prgCtx.USession().fSession
			RecArray userinfo = UAPI.GetByID( usess, userid )

			if(  !IsError( userinfo ) && Length( userinfo )==1 )

				List names = {}

				if( IsDefined( userinfo[1].FirstName ) ); names = { userinfo[1].FirstName }; end

				if( IsDefined( userinfo[1].MiddleName ) ); names = { @names, userinfo[1].MiddleName }; end

				if( IsDefined( userinfo[1].LastName ) ); names = { @names, userinfo[1].LastName }; end

				if( Length( names ) == 0 )

					return ""

				else

					return Str.Catenate( names, " " )

				end

			else

				return ""

			end

		end

		//	Converts the specified DAPINODE into a record that mimics
		//	a WebNodes view row returned via DAPI.ListContents().

		function Record NodeToRec(\
							DAPINODE	node,\
							DAPIVERSION	version )

			List		cols
			Record		rec
			List		vals

			cols = {\
 // Node attributes
								"DataID",\
								"VolumeID",\
								"Name",\
								"Type",\
								"ParentID",\
								"OriginalID",\
								"OriginalVolID",\
								"CreatedBy",\
								"Comment",\
								"CreateDate",\
								"ModifyDate",\
								"MaxVersion",\
								"VersionNum",\
								"SubType",\
								"Reserved",\
								"ReservedBy",\
								"ReservedDate",\
								"ExAtt1",\
								"ExAtt2",\
								"Major",\
								"Minor",\
								"OwnerID",\
								"GroupID",\
								"PermID",\
								"AssignedTo",\
								"DateAssigned",\
								"DateEffective",\
								"DateDue",\
								"DateExpiration",\
								"DateCompleted",\
								"DateStarted",\
								"Status",\
								"Priority",\
 // Version attributes
								"VersionName",\
								"VersionType",\
								"VersionOwner",\
								"VersionComment",\
								"VersionCreateDate",\
								"VersionModifyDate",\
								"Locked",\
								"LockedBy",\
								"LockedDate",\
								"FilePlatform",\
								"FileName",\
								"FileType",\
								"FileDataSize",\
								"FileCreateDate",\
								"FileModifyDate",\
								"ProviderName",\
								"ProviderID",\
								"MIMEType",\
								"VerMajor",\
								"VerMinor"\
				}
			vals = {\
								node.pID,\
								node.pVolumeID,\
								node.pName,\
								node.pType,\
								node.pParentID,\
								node.pOriginalID,\
								node.pOriginalVolID,\
								node.pCreatedBy,\
								node.pComment,\
								node.pCreateDate,\
								node.pModifyDate,\
								node.pMaxVersion,\
								node.pVersionNum,\
								node.pSubType,\
								node.pReserved,\
								node.pReservedBy,\
								node.pReservedDate,\
								node.pExAtt1,\
								node.pExAtt2,\
								node.pMajor,\
								node.pMinor,\
								node.pUserID,\
								node.pGroupID,\
								node.pPermID,\
								node.pAssignedTo,\
								node.pDateAssigned,\
								node.pDateEffective,\
								node.pDateDue,\
								node.pDateExpiration,\
								node.pDateCompleted,\
								node.pDateStarted,\
								node.pStatus,\
								node.pPriority,\
								version.pName,\
								version.pType,\
								version.pOwner,\
								version.pComment,\
								version.pCreateDate,\
								version.pModifyDate,\
								version.pLocked,\
								version.pLockedBy,\
								version.pLockedDate,\
								version.pFilePlatform,\
								version.pFileName,\
								version.pFileType,\
								version.pFileDataSize,\
								version.pFileCreateDate,\
								version.pFileModifyDate,\
								version.pProviderName,\
								version.pProviderID,\
								version.pMIMEType,\
								version.pVerMajor,\
								version.pVerMinor\
				}

			//	Create the record.
			rec = RecArray.CreateRecord( cols, vals )

			return rec

		end



	endscript

end

