package KPOTRANSMITTALEXTENSION::Utils

public object AuditUtils inherits KPOTRANSMITTALEXTENSION::KPOTransmittalExtensionRoot
	
	function void putToAudit( object prgCtx, assoc r )
		
		String	sqlStr, values = ''
		Assoc	dbResults
		Integer	recID
		Boolean	ok = true
		Dynamic	rec
		
		//TEM 31/03/2023 extended history
		if ( isFeature(r, 'extendedData') )
			
			CAPICONNECT	con = prgCtx.fDbConnect.fConnection
			CAPI.StartTransaction( con )
			
			sqlStr = "insert into [KPO_EDPM_Transmittal_Audit] " + \
						"([NodeID], [NodeName], [To], [From], [Performer], [Status], " + \
						"[Discipline], [TaskID], [isActual], [RoleCode], [EventCode] ) " + \
						"values ( %1, N'%2', N'%3', N'%4', N'%5', N'%6', N'%7', " + \
						"%8, %9, N'%(10)', %(11) ) " + \
						"select scope_identity() as 'identity'"
						
			sqlStr = Str.Format(sqlStr, \
								r.NodeID, \
								r.NodeName, \
								r.( 'To' ), \
								r.From, \
								r.Performer, \
								r.Status, \
								r.Discipline, \
								r.extendedData.TaskID, \
								r.extendedData.isActual, \
								r.extendedData.Role, \
								r.extendedData.Event \
			)			
			dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			if( dbResults.ok && length( dbResults.data ) > 0 )
				if !(r.extendedData.Event == 4)
					recID = dbResults.data[2][1].identity
					sqlStr = "insert into [KPO_EDPM_Transmittal_Audit_Recipients] " + \
							"( [AuditID], [DisciplineID], [UserID] ) values "
					for rec in r.extendedData.Recipients
						values += (( Length(values)==0 )?'':', ') + Str.Format("( %1, %2, %3 )", recID, rec.DisciplineID, rec.UserID)
					end
					sqlStr += values
					$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
					
					values = ''
					sqlStr = "insert into [KPO_EDPM_Transmittal_Audit_Docs] " + \
							" ( [AuditID], [DocID], [RevisionID] ) values "
					for rec in r.extendedData.Docs
						values += (( Length(values)==0 )?'':', ') + Str.Format("( %1, %2, %3 )", recID, rec.DocID, rec.RevisionID)
					end
					sqlStr += values
					$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
				end
			else
				CAPI.EndTransaction( con, CAPI.rollback )	
			end 

			if ok
				CAPI.EndTransaction( con, CAPI.COMMIT )
			end	
			//TODO check if issue
		else //old history	
		
			sqlStr = " insert into [KPO_EDPM_Transmittal_Audit] " + 
							"([NodeID], [NodeName], [To], [From], [Performer], " +
							"[Status], [Discipline] ) " + 
							"values ( %1, N'%2', N'%3', N'%4', N'%5', N'%6', N'%7' ) "
			
			sqlStr = str.format( sqlStr, 	r.NodeID, \
											r.NodeName, \
											r.( 'To' ), \
											r.From, \
											r.Performer, \
											r.Status, \
											r.Discipline \
			 )
			$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )

		end
		
	end
end