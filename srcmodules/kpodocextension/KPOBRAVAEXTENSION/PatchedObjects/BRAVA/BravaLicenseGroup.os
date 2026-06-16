package KPOBRAVAEXTENSION::PatchedObjects::BRAVA

public Object BravaLicenseGroup inherits BRAVA::Callbacks::BravaLicenseGroup
	
	override function Boolean RemoveUser(
		Integer		userid,
		Integer		serverid		= -1,
		Boolean		sync			= FALSE )
		
		Integer privs
		
		Object  prgCtx = $Brava.Properties._GetPrgCtx()
		Boolean ok = FALSE
		String  stmt = "select * from BravaUsers where RightID=:A1 and ServerID=:A2"
		Dynamic dbconnect = prgCtx.fDBConnect
		Dynamic result = dbconnect.StartTrans()
		
		if( !IsError( result ) )
			
			result = dbconnect.Exec( stmt, { userid, serverid } )
			
			if( !IsError( result ) && Length( result ) >= 1 )
				
				privs = result[1].Privs & ( ~( .GetBit() ) )
				stmt = "update BravaUsers set Privs=:A1 where RightID=:A2 and ServerID=:A3"
				result = dbconnect.Exec( stmt, { privs, userid, serverid } )
				
				if( !IsError( result ) )
					
					ok = TRUE
				end
			end
			
			stmt = "delete from BravaUsers where Privs=0 and NewPrivs=0"
			result = dbconnect.Exec( stmt )
			
			dbconnect.EndTrans( ok )
		end
		
		$KPOBRAVAEXTENSION.Utils.clearBravaUser( prgCtx, userid )
		
		return ok
	end

	override function Boolean AddUser(
		Integer		userid,
		Integer		serverid		= -1,
		Boolean		sync			= FALSE )
		
		String  stmt
		Integer privs
		Dynamic result
		
		Object  prgCtx = $Brava.Properties._GetPrgCtx()
		Boolean ok = FALSE
		Dynamic dbconnect = prgCtx.fDBConnect
		
		result = dbconnect.StartTrans()
		
		if( !IsError( result ) )
			
			stmt = "select * from BravaUsers where RightID=:A1 and ServerID=:A2"
			result = dbconnect.Exec( stmt, { userid, serverid } )
			
			if( !IsError( result ) && Length( result ) >= 1 )
				
				privs = ( result[1].Privs | .GetBit() ) & ( ~( .GetOverrideBits() ) )
				stmt = "update BravaUsers set Privs=:A1 where RightID=:A2 and ServerID=:A3"
				result = dbconnect.Exec( stmt, { privs, userid, serverid } )
				ok = TRUE
			elseif( !IsError( result ) && Length( result ) == 0 )
				
				stmt = Str.Format(
						"insert into BravaUsers (%1RightID, ServerID, Privs, NewPrivs, Dirty) values (%2:A1,:A2,:A3,0,0)",
						( !dbconnect.fConnection.SupportIdentity ) ? "PrivID, " : "",
						( !dbconnect.fConnection.SupportIdentity ) ? "bravausers_seq.NextVal," : "" )
				result = dbconnect.Exec( stmt, { userid, serverid, .GetBit() } )
				
				if( !IsError( result ) )
					
					ok = TRUE
				end
			end
			
			dbconnect.EndTrans( ok )
		end
		
		$KPOBRAVAEXTENSION.Utils.addExtInfoFoBravaUser( prgCtx, userid )
		
		return ok
	end
	
	override function Boolean AddUserBatch(
		List		userids,
		Integer		serverid		= -1 )
		
		String  stmt
		Dynamic result
		Integer id
		List    clauses
		String  clause
		String  getbit
		String  bitcheck
		String  getoverridebits
		String  newval
		List    usersdenied
		List    oldids
		List    newids
		
		Object  prgCtx = $Brava.Properties._GetPrgCtx()
		Boolean ok = TRUE
		Dynamic dbconnect = prgCtx.fDBConnect
		Integer seatsavailable = .GetSeatsAvailable()
		Assoc   allids = Assoc{}
		List    usedids = .GetIdsSeatsUsed()
		
		if ( usedids == undefined )
			
			usedids = {}
		end
		
		for id in userids
			$KPOBRAVAEXTENSION.Utils.addExtInfoFoBravaUser( prgCtx, id )
			allids.( id ) = undefined
		end
		
		result = dbconnect.StartTrans()
		
		if( !IsError( result ) )
			
			clauses = $LLIAPI.FormatPkg.GetIDClauses( allids, "RightID" )
			
			for clause in clauses
				
				getbit = Str.Format( "%1", .GetBit() )
				bitcheck = dbConnect.SqlBitOps( "Privs", getbit, "&" )
				stmt = Str.Format(
						"select distinct RightID from BravaUsers where %1 and (%2 = 0) and ServerID = %3",
						clause,
						bitcheck,
						serverid )
				result = dbconnect.Exec( stmt )
				
				if( IsError( result ) )
					
					ok = FALSE
					break
				else
					
					oldids = List.SetUnion( oldids, RecArray.ColumnToList( result, "RightID" ) )
				end
			end

			if( ok )
				
				for id in userids
					
					if( !( id in oldids ) && !( id in usedids ) )
						
						newids = List.SetAdd( newids, id )
					end
				end
				
				// Update the old ones
				
				if( seatsavailable != -1 && Length( oldids ) > seatsavailable )
					
					usersdenied = List.SetUnion( usersdenied, oldids[ seatsavailable + 1 : ] )
					oldids = oldids[ 1 : seatsavailable ]
					seatsavailable = 0
				end
				
				// Insert the new ones
				
				if( seatsavailable != -1 && Length( newids ) > seatsavailable )
					
					usersdenied = List.SetUnion( usersdenied, newids[ seatsavailable + 1 : ] )
					newids = newids[ 1 : seatsavailable ]
					seatsavailable = 0
				end
				
				// Update the old ones
				
				if( Length( oldids ) > 0 )
					
					allids = Assoc{}
					
					for id in oldids
						
						allids.( id ) = undefined
					end
					
					clauses = $LLIAPI.FormatPkg.GetIDClauses( allids, "RightID" )
					
					for clause in clauses
						
						getbit = Str.Format( "%1", .GetBit() )
						getoverridebits = Str.Format( "%1", .GetOverrideBits() )
						
						// Formula:  (BITAND(BITOR(P,B),BITNOT(O))
						//   P=Privileges (NewPrivs or Privs)
						//   B=Bit
						//   O=Override bits
						newval = dbConnect.SqlBitOps( "(" + 
							dbConnect.SqlBitOps( "Privs", getbit, "|" ) + 
							")", Str.Format( "(-1-%1)", getoverridebits ), "&" )
						stmt = Str.Format( "update BravaUsers set Privs=%1 where %2", newval, clause )
						result = dbconnect.Exec( stmt )
						
						if( IsError( result ) )
							
							ok = FALSE
							break
						end
					end
				end
				
				// Insert the new ones
				
				if ( ok )
					
					for id in newids
						
						stmt = Str.Format(
								"insert into BravaUsers (%1RightID, ServerID, Privs, NewPrivs, Dirty) values (%2%3, %4, %5, 0, 0)",
								( !dbconnect.fConnection.SupportIdentity ) ? "PrivID, " : "",
								( !dbconnect.fConnection.SupportIdentity ) ? "bravausers_seq.NextVal, " : "",
								id,
								serverid,
								.GetBit() )
						
						result = dbconnect.Exec( stmt )
						
						if( IsError( result ) )
							
							ok = FALSE
							break
						end
					end
				end
			end
			
			dbconnect.EndTrans( ok )
		end
		
		
		return ok
	end
	
	override function Boolean RemoveUserBatch(
		List		userids,
		Integer		serverid		= -1 )
		
		Assoc   usersassoc
		Integer userid
		List    clauses
		String  clause
		
		Object  prgCtx = $Brava.Properties._GetPrgCtx()
		Object  dbconnect = prgCtx.fDBConnect
		String  bit = Str.Format ( "%1", .GetBit() )
		String  stmt
		Boolean ok = TRUE
		Dynamic result = dbconnect.StartTrans()
		
		if( !IsError( result ) )
			
			for userid in userids
				
				$KPOBRAVAEXTENSION.Utils.clearBravaUser( prgCtx, userid )
				usersassoc.( userid ) = undefined
			end
			
			clauses = $LLIAPI.FormatPkg.GetIDClauses( usersassoc, "RightID" )
			
			for clause in clauses
				
				stmt = Str.Format( "select * from BravaUsers where %1 and ServerID=:A1", clause )
				result = dbconnect.Exec( stmt, { serverid } )
				
				if( IsError( result ) )
					
					ok = FALSE
					break
				else
					
					stmt = Str.Format( "update BravaUsers set Privs=%1 where %2 and ServerID=:A1",
							dbConnect.SqlBitOps ( "Privs", "(-1-" + bit + ")", "&" ),
							clause )
					result = dbconnect.Exec( stmt, { serverid } )
					
					if( IsError( result ) )
						
						ok = FALSE
						break
					end
				end
			end
			
			stmt = "delete from BravaUsers where Privs=0 and NewPrivs=0"
			result = dbconnect.Exec( stmt )
			
			dbconnect.EndTrans( ok )
		end
		
		return ok
	end
end
