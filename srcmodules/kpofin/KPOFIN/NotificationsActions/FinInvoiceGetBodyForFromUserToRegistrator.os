package KPOFIN::NotificationsActions

public object FinInvoiceGetBodyForFromUserToRegistrator inherits KPONOTIFICATIONS::ActionSubsystem::KPONotificationsActionsSubsystem
	override Boolean fEnabled = true
	override String methodName = "Fin Invoices prepare body for Send from User to Registrator"
	override integer methodID = 5101
	override function Assoc Execute( Object prgCtx,
						dynamic nodeID, Integer RuleID, Dynamic messageBody = undefined, 
						list emails = {}, list cc = {}, 
						dynamic WorkID = undefined, dynamic SubWorkID = undefined, dynamic TaskID = undefined, dynamic ExtendedStrData = undefined, dynamic ExtendedIntData = undefined )
		
		assoc data
		string query
		
		assoc queryData = $KPONOTIFICATIONS.Utils.getSearchingRawSql( prgCtx, RuleID )
		if( !queryData.ok )
			return assoc{
				"ok": false,
				"data": undefined,
				"messageBody": queryData.errMsg,
				"emails": emails,
				"cc": cc
			}
		end
		query = queryData.data
		//query = Str.Replace( query, 'top 100', '' )
		//query = Str.Replace( query, 'and wq.NodeID is null', '' )
		assoc res, docRes	= $SSCOMMON.Utils.execSQL( prgCtx, this, query, true )
		assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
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
		if ( docRes.ok && length( docRes.data ) > 0 )
			integer DataID, i = 1
			dapinode node
			object llnode
			assoc nodeData
			
			for( i = 1; i<=length( docRes.data ); i+=1 )
				DataID = docRes.data[ i ].DataID
				node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, DataID )
				llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
				nodeData = llnode.NodeCategoriesGet( node )
				dynamic attr, cat, attrData, fAttrData, defineDocCategories
				if( nodeData.OK )
					attrData = nodeData.AttrData
					fAttrData = attrData.fData
					defineDocCategories  = nodeData.AttrData.AttrGroupList()
				else
					return	assoc{
								"ok": false,
								"data": undefined,
								"messageBody": nodeData.errMsg,
								"emails": emails,
								"cc": cc
							}
				end
				integer catID = settings.FinanceInvoicesCategoryID
				RecArray.AddRecord( documents,	{ undefined,	undefined,	undefined,
					undefined,	undefined,	undefined,	undefined,	undefined,
					undefined,	undefined,	undefined,	undefined } )
				dynamic attrVal
				string sqlStr
				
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
				"messageBody": "Documents not found by query. The notification was not send.",
				"emails": emails,
				"cc": cc
			}
			return data
		end
		
		assoc messageContent = $kpofin.Utils.getMessage( prgCtx, "fromUserToRegistrator.html", assoc{ "documents" : documents } )
		messageBody = Str.Replace( messageBody, '%html%', messageContent.data)
		data = assoc{
			"ok": true,
			"data": undefined,
			"messageBody": messageBody,
			"emails": emails,
			"cc": cc
		}
		return data
	end
end
