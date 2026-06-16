package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object GetDocumentsData inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

override	Boolean	fEnabled = True
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession() 
					
		String		headerString = "Pragma: no-cache" + Web.CRLF + \
						"Cache-Control: no-cache" + Web.CRLF + \
						"Content-Type: text/plain" + \
						( Web.CRLF + Web.CRLF )
	
		String html = "", docName
		RecArray documentId
		Dynamic node
		Dynamic doc
		
		String fname = Str.format("%1tr_clipboard-%2.log", $Kernel.SystemPreferences.GetPrefGeneral( "Logpath", "" ), prgCtx.fUSession.fUserId)					
		File f = File.open( fname, File.AppendMode );
		
		File.write(f, Str.format("%1: ---- Starting Request Handler --- ", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" )));
		File.write(f, Str.format("%1: Documents Array  %2", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" ), Str.ValueToString(request.('documents[]_list'))));
		
		html += '<table id="documents" width="100%" cellspacing="0" cellpadding="0" border="0">'
		html += '<tr style="background:gray; font-weight:bold;">'
		html += '<td width="10%"><input type="checkbox" id="selectAll"></td>'
		html += '<td>Document Number</td>'
		html += '</tr>'
		
		if IsFeature(request, 'documents[]_list')
			List distinctDocList = {}
			for docName in request.('documents[]_list')
				if (IsDefined(docName) && docName != '' && !(docName in distinctDocList))
					distinctDocList = List.SetAdd(distinctDocList, docName)
					html += '<tr>' 	
					documentId = .GetDocumentID(prgCtx, docName)
					
					if (Length(documentId) > 0)
						node = DAPI.GetNodeByID(prgCtx.DSession().fSession, documentId[1].DATAID) 
						if IsError(node)
							html += Str.Format('<td width="10%"></td><td style="background:yellow">%1 (no permissions)</td>', docName)
							File.write(f, Str.format("%1: Retrieving Document ID  %2 - %3 - Error", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" ), docName, documentId[1].DATAID));
						else
							html += Str.Format('<td width="10%"><input type="checkbox" id="%1"></td><td>%2</td>', documentId[1].DATAID, docName)
							File.write(f, Str.format("%1: Retrieving Document ID  %2 - %3", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" ), docName, documentId[1].DATAID));
						end
					else
						html += Str.Format('<td width="10%"></td><td style="background:yellow">%1 (not found)</td>', docName)
						File.write(f, Str.format("%1: Retrieving Document ID  %2 - %3", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" ), docName, 'Not Found'));
					end
					html += '</tr>'
				end
			end
		else
			docName = request.('documents[]')
			if (IsDefined(docName) && docName != '')
				documentId = .GetDocumentID(prgCtx, docName)
				
				if (Length(documentId) > 0)
					for doc in documentId
					html += '<tr>' 	
						node = DAPI.GetNodeByID(prgCtx.DSession().fSession, doc.DataID) 
						if IsError(node)
							html += Str.Format('<td width="10%"></td><td style="background:yellow">%1 (no permissions)</td>', doc.Name)
							File.write(f, Str.format("%1: Retrieving Document ID  %2 - %3 - Error", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" ), doc.Name, doc.DataID));
						else	
							html += Str.Format('<td width="10%"><input type="checkbox" id="%1"></td><td>%2</td>', doc.DataID, doc.Name)
							File.write(f, Str.format("%1: Retrieving Document ID  %2 - %3", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" ), doc.Name, doc.DataID));
						end
					html += '</tr>'
					end
				else
					html += '<tr>' 
						html += Str.Format('<td width="10%"></td><td style="background:yellow">%1 (not found)</td>', doc.Name)
						File.write(f, Str.format("%1: Retrieving Document ID  %2 - %3", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" ), doc.Name, 'Not Found'));
					html += '</tr>'
				end
			end
		end
		
		html += '</table>'
		
		Web.Write( ctxOut, headerString + html + ( Web.CRLF + Web.CRLF ) )
	
		if ( Type( ctxOut ) == Socket.SocketType )
			
			Socket.Close( ctxOut )
			.fSocketClosed = true
		end
		
		File.write(f, Str.format("%1: ---- Finishing Request Handler --- ", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" )));
		File.close( f )
		return Undefined
	end
	
	public function RecArray GetDocumentID (Object prgCtx, string DocName)
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
	
		CAPICONNECT	cconn = prgCtx.fDbConnect.fConnection
		String query = Str.Format(
		 				"(SELECT dc.DataID, dc.Name FROM DTreeCore dc " + \
						"INNER JOIN LLAttrData ll ON ll.ID = dc.DataID and ll.AttrID = %1 AND UPPER('%2') = UPPER(ll.ValStr) and ll.DefID = %3 " + \
						"WHERE dc.SubType = 136 AND dc.ExAtt1 IS NULL AND dc.Deleted = 0 ) " + \
						"UNION all " + \
						"(SELECT dc.DataID, dc.Name FROM DTreeCore dc " + \
						"INNER JOIN LLAttrData ll ON ll.ID = dc.DataID and ll.AttrID = %4 AND UPPER('%5') = UPPER(ll.ValStr) and ll.DefID = %6 " + \
						"WHERE dc.SubType = 136 AND dc.ExAtt1 IS NULL AND dc.Deleted = 0 ) "
						, settings.TransmittalID, DocName, settings.EDPMSupplierNumberingID
						, settings.TransmittalKPOID, DocName, settings.EDPM_KPONumberingID) 
		

			//"SELECT DataID FROM DTreeCore WHERE SubType = 136 AND UPPER(:A1) = Name AND ExAtt1 IS NULL AND Deleted = 0 ORDER BY DataID"
		
		RecArray recordset = CAPI.Exec( cconn, query)
		
		return recordset
	end
end
