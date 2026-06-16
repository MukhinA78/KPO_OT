package KPOFIN::NotificationsActions

public object FinInvoiceGetBodyForToUser inherits KPONOTIFICATIONS::ActionSubsystem::KPONotificationsActionsSubsystem
	override Boolean fEnabled = true
	override String methodName = "Fin Invoices prepare body for Send to User"
	override integer methodID = 5100
	override function Assoc Execute( Object prgCtx = $sscommon.Utils.getAdminPrgCtx(),
						dynamic nodeID = 34147394, Integer RuleID = 31, Dynamic messageBody = undefined, 
						list emails = {}, list cc = {}, 
						dynamic WorkID = undefined, dynamic SubWorkID = undefined, dynamic TaskID = undefined, dynamic ExtendedStrData = undefined, dynamic ExtendedIntData = undefined )
		
		assoc data
		assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		
		dapiNode iterNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
		
		emails = .getDepartmentUsersList( prgCtx, iterNode.pParentID, RuleID )
		string sqlStr = "select DataID from DTree dt " +
						"left join LLClassify cl on cl.ID = dt.DataID and cl.Status='accepted' " +
						"where dt.ParentID = %1 and dt.SubType = 136 and cl.CID = %2 and dt.Deleted = 0 " + \
						"and dt.ModifyDate >= DATEADD( day, -1, GETDATE() ) and dt.DataID not in ( select NodeID from KPO_FIN_SentToUserHistory )"
		
		sqlStr = str.format( sqlStr, iterNode.pParentID, settings.FinanceCompoundInvoicesClassificationID )
		assoc res, docRes	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		recarray documents = RecArray.Create( {
			'status',
			'iType',
			'postingYear',
			'fi',
			'assigment',
			'AOA_DN_Number',
			'vendorCode',
			'departmentCode',
			'dueDate',
			'Comment',
			'dueModified',
			'isOffset' } )
		
		if( !docRes.ok )
			data = assoc{
				"ok": false,
				"data": undefined,
				"messageBody": "SQL Query error: " + sqlStr,
				"emails": emails,
				"cc": cc
			}
			return data
		end
		string sqlIns
		if ( docRes.ok && length( docRes.data ) > 0 )
			integer DataID, i = 1
			dapinode node
			object llnode
			assoc nodeData
			string	sqlChk, sqlChkRaw = "select top 1 * from KPO_FIN_SentToUserHistory where NodeID=%1", 
					sqlInsRaw  = "insert into KPO_FIN_SentToUserHistory ( NodeID, UserID ) VALUES (%1, %2)"
			for( i = 1; i<=length( docRes.data ); i+=1 )
				DataID = docRes.data[ i ].DataID
				node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, DataID )
				llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
				nodeData = llnode.NodeCategoriesGet( node )
				
				if( !nodeData.OK || isError( node ) )
					
					continue
				end
				
				dynamic attr, cat, attrData, fAttrData, defineDocCategories
				attrData = nodeData.AttrData
				fAttrData = attrData.fData
				defineDocCategories = nodeData.AttrData.AttrGroupList()
				
				sqlChk = str.format( sqlChkRaw, DataID )
				assoc chkData = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlChk, false )
				if( chkData.ok && length( chkData.data ) > 0 )
					continue
				end
				
				sqlIns = str.format( sqlInsRaw, DataID, node.pParentID )
				
				
				integer catID = settings.FinanceInvoicesCategoryID
				RecArray.AddRecord( documents,	{ undefined,	undefined,	undefined,
					undefined,	undefined,	undefined,	undefined,	undefined,
					undefined,	undefined,	undefined,	undefined } )
				dynamic attrVal
				
				for cat in defineDocCategories
					if ( IsDefined( fAttrData.( cat ) ) && catID == cat[1] && catID == settings.FinanceInvoicesCategoryID )
						for attr in  fAttrData.( cat ).Values[1]
							if( attr.ID == settings.StatusAttributeID )
								
								attrVal = attr.Values[1]
								if( isDefined( attrVal ) )
									sqlStr = "select [Attr_Status] from [KPO_FIN_InvoiceStatuses] where [Attr_RecordID]=%1"
									sqlStr = str.format( sqlStr, attrVal )
									res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
									if( res.ok && length( res.data ) > 0 )
										documents[ length( documents ) ].status = res.data[ 1 ].Attr_Status
									end
								end
							elseif( attr.ID == settings.InvoicesTypeAttributeID )
								
								attrVal = attr.Values[1]
								if( isDefined( attrVal ) )
									sqlStr = "select [Attr_Code] from [KPO_FIN_InvoiceTypes] where [Attr_RecordID]=%1"
									sqlStr = str.format( sqlStr, attrVal )
									res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
									if( res.ok && length( res.data ) > 0 )
										documents[ length( documents ) ].iType = res.data[ 1 ].Attr_Code
									end
								end
							elseif( attr.ID == settings.PostingYearAttributeID )
								
								attrVal = attr.Values[1]
								if( isDefined( attrVal ) )
									sqlStr = "select [Attr_Year] from [KPO_FIN_InvoiceYears] where [Attr_RecordID]=%1"
									sqlStr = str.format( sqlStr, attrVal )
									res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
									if( res.ok && length( res.data ) > 0 )
										documents[ length( documents ) ].postingYear = res.data[ 1 ].Attr_Year
									end
								end
							elseif( attr.ID == settings.FIAttributeID )
							
								documents[ length( documents ) ].fi = attr.Values[1]
							elseif( attr.ID == settings.AssignmentAttributeID )
								
								documents[ length( documents ) ].assigment = attr.Values[1]
							elseif( attr.ID == settings.AOADNNumberAttributeID )
								
								documents[ length( documents ) ].AOA_DN_Number = attr.Values[1]
							elseif( attr.ID == settings.VendorCodeAttributeID )
								
								attrVal = attr.Values[1]
								if( isDefined( attrVal ) )
									sqlStr = "select [VendorName] + ' ( '+ [VendorID] + ' )' VendorID from [KPO_FIN_InvoiceBinVendors] where [Attr_RecordID]=%1"
									sqlStr = str.format( sqlStr, attrVal )
									res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
									if( res.ok && length( res.data ) > 0 )
										documents[ length( documents ) ].vendorCode = res.data[ 1 ].VendorID
									end
								end
							elseif( attr.ID == settings.DepartmentCodeAttributeID )
								
								attrVal = attr.Values[1]
								if( isDefined( attrVal ) )
									sqlStr = "select [Attr_Department] + ' ( '+ [Attr_Code] + ' )' Attr_Code from [KPO_FIN_InvoiceDepartments] where [Attr_RecordID]=%1"
									sqlStr = str.format( sqlStr, attrVal )
									res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
									if( res.ok && length( res.data ) > 0 )
										documents[ length( documents ) ].departmentCode = res.data[ 1 ].Attr_Code
									end
								end
							elseif( attr.ID == settings.DueDateAttributeID )
								if( isDefined( attr.Values[1]) )
									
									documents[ length( documents ) ].dueDate = Date.DateToString( attr.Values[1], '%Y-%m-%d' )
								end
							elseif( attr.ID == settings.CommentAttributeID )
								
								documents[ length( documents ) ].Comment = attr.Values[1]
							elseif( attr.ID == settings.IsOffsetAttributeID )
								
								documents[ length( documents ) ].isOffset = attr.Values[1]
							end
						end
					end
				end
				
				// fill Due modified 
				documents[ length( documents ) ].dueModified = Date.DateToString( node.pMODIFYDATE, '%Y-%m-%d' )
				//
			end
			
		end
		
		if length( documents ) == 0
			data = assoc{
				"ok": false,
				"data": undefined,
				"messageBody": "Documents not found by query. The notification was not send. Query: " + sqlStr,
				"emails": emails,
				"cc": cc
			}
			return data
		end
		
		assoc messageContent = $kpofin.Utils.getMessage( prgCtx, "toUser.html", assoc{ "documents" : documents } )
		messageBody = Str.Replace( messageBody, '%html%', messageContent.data)
		data = assoc{
			"ok": true,
			"data": undefined,
			"messageBody": messageBody,
			"emails": emails,
			"cc": cc
		}
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlIns, false )
		return data
	end
	
	function List getDepartmentUsersList( Object prgCtx, Integer nodeID, integer ruleID = -100 )
		
		dapinode pnode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
		if( isError( pnode ) )
			return {}
		end
		if!( isFeature( pnode, 'pExtendedData') && isDefined( pnode.pExtendedData ) && \
			 isFeature( pnode.pExtendedData, 'finInvoiceDepGroup') && isDefined( pnode.pExtendedData.finInvoiceDepGroup ) )
			return {}
		end
		
		dynamic departmentGroupID = pnode.pExtendedData.finInvoiceDepGroup
		assoc	res	= $KPOFIN.Utils.getUsersOfGroup( prgCtx, departmentGroupID )
		integer i, j, uID, euID
		dynamic userResult
		list eList
		assoc exclusionData = $KPONOTIFICATIONS.Utils.getExclusionUsersForRule( prgCtx, ruleID )
		recarray exclusionUsers
		if( exclusionData.ok )
			exclusionUsers = exclusionData.data
		end
		if( length( exclusionUsers ) > 0 )
			for( i = 1; i <= length( res.data ); i += 1 )
				uID = res.data[ i ].id
				boolean add = true
				for( j = 1; j <= length( exclusionUsers ); j += 1 )
					euID = exclusionUsers[ i ].UserID
					if( euID == uID )
						add = false
					end
				end
				if( add )
					userResult = UAPI.GetUserByID( prgCtx.uSession().fSession , uID )
					if( !isError( userResult ) && length( userResult ) > 0 )
						eList = List.SetAdd( eList, userResult[ 1 ].MailAddress )
					end
				end
			end
		else
			for( i = 1; i <= length( res.data); i += 1 )
				uID = res.data[ i ].id
				userResult = UAPI.GetUserByID( prgCtx.uSession().fSession , uID )
				if( !isError( userResult ) && length( userResult ) > 0 )
					eList = List.SetAdd( eList, userResult[ 1 ].MailAddress )
				end
			end
		end
		
		
		return eList
	end
end
