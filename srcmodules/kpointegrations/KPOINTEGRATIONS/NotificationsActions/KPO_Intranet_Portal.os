package KPOINTEGRATIONS::NotificationsActions

public object KPO_Intranet_Portal inherits KPONOTIFICATIONS::ActionSubsystem::KPONotificationsActionsSubsystem
	override Boolean fEnabled = true
	override String methodName = "KPO Intranet portal"
	override integer methodID = 1001
	
	override script Execute
		function Assoc Execute( Object prgCtx,
						dynamic nodeID, Integer RuleID, Dynamic messageBody = undefined, 
						list emails = {}, list cc = {}, 
						dynamic WorkID = undefined, dynamic SubWorkID = undefined, dynamic TaskID = undefined, 
						dynamic ExtendedStrData = undefined, dynamic ExtendedIntData = undefined )
			Assoc data
			Dynamic additionalParameters = $KPONOTIFICATIONS.Utils.getAdditionalParametersForRule( prgCtx, RuleID )
			if( !isDefined( additionalParameters ) )
				return assoc{"ok":false, "data":undefined, "messageBody":messageBody}
			end
			
			if( !isDefined( ExtendedIntData ) )
				return assoc{"ok":false, "data":undefined, "messageBody":messageBody}
			end
			
			assoc documentsData = getExpiredDocumentsByOwners( prgCtx, ExtendedIntData, additionalParameters )
			
			if( documentsData.ok && length( documentsData ) > 0 )
				integer i, dataID//, parentID
				string link, table, documentName
				table = ""
				table += "<table class='MsoNormalTable' border='0' cellspacing='0' cellpadding='0' style='margin-left:-.4pt;border-collapse:collapse;mso-yfti-tbllook:1184; mso-padding-alt:0cm 0cm 0cm 0cm'>" + \
							"<tbody><tr style='mso-yfti-irow:0;mso-yfti-firstrow:yes;height:16.25pt'>" + \
							"<tr style='mso-yfti-irow:0;mso-yfti-firstrow:yes;height:16.25pt'>" + \
								"<td width='37' valign='top' style='width:27.95pt;border:solid windowtext 1.0pt;" + \
								"background:#D9D9D9;padding:0cm 5.4pt 0cm 5.4pt;height:16.25pt'>" + \
								"<p class='MsoNormal'><b><span style='font-family:&quot;Calibri Light&quot;,sans-serif'>#<o:p></o:p></span></b></p>" + \
								"</td>" + \
								"<td width='285' valign='top' style='width:214.0pt;border:solid windowtext 1.0pt;" + \
								"border-left:none;background:#D9D9D9;padding:0cm 5.4pt 0cm 5.4pt;height:16.25pt'>" + \
								"<p class='MsoNormal'><b><span style='font-family:&quot;Calibri Light&quot;,sans-serif'>Name" + \
								"of Document<o:p></o:p></span></b></p>" + \
								"</td>" + \
								"<td width='178' valign='top' style='width:133.3pt;border:solid windowtext 1.0pt;" + \
								"border-left:none;background:#D9D9D9;padding:0cm 5.4pt 0cm 5.4pt;height:16.25pt'>" + \
								"<p class='MsoNormal'><b><span style='font-family:&quot;Calibri Light&quot;,sans-serif'>Complete" + \
								"Number<o:p></o:p></span></b></p>" + \
								"</td>" + \
								"<td width='145' valign='top' style='width:108.7pt;border:solid windowtext 1.0pt;" + \
								"border-left:none;background:#D9D9D9;padding:0cm 5.4pt 0cm 5.4pt;height:16.25pt'>" + \
								"<p class='MsoNormal'><b><span style='font-family:&quot;Calibri Light&quot;,sans-serif'>Revision" + \
								"deadline<o:p></o:p></span></b></p>" + \
								"</td>" + \
							"</tr>"
				for( i = 1; i <= length( documentsData.data ); i +=1 )
					string nn, cn
					table += "<tr style='mso-yfti-irow:1;mso-yfti-lastrow:yes;height:22.15pt'>"
					dataID = documentsData.data[ i ].DataID
					//parentID = documentsData.data[ i ].ParentID
					string revisionDeadLineStr = ""
					assoc nnData = $Nickname.NicknameUtils.FindNickname( prgCtx, dataID )
					assoc cnData = $PAWDATTRIBUTES.Utils.getAttrValue( 
						prgCtx, 
						Math.Abs( dataID ), additionalParameters.CatID,
						additionalParameters.CompleteNumber )
					assoc revisionDeadLineData = $PAWDATTRIBUTES.Utils.getAttrValue( 
						prgCtx, 
						Math.Abs( dataID ), additionalParameters.CatID,
						additionalParameters.RevisionDDAttrID )
						
					if( !nnData.ok || nnData.nickname == undefined )
						nn = ""
					else
						nn = nnData.nickname
					end
					
					if( !cnData.ok || cnData.value[ 1 ] == undefined )
						cn = ""
					else
						cn = cnData.value[ 1 ]
					end
					
					if( !revisionDeadLineData.ok || revisionDeadLineData.value[ 1 ] == undefined )
						revisionDeadLineStr = ""
					else
						revisionDeadLineStr = "Deadline: " + Date.DateToString( revisionDeadLineData.value[ 1 ], "%Y-%m-%d %H:%M" )
					end
					
					documentName = documentsData.data[ i ].Name
					link = "<a href=""" + "http://unilink/overview/" + Str.String( Math.Abs( dataID ) ) + """>" + documentName + "</a></br>"
					
					
					table += "<td width='37' style='width:27.95pt;border:solid windowtext 1.0pt;border-top: none;padding:0cm 5.4pt 0cm 5.4pt;height:22.15pt'>" + \
								"<p class='MsoNormal'><span style='font-family:&quot;Calibri Light&quot;,sans-serif'>" + nn + "<o:p></o:p></span></p>" + \
							"</td>"
					table += "<td width='285' style='width:214.0pt;border:solid windowtext 1.0pt;border-top: none;padding:0cm 5.4pt 0cm 5.4pt;height:22.15pt'>" + \
								"<p class='MsoNormal'><span style='font-family:&quot;Calibri Light&quot;,sans-serif'>" + link + "<o:p></o:p></span></p>" + \
							"</td>"
					table += "<td width='285' style='width:214.0pt;border:solid windowtext 1.0pt;border-top: none;padding:0cm 5.4pt 0cm 5.4pt;height:22.15pt'>" + \
								"<p class='MsoNormal'><span style='font-family:&quot;Calibri Light&quot;,sans-serif'>" + cn + "<o:p></o:p></span></p>" + \
							"</td>"
					table += "<td width='285' style='width:214.0pt;border:solid windowtext 1.0pt;border-top: none;padding:0cm 5.4pt 0cm 5.4pt;height:22.15pt'>" + \
								"<p class='MsoNormal'><span style='font-family:&quot;Calibri Light&quot;,sans-serif'>" + revisionDeadLineStr + "<o:p></o:p></span></p>" + \
							"</td>"
					table += "</tr>"
				end
				table += "</tbody></table>"
				messageBody = Str.ReplaceAll( messageBody, '%DocumentsList%', table )
			end
			
			assoc emailsData = $KPOINTEGRATIONS.ActAndNotifUtils.getOwnersByID( prgCtx, ExtendedIntData )
			if( emailsData && emailsData.ok && length( emailsData.data ) > 0 )
				dynamic em
				emails = {}
				integer i
				for ( i = 1; i <= length( emailsData.data ); i+=1 )
					em = emailsData.data[i]
					emails = list.setAdd( emails, em.email )
				end
			end
			
			data = assoc{
				"ok": true,
				"data": undefined,
				"messageBody": messageBody,
				"emails": (length( documentsData.data )>0) ? emails : {},
				"cc": cc
			}
			return data
		end
		
		function assoc getExpiredDocumentsByOwners( Object prgCtx, integer ownerID, dynamic additionalParameters )
			
			string sqlGetOwnersDocuments = 
			"with " +
				"DTreeData as ( select dt.DataID, dt.ParentID, dt.OwnerID, dt.Name, dt.SubType from DTree dt ), " +
				"attrsMaxVers as ( select ad.ID, MAX(ad.VerNum) VerNum from LLAttrData ad group by ad.ID ), " +
				"defAttrsMaxVers as ( select ad.ID, MAX(ad.DefVerN) DefVerN from LLAttrData ad group by ad.ID ) " +
				
				"select dt.*  from DTreeData dt " +
				
				"left join DTreeAncestors an2 on an2.AncestorID = %1 and dt.DataID = an2.DataID " +
				"left join attrsMaxVers ad15 on ad15.ID = dt.DataID " +
				"left outer join defAttrsMaxVers ad16 on ad15.ID = ad16.ID " +
				"left join LLAttrData ad17 on ad15.ID = ad16.ID and ad15.VerNum = ad17.VerNum " +
				"left join attrsMaxVers ad20 on ad20.ID = dt.DataID " +
				"left outer join defAttrsMaxVers ad21 on ad20.ID = ad21.ID " +
				"left join LLAttrData ad22 on ad20.ID = ad21.ID and ad20.VerNum = ad22.VerNum " +
				"left join attrsMaxVers ad25 on ad25.ID = dt.DataID " +
				"left outer join defAttrsMaxVers ad26 on ad25.ID = ad26.ID " +
				"left join LLAttrData ad27 on ad25.ID = ad26.ID and ad25.VerNum = ad27.VerNum " +
				
				"where dt.SubType = 144 AND an2.AncestorID is not null " +
					"AND ( ad17.ID = dt.DataID and ad17.DefID = %2 and ad17.AttrID = %3 and convert( date, ad17.ValDate ) <= getdate() ) " +
					"AND ( ad22.ID = dt.DataID and ad22.DefID = %2 and ad22.AttrID = %4 and ad22.ValStr = N'Approved' ) " +
					"AND ( ad27.ID = dt.DataID and ad27.DefID = %2 and ad27.AttrID = %5 and ad27.ValInt = %6 )"
			sqlGetOwnersDocuments = str.format( sqlGetOwnersDocuments, 
					additionalParameters.RootID,
					additionalParameters.CatID,
					additionalParameters.RevisionDDAttrID,
					additionalParameters.StatusAttrID,
					additionalParameters.DocOwnAttrID,
					ownerID )
			Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetOwnersDocuments, false )
			return res
		end
	endscript
end