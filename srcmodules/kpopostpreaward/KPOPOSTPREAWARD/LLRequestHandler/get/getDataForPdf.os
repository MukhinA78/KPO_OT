package KPOPOSTPREAWARD::LLRequestHandler::get

public Object getDataForPdf inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype = \
			{\
				{ "nodeID", IntegerType, "nodeID", false },
				{ "parentID", IntegerType, "nodeID", false },
				{ "cdata", stringType, "Contract/FPAL owner data", false }
			}
	override script Execute
		function Dynamic Execute(\
				Dynamic		ctxIn,\
				Dynamic		ctxOut,\
				Record		r )
			
			Object		prgCtx = .PrgSession()
			Object		dapiCtx	= prgCtx.DSession()
			dynamic		node = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, r.nodeID )
			dynamic		cdata = Web.FromJSON( Web.Unescape( r.cdata ) )
			dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
			if( !isDefined( cs ) )
				return .err( ctxOut, "Module KPOPostPreAward is't configured." )
			end
			if( !isDefined( node ) || isError( node ) )
				return .err( ctxOut, "Get node error" + Error.ErrorToString( node ) )
			end
			
			assoc data = Assoc.CreateAssoc()
			data = collectContractData( prgCtx, data, node, cs, cdata )
			data = collectTableOfScoreData( prgCtx, data, node, cs )
			data = collectCommentsOfScoreData( prgCtx, data, node, cs )
			data = collectActionsOfScoreData( prgCtx, data, node, cs )
			//
			data = unpack( prgCtx, data )
			return .ok( ctxOut, data )
		end
		
		function assoc unpack( object prgCtx, assoc data )
			
			assoc resData
			dynamic key
			list keys = assoc.keys( data )
			for key in keys
				if( Type( data.( key ) ) == Assoc.AssocType )
					resData = unpackItem( str.string( key ), data.( str.string( key ) ), resData )
					echo(1)
				else
					resData.( str.string( key ) ) = data.( str.string( key ) )
				end
			end
			return resData
		end
		
		function assoc unpackItem( string in_key, assoc item, assoc res )
			
			dynamic key
			list keys = assoc.keys( item )
			for key in keys
				if( key )
					if( Type( item.( key ) ) == Assoc.AssocType )
						res = unpackItem( in_key + "_" + str.string( key ), item.( key ), res )
					else
						res.( in_key + "_" + str.string( key ) ) = item.( key )
					end
				end
			end
			
			return res
		end
		
		function assoc collectActionsOfScoreData( object prgCtx, assoc data, dynamic node, dynamic cs )
			
			string sqlStr = "select distinct d.NodeID, d.ItemID, m.[SectionName], d.[AttachID], d.[Actions] from KPO_PPA_ScoresData d left join KPO_PPA_ScoresMap m on d.ItemID = m.ItemID where d.NodeID = %1 order by d.ItemID asc"
			sqlStr = str.format( sqlStr, node.pID )
			assoc res1, res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if( !res.ok || length( res.data )<= 0 )
				return data
			end
			
			data.( "Action" ) = assoc{}
			data.( "FullAction" ) = ""
			string fullAction = ""
			dynamic s, l
			string sqlGetAttach = "select [Name], [DataID] from DTree where ParentID = %1 and Deleted = 0"
			for s in res.data
				if( isUndefined( s.AttachID ) )
					continue
				end
				string query = str.format( sqlGetAttach, s.AttachID )
				res1 = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
				string hrefRes = Str.EOL()
				for l in res1.data
					string link = "http://unilink.kio.kz/open/%1"
					link = str.format( link, l.DataID )
					string href = "<a href='%1'>%2</a>"
					//href = str.format( href, link, l.Name ) + Str.EOL()
					href = l.Name + Str.EOL()
					hrefRes += href
				end
				
				hrefRes = ""
				data.Action.( s.ItemID ) = ( s.Actions + hrefRes ) ? ( s.Actions + hrefRes ) : ""
				
				if( s.Actions )
					fullAction += str.format( "%1.(%2)" + str.CRLF + " %3", s.ItemID, s.SectionName, s.Actions + hrefRes ) + str.CRLF
				end
			end
			data.( "FullAction" ) = fullAction 
			return data
		end
		
		function assoc collectCommentsOfScoreData( object prgCtx, assoc data, dynamic node, dynamic cs )
			
			string sqlStr = "select distinct d.NodeID, d.ItemID, m.[SectionName], d.[Comments] from KPO_PPA_ScoresData d " +
				"left join KPO_PPA_ScoresMap m on d.ItemID = m.ItemID where d.NodeID = %1 and d.ItemID <> 13 order by d.ItemID asc"
			sqlStr = str.format( sqlStr, node.pID )
			assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if( !res.ok || length( res.data )<= 0 )
				return data
			end
			
			data.( "Comment" ) = assoc{}
			data.( "FullComment" ) = ""
			string fullComment = ""
			dynamic s
			for s in res.data
				data.Comment.( s.ItemID ) = ( s.Comments ) ? s.Comments : ""
				if( s.Comments )
					fullComment += str.format( "%1.(%2)" + str.CRLF + " %3", s.ItemID, s.SectionName, s.Comments ) + str.CRLF
				end
			end
			data.( "FullComment" ) = fullComment
			return data
		end
		
		function assoc collectTableOfScoreData( object prgCtx, assoc data, dynamic node, dynamic cs )
			
			string sqlStr = "select distinct NodeID, ItemID, [Value] from KPO_PPA_ScoresData where NodeID = %1 order by ItemID asc"
			sqlStr = str.format( sqlStr, node.pID )
			assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if( !res.ok || length( res.data )<= 0 )
				return data
			end
			data.( "SummaryScore" ) = assoc{}
			data.( "HSE" ) = undefined
			integer i
			dynamic s
			for s in res.data
				if( s.ItemID < 12 )
					if( s.Value == 0 )
						s.Value = 6
					end
					data.SummaryScore.( s.ItemID ) = assoc{}
					for( i = 1; i <= 6; i += 1 )
						data.SummaryScore.( s.ItemID ).( i ) = ( s.Value == i ) ? "Y":""
					end
				elseif( s.ItemID == 12 )
					
					data.HSE = ( s.Value ) ? "Y" : "N"
				end
			end
			
			return data
		end
		
		function assoc collectContractData( object prgCtx, assoc data, dynamic node, dynamic cs, dynamic cdata )
			
			//Dynamic	ss	=	$KPOPOSTPREAWARD.Utils.getSAPSettings( prgCtx )
			data.( "ContractDescription" ) = node.pName
			data.( "ContractOwner" ) = $KPOPOSTPREAWARD.Utils.getUserData( prgCtx, 0 ).data
			data.( "DateOfReport" ) = Date.DateToString( date.now(), "%d/%m/%Y" )
			
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			assoc nodeData = llnode.NodeCategoriesGet( node )
			if( !nodeData.ok )
				return data
			end
			assoc res
			//res = $KPOPOSTPREAWARD.Utils.getUserData( prgCtx, (prgCtx.fUserID)?prgCtx.fUserID:0 )
			//if( res.ok )
			//	data.( "PreparedByUser" ) = res.data
			//end
			dynamic	attrData = nodeData.attrData
			dynamic	cat, attr, attrDef,
					attrDefData = attrData.fDefinitions,
					defineDocCategories = attrData.AttrGroupList()
			
			for cat in defineDocCategories
				for attr in attrData.fData.( cat ).values[ 1 ]
					for attrDef in attrDefData.( cat ).Children
						
						dynamic attrValue = attr.values[ 1 ]
						if ( attrDef.ID == attr.ID )
							if ( cat[ 1 ] == cs.FeedBackCategoryID && attr.ID == cs.ExpeditorAttributeID )
								
								res = $KPOPOSTPREAWARD.Utils.getUserData( prgCtx, ( attrValue ) ? attrValue : 0 )
								if( res.ok )
									data.( "Expeditor" ) = res.data
								end
							elseif ( cat[ 1 ] == cs.FeedBackCategoryID && attr.ID == cs.WMMManagerAttributeID )
								
								res = $KPOPOSTPREAWARD.Utils.getUserData( prgCtx, ( attrValue ) ? attrValue : 0 )
								if( res.ok )
									data.( "WMMManager" ) = res.data
								end
							elseif ( cat[ 1 ] == cs.FeedBackCategoryID && attr.ID == cs.PerformedManagerUserAttributeID )
								
								res = $KPOPOSTPREAWARD.Utils.getUserData( prgCtx, ( attrValue ) ? attrValue : 0 )
								if( res.ok )
									data.( "ContractOwner" ) = res.data
								end
							elseif ( cat[ 1 ] == cs.FeedBackCategoryID && attr.ID == cs.PerformedUserAttributeID )
								
								res = $KPOPOSTPREAWARD.Utils.getUserData( prgCtx, ( attrValue ) ? attrValue : 0 )
								if( res.ok )
									data.( "PreparedByUser" ) = res.data
								end
							elseif ( cat[ 1 ] == cs.AttributesCategoryID && attr.ID == cs.ContractorNameAttributeID )
								
								data.( "ContractorName" ) = attrValue
							elseif ( cat[ 1 ] == cs.AttributesCategoryID && attr.ID == cs.ContractorNumberAttributeID )
								
								data.( "ContractorNumber" ) = attrValue
							elseif ( cat[ 1 ] == cs.AttributesCategoryID && attr.ID == cs.ContractNameAttributeID )
								
								data.( "ContractDescription" ) = Web.EncodeForURL( attrValue )
							elseif ( cat[ 1 ] == cs.AttributesCategoryID && attr.ID == cs.AgreementTypeAttributeID )
								
								data.( "AgreementType" ) = attrValue
							elseif ( cat[ 1 ] == cs.AttributesCategoryID && attr.ID == cs.ContractNumberAttributeID )
								
								data.( "ContractNumber" ) = attrValue
								if( cdata )
									string fVal = ""
									dynamic f
									if( cdata.contractOwner )
										//data.( "ContractOwner" ) = cdata.contractOwner
									end
									for f in cdata.fpals
										fVal += f.FPAL + " : " + f.FPAL_NAME + str.CRLF
									end
									data.( "FPAL_Classifications" ) = fVal
								end
								/*
								assoc FPalOwnerData = $KPOPostPreAward.Utils.GetVendorFPALFromSAP( prgCtx, attrValue )
								data.( "FPAL_Classifications" ) = ""
								string fVal = ""
								integer coUID = 0
								if( FPalOwnerData.ok )
									
									dynamic f
									for f in FPalOwnerData.SAPreturn.( ss.OutputParamName )
										fVal += f.FPAL + " : " + f.FPAL_NAME + str.CRLF
									end
									
									// ContractOwner_name, ContractOwner_title
									string uLogin = FPalOwnerData.SAPreturn.( ss.OutputParamName2 )
									Object	aPrgCtx = $sscommon.Utils.getAdminPrgCtx()
									dynamic	coData = $KPOPOSTPREAWARD.Utils.GetUserByLoginName( aPrgCtx, uLogin )
									if( coData.ok )
										coUID = coData.data.ID
									end
									
								end
								data.( "FPAL_Classifications" ) = fVal
								res = $KPOPOSTPREAWARD.Utils.getUserData( prgCtx, coUID )
								if( res.ok )
									data.( "ContractOwner" ) = res.data
								end
								*/
							elseif ( cat[ 1 ] == cs.AttributesCategoryID && attr.ID == cs.ValidityStartAttributeID )
								data.( "ValidityStart" ) = attrValue
							elseif ( cat[ 1 ] == cs.AttributesCategoryID && attr.ID == cs.ValidityEndAttributeID )
								data.( "ValidityEnd" ) = attrValue
							elseif ( cat[ 1 ] == cs.AttributesCategoryID && attr.ID == cs.CloseFlagAttributeID )
								data.( "ContractCloseOut" ) = ( attrValue ) ? "Yes" : "No"
							end
						end
					end
				end
			end
			data.( "ContractDuration" ) = "N/A"
			if( isFeature( data, "ValidityStart" ) && isFeature( data, "ValidityEnd" ) && isDefined( data.ValidityStart ) && isDefined( data.ValidityEnd ) )
				
				if( Type( data.( "ValidityEnd" ) ) == StringType && Str.Upper( data.( "ValidityEnd" ) ) == "NO")
					data.( "ContractDuration" ) = "N/A"
					return data
				end
				string	vs = Date.DateToString( data.( "ValidityStart" ), "%Y-%m-%d" ),
						vn = Date.DateToString( data.( "ValidityEnd" ), "%Y-%m-%d" )
				
				data.( "ValidityStartStr" ) = Date.DateToString( data.( "ValidityStart" ), "%d/%m/%Y" )
				data.( "ValidityEndStr" ) = Date.DateToString( data.( "ValidityEnd" ), "%d/%m/%Y" )
				
				string sqlDiff = str.format( "SELECT DATEDIFF(day, '%1', '%2') Duration", vs, vn )
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlDiff, false )
				
				if( res.ok )
					data.( "ContractDuration" ) = str.string( res.data[ 1 ].Duration ) + " days"
				end
			end
			
			return data
		end
		
	endscript
end